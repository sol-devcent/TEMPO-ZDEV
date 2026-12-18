*&---------------------------------------------------------------------*
*&  Include           ZTTACPP_E003F01
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&      Form  F_INIT_DATA
*&---------------------------------------------------------------------*
FORM f_init_data .
  SELECT SINGLE *
    FROM zaccdtl
    INTO CORRESPONDING FIELDS OF gs_zaccdtl
    WHERE werks = pa_werks
      AND bname = sy-uname.

  IF gs_zaccdtl IS INITIAL.
    gv_subrc = 1.
  ENDIF.
ENDFORM.                    " F_INIT_DATA

*&---------------------------------------------------------------------*
*&      Form  F_TTAC_LOGIN
*&---------------------------------------------------------------------*
FORM f_ttac_login .
  DATA : ls_zaccdtu   LIKE LINE OF gt_zaccdtu,
         lv_procid    TYPE zaccdtu-procid.

  DATA : ls_request_header  LIKE LINE OF gt_request_header,
         ls_request_body    LIKE LINE OF gt_request_body,
         temp_json          TYPE string,
         lv_str             TYPE string,
         writer             TYPE REF TO cl_sxml_string_writer,
         xml                TYPE xstring,
         ls_rif_ex          TYPE REF TO cx_root,
         ls_var_text        TYPE string,
         ls_role            TYPE ty_role,
         lv_company         TYPE zaccdtu-company.

  lv_company = 'BPOM'.

  SELECT *
    FROM zaccdtu
    INTO CORRESPONDING FIELDS OF TABLE gt_zaccdtu
    WHERE company = lv_company.

  READ TABLE gt_zaccdtu INTO ls_zaccdtu
                        WITH KEY procid = 1.

  ls_request_header-header = 'Content-Type: application/json'.
  APPEND ls_request_header TO gt_request_header.

  ls_request_body-body = '{'.
  APPEND ls_request_body TO gt_request_body.
  CONCATENATE '"email": "' gs_zaccdtl-smtp_addr '",' INTO ls_request_body-body.
  APPEND ls_request_body TO gt_request_body.
  CONCATENATE '"password": "' gs_zaccdtl-bcode '"' INTO ls_request_body-body.
  APPEND ls_request_body TO gt_request_body.
  ls_request_body-body = '}'.
  APPEND ls_request_body TO gt_request_body.

  PERFORM f_http_post_via_apo TABLES  gt_request_header
                                      gt_request_body
                                      gt_response_header
                                      gt_response_body
                             USING    ls_zaccdtu-uri ls_zaccdtu-proxy ''
                             CHANGING status_code status_text.
  IF sy-subrc = 0.
    LOOP AT gt_response_body INTO temp_json.
      CONDENSE : temp_json, lv_str.
      CONCATENATE lv_str temp_json INTO lv_str.
    ENDLOOP.

    writer = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
    TRY.
        CALL TRANSFORMATION id SOURCE XML lv_str
                               RESULT XML writer.
        xml = writer->get_output( ).
      CATCH cx_root INTO ls_rif_ex.
        ls_var_text = ls_rif_ex->get_text( ).
        WRITE: / 'Message Error JSON to XML: ', ls_var_text.
    ENDTRY.

    TRY.
        CALL TRANSFORMATION zacc_login_v3 SOURCE XML xml
                                          RESULT role = ls_role.
      CATCH cx_root INTO ls_rif_ex.
        ls_var_text = ls_rif_ex->get_text( ).
    ENDTRY.
  ENDIF.

  gv_token    = ls_role-token.
  gv_idsarana = ''.
  IF gv_token IS INITIAL.
    gv_subrc = 2.
  ENDIF.

  CLEAR : gt_request_body[], gt_request_body,
          gt_response_body[], gt_response_body,
          gt_response_header[], gt_response_header,
          gt_request_header[] , gt_request_header.
ENDFORM.                    " F_TTAC_LOGIN

*&---------------------------------------------------------------------*
*&      Form  F_GET_DATA
*&---------------------------------------------------------------------*
FORM f_get_data USING   fu_docat fu_status.
  DATA : ls_zaccdtd   LIKE LINE OF gt_zaccdtd,
         ls_zaccdta   LIKE LINE OF gt_zaccdta.

  SELECT *
    FROM s501
    INTO CORRESPONDING FIELDS OF TABLE gt_s501
    WHERE docat   = fu_docat
      AND docno   IN so_docno
      AND sptag   IN so_sptag
      AND stbpom  = space.

  IF gt_s501[] IS NOT INITIAL.
    SELECT *
      FROM zaccdtd
      INTO CORRESPONDING FIELDS OF TABLE gt_zaccdtd
      FOR ALL ENTRIES IN gt_s501
      WHERE docat = gt_s501-docat
        AND docno = gt_s501-docno
        AND xloek = space.

    IF gt_zaccdtd[] IS NOT INITIAL.
      SELECT *
        FROM zaccdta
        INTO CORRESPONDING FIELDS OF TABLE gt_zaccdta
        FOR ALL ENTRIES IN gt_zaccdtd
        WHERE senum = gt_zaccdtd-senum.

      IF gt_zaccdta[] IS NOT INITIAL.
        LOOP AT gt_zaccdtd INTO ls_zaccdtd.
          READ TABLE gt_zaccdta INTO ls_zaccdta
                                WITH KEY senum = ls_zaccdtd-senum.
          IF sy-subrc <> 0.
            DELETE TABLE gt_zaccdtd FROM ls_zaccdtd.
          ENDIF.
        ENDLOOP.

        SELECT *
          FROM zaccdtm
          INTO CORRESPONDING FIELDS OF TABLE gt_zaccdtm
          FOR ALL ENTRIES IN gt_zaccdta
          WHERE matnr = gt_zaccdta-matnr
            AND charg = gt_zaccdta-charg
            AND senum = gt_zaccdta-senum.

        IF gt_zaccdtm[] IS NOT INITIAL.
          SELECT *
            FROM ztspmmdt002
            INTO CORRESPONDING FIELDS OF TABLE gt_ztspmmdt002
            FOR ALL ENTRIES IN gt_zaccdtm
            WHERE matnr = gt_zaccdtm-matnr
              AND werks = gt_zaccdtm-werks.

          SELECT *
            FROM mch1
            INTO CORRESPONDING FIELDS OF TABLE gt_mch1
            FOR ALL ENTRIES IN gt_zaccdtm
            WHERE matnr = gt_zaccdtm-matnr
              AND charg = gt_zaccdtm-charg.
        ENDIF.
      ENDIF.
    ENDIF.
  ENDIF.
ENDFORM.                    " F_GET_DATA

*&---------------------------------------------------------------------*
*&      Form  F_HTTP_POST_VIA_APO
*&---------------------------------------------------------------------*
FORM f_http_post_via_apo  TABLES   ft_request_header
                                   ft_request_body
                                   ft_response_header
                                   ft_response_body
                          USING    fu_uri fu_proxy fu_process
                          CHANGING fc_code fc_text.

  DATA : ls_001     TYPE ztnpqmdt001,
         lv_code(10),
         lv_text(100),
         lv_host    TYPE rfcdisplay-rfchost.

  SELECT SINGLE *
    FROM ztnpqmdt001
    INTO CORRESPONDING FIELDS OF ls_001
    WHERE sysid   = 'DEV' "sy-sysid
      AND bname   = sy-uname.

  IF sy-subrc = 0.
    lv_host   = ls_001-rfchost.

    CALL FUNCTION 'RFC_MODIFY_R3_DESTINATION'
      EXPORTING
        destination                = ls_001-destination
        action                     = 'M'
        systemnr                   = ls_001-rfcservice
        server                     = lv_host
        language                   = sy-langu
        client                     = ls_001-rfcclient
        user                       = ls_001-rfcuser
        password                   = ls_001-password
      EXCEPTIONS
        authority_not_available    = 1
        destination_already_exist  = 2
        destination_not_exist      = 3
        destination_enqueue_reject = 4
        information_failure        = 5
        trfc_entry_invalid         = 6
        internal_failure           = 7
        snc_information_failure    = 8
        snc_internal_failure       = 9
        destination_is_locked      = 10
        OTHERS                     = 11.
    IF sy-subrc = 0.
      CALL FUNCTION 'ZRFC_TTAC_HTTP_POST'
        DESTINATION ls_001-destination
        EXPORTING
          absolute_uri               = fu_uri
          request_entity_body_length = 300
          proxy                      = fu_proxy
          blankstocrlf               = 'X'
        IMPORTING
          status_code                = fc_code
          status_text                = fc_text
        TABLES
          request_entity_body        = ft_request_body
          response_entity_body       = ft_response_body
          response_headers           = ft_response_header
          request_headers            = ft_request_header.
    ENDIF.
  ENDIF.
ENDFORM.                    " F_HTTP_POST_VIA_APO

*&---------------------------------------------------------------------*
*&      Form  F_CREATE_BARCODE
*&---------------------------------------------------------------------*
FORM f_create_barcode  USING    fu_nie fu_charg fu_vfdat fu_senum
                       CHANGING fc_barcode.
  DATA : lv_vfdat(6).

  IF gv_concat IS INITIAL.
    fc_barcode = fu_senum.
  ELSE.
    lv_vfdat  = fu_vfdat+2(6).
    CONCATENATE '90' fu_nie '\u001d' INTO fc_barcode.
    CONDENSE fc_barcode NO-GAPS.
    CONCATENATE fc_barcode '10' fu_charg '\u001d' INTO fc_barcode.
    CONDENSE fc_barcode NO-GAPS.
    CONCATENATE fc_barcode '17' lv_vfdat '21' fu_senum INTO fc_barcode.
    CONDENSE fc_barcode NO-GAPS.
  ENDIF.
ENDFORM.                    " F_CREATE_BARCODE

*&---------------------------------------------------------------------*
*&      Form  F_HTTP_POST
*&---------------------------------------------------------------------*
FORM f_http_post  USING    fu_uri fu_proxy fu_stbpom fu_description
                           fu_process fu_count
                  CHANGING fc_success fc_error.
  DATA : lv_code(10),
         lv_text(100),
         ls_response_header   LIKE LINE OF gt_response_header,
         ls_error             LIKE LINE OF gt_error,
         ls_response          TYPE ty_response.

  IF gt_request_body[] IS NOT INITIAL.
    PERFORM f_http_post_via_apo TABLES  gt_request_header
                                        gt_request_body
                                        gt_response_header
                                        gt_response_body
                               USING    fu_uri fu_proxy fu_process
                               CHANGING lv_code lv_text.

    IF lv_code  = '200' AND
      lv_text = 'OK'.
      PERFORM f_read_response_body CHANGING ls_response.
      IF ls_response-status = 'true'.
        IF fu_stbpom IS NOT INITIAL.
          ADD fu_count TO fc_success.
          PERFORM f_modify_s501 USING fu_stbpom.
        ENDIF.
      ELSE.
        ADD fu_count TO fc_error.
        ls_error-description    = fu_description.
        ls_error-process        = fu_process.
        CONCATENATE ls_response-statuscode ls_response-message
        INTO ls_error-response
        SEPARATED BY space.
        APPEND ls_error TO gt_error.
        CLEAR ls_error.
      ENDIF.
    ELSE.
      ADD fu_count TO fc_error.
      LOOP AT gt_response_header INTO ls_response_header.
        ls_error-description    = fu_description.
        ls_error-process        = fu_process.
        ls_error-response       = ls_response_header-header.
        APPEND ls_error TO gt_error.
        CLEAR ls_error.
      ENDLOOP.
    ENDIF.
  ENDIF.

  CLEAR : gt_request_body[], gt_request_body,
          gt_response_body[], gt_response_body,
          gt_response_header[], gt_response_header,
          gt_request_header[] , gt_request_header.
ENDFORM.                    " F_HTTP_POST

*&---------------------------------------------------------------------*
*&      Form  F_JSON_FORMAT
*&---------------------------------------------------------------------*
FORM f_json_format  USING    fu_open fu_fname fu_value fu_nchar
                             fu_separated fu_condense fu_space fu_close.
  DATA : ls_request_body   LIKE LINE OF gt_request_body,
         lv_value(1000).

  IF fu_open IS NOT INITIAL.
    ls_request_body-body   = fu_open.
  ELSEIF fu_close IS NOT INITIAL.
    IF fu_separated IS INITIAL.
      ls_request_body-body   = fu_close.
    ELSE.
      CONCATENATE fu_close fu_separated INTO ls_request_body-body.
    ENDIF.
  ELSE.
    lv_value  = fu_value.
    IF fu_condense IS INITIAL.
      CONDENSE lv_value NO-GAPS.
    ENDIF.
    IF fu_nchar IS NOT INITIAL.
      CONCATENATE '"' fu_fname '":' lv_value fu_separated
      INTO ls_request_body-body.
    ELSEIF lv_value IS INITIAL.
      IF fu_space IS INITIAL.
        CONCATENATE '"' fu_fname '":"null"' fu_separated
        INTO ls_request_body-body.
      ELSE.
        CONCATENATE '"' fu_fname '":' fu_separated
        INTO ls_request_body-body.
      ENDIF.
    ELSEIF fu_fname IS INITIAL.
      CONCATENATE '"' lv_value '"' fu_separated
      INTO ls_request_body-body.
    ELSE.
      CONCATENATE '"' fu_fname '":"' lv_value '"' fu_separated
      INTO ls_request_body-body.
    ENDIF.
  ENDIF.
  APPEND ls_request_body TO gt_request_body.
  CLEAR ls_request_body.
ENDFORM.                    " F_JSON_FORMAT

*&---------------------------------------------------------------------*
*&      Form  F_MODIFY_S501
*&---------------------------------------------------------------------*
FORM f_modify_s501  USING    fu_stbpom.
  DATA : ls_s501      LIKE LINE OF gt_s501,
         ls_zaccdtd   LIKE LINE OF gt_zaccdtd,
         ls_zaccdtm   LIKE LINE OF gt_zaccdtm.

  LOOP AT gt_s501 INTO ls_s501.
    READ TABLE gt_zaccdtd INTO ls_zaccdtd
                          WITH KEY docat = ls_s501-docat
                                   docno = ls_s501-docno.
    IF sy-subrc <> 0.
      CONTINUE.
    ENDIF.

    TRY .
        UPDATE s501 SET stbpom = fu_stbpom
                    WHERE sptag = ls_s501-sptag
                      AND docat = ls_s501-docat
                      AND docno = ls_s501-docno
                      AND posnr = ls_s501-posnr.
      CATCH cx_sy_conversion_no_number.
    ENDTRY.
  ENDLOOP.
ENDFORM.                    " F_MODIFY_S501

*&---------------------------------------------------------------------*
*&      Form  F_READ_RESPONSE_BODY
*&---------------------------------------------------------------------*
FORM f_read_response_body  CHANGING fs_response   TYPE ty_response.
  DATA : temp_json          TYPE string,
         lv_str             TYPE string,
         writer             TYPE REF TO cl_sxml_string_writer,
         xml                TYPE xstring,
         ls_rif_ex          TYPE REF TO cx_root,
         ls_var_text        TYPE string.

  LOOP AT gt_response_body INTO temp_json.
    CONDENSE : temp_json, lv_str.
    CONCATENATE lv_str temp_json INTO lv_str.
  ENDLOOP.

  writer = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
  TRY.
      CALL TRANSFORMATION id SOURCE XML lv_str
                             RESULT XML writer.
      xml = writer->get_output( ).
    CATCH cx_root INTO ls_rif_ex.
      ls_var_text = ls_rif_ex->get_text( ).
      WRITE: / 'Message Error JSON to XML: ', ls_var_text.
  ENDTRY.

  TRY.
      CALL TRANSFORMATION zacc_status_response SOURCE XML xml
                                               RESULT response = fs_response.
    CATCH cx_root INTO ls_rif_ex.
      ls_var_text = ls_rif_ex->get_text( ).
  ENDTRY.
ENDFORM.                    " F_READ_RESPONSE_BODY

*&---------------------------------------------------------------------*
*&      Form  F_KIRIM_PRODUK
*&---------------------------------------------------------------------*
FORM f_kirim_produk .
  DATA : ls_zaccdtu           LIKE LINE OF gt_zaccdtu,
         lt_xaccdtd           TYPE STANDARD TABLE OF zaccdtd,
         ls_request_header    TYPE sbcheader,
         ls_xaccdtd           LIKE LINE OF lt_xaccdtd,
         ls_zaccdta           LIKE LINE OF gt_zaccdta,
         ls_zaccdtm           LIKE LINE OF gt_zaccdtm,
         ls_ztspmmdt002       LIKE LINE OF gt_ztspmmdt002,
         ls_mch1              LIKE LINE OF gt_mch1,
         lt_xerror            TYPE STANDARD TABLE OF zsterror,
         ls_xerror            LIKE LINE OF lt_xerror,
         ls_error             LIKE LINE OF gt_error.

  DATA : lv_lines             TYPE i,
         lv_count             TYPE i,
         lv_barcode           TYPE string,
         lv_process(30),
         lv_success           TYPE i,
         lv_error             TYPE i.

  READ TABLE gt_zaccdtu INTO ls_zaccdtu
                        WITH KEY procid = 2.

  lt_xaccdtd[] = gt_zaccdtd[].
  DESCRIBE TABLE lt_xaccdtd LINES lv_lines.

  ls_request_header-header = 'Content-Type: application/json'.
  APPEND ls_request_header TO gt_request_header.

  PERFORM f_json_format USING :
    '{' '' '' '' '' '' '' '',
    '' 'token' gv_token '' ',' '' '' '',
    '' 'id_sarana_tujuan' pa_desti 'X' ',' '' '' '',
    '' 'barcode' '' '' '' '' 'X' '',
    '[' '' '' '' '' '' '' ''.

  CLEAR lv_count.
  LOOP AT lt_xaccdtd INTO ls_xaccdtd.
    ADD 1 TO lv_count.
    CLEAR ls_zaccdta.
    READ TABLE gt_zaccdta INTO ls_zaccdta
                          WITH KEY senum = ls_xaccdtd-senum.

    CLEAR ls_zaccdtm.
    READ TABLE gt_zaccdtm INTO ls_zaccdtm
                          WITH KEY matnr = ls_zaccdta-matnr
                                   charg = ls_zaccdta-charg
                                   senum = ls_zaccdta-senum.
    CLEAR ls_ztspmmdt002.
    READ TABLE gt_ztspmmdt002 INTO ls_ztspmmdt002
                              WITH KEY werks = ls_zaccdtm-werks
                                       matnr = ls_zaccdtm-matnr.
    CLEAR ls_mch1.
    READ TABLE gt_mch1 INTO ls_mch1
                      WITH KEY matnr = ls_zaccdtm-matnr
                               charg = ls_zaccdtm-charg.

    PERFORM f_create_barcode USING ls_ztspmmdt002-nie
                                   ls_zaccdtm-charg
                                   ls_mch1-vfdat
                                   ls_zaccdta-senum
                             CHANGING lv_barcode.

    IF lv_count = lv_lines.
      PERFORM f_json_format USING :
        '' '' lv_barcode '' '' '' '' ''.
    ELSE.
      PERFORM f_json_format USING :
        '' '' lv_barcode '' ',' '' '' ''.
    ENDIF.
  ENDLOOP.

  PERFORM f_json_format USING :
    '' '' '' '' '' '' '' ']',
    '' '' '' '' '' '' '' '}'.

  lv_process = 'Kirim Barang'.

  PERFORM f_http_post USING ls_zaccdtu-uri ls_zaccdtu-proxy '3'
                            '' lv_process lv_count
                      CHANGING lv_success lv_error.

  IF gt_error[] IS NOT INITIAL.
    lt_xerror[] = gt_error[].
    SORT lt_xerror BY process.
    DELETE ADJACENT DUPLICATES FROM lt_xerror COMPARING process.

    LOOP AT lt_xerror INTO ls_xerror.
      lv_process  = ls_xerror-process.
      LOOP AT gt_error INTO ls_error WHERE process = lv_process.
        WRITE :/ ls_error-response.
        CLEAR ls_error.
      ENDLOOP.
      SKIP 1.
    ENDLOOP.
  ENDIF.

  WRITE : / 'Success : ', lv_success,
          / 'Error   : ', lv_error.
ENDFORM.                    " F_KIRIM_PRODUK
