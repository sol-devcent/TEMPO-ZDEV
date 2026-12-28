*----------------------------------------------------------------------*
*   INCLUDE ZIBMFMMATDOCPRINTTEMPF01                                   *
*----------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&      Form  f_process_report
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM f_process_report.
  PERFORM f_init_data.
  PERFORM f_get_data.
  PERFORM f_validate_data.
  PERFORM f_process_data.
  IF pa_excel IS INITIAL.
    PERFORM f_print_form.
  ELSE.
    PERFORM f_excel_layout TABLES i_dt
                           USING 'Dispensing' pa_excel.
  ENDIF.
  PERFORM f_free_memory.
ENDFORM.                    " f_process_report
*&---------------------------------------------------------------------*
*&      Form  f_init_data
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM f_init_data.

*  SELECT istat
*    FROM tj02t
*    INTO CORRESPONDING FIELDS OF TABLE i_tj02t
*    WHERE spras EQ sy-langu AND
*          txt04 NOT IN ('CNF', 'PCNF', 'TECO', 'CLSD') AND
*          txt04 IN ('REL').

  SELECT istat txt04
    FROM tj02t
    INTO CORRESPONDING FIELDS OF TABLE i_tj02t
    WHERE spras EQ sy-langu AND
          txt04 IN ('DLV', 'DLT', 'TECO', 'CLSD', 'REL').

  CLEAR: wa_tj02t.
  LOOP AT i_tj02t INTO wa_tj02t.
    r_istat-low    = wa_tj02t-istat.
    r_istat-option = 'EQ'.
    r_istat-sign   = 'I'.
    APPEND r_istat.
    CLEAR: wa_tj02t.
  ENDLOOP.

ENDFORM.                    " f_init_data
*&---------------------------------------------------------------------*
*&      Form  f_get_data
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM f_get_data.
**modified by budihs 20050302
**get header XLOEK
  DATA: ld_indicator, ld_batchnbr, ld_islocked TYPE i.

  DATA: lt_dt2    TYPE ta_itab OCCURS 0,
        ls_dt2    LIKE LINE OF lt_dt2,
        lt_resb   TYPE STANDARD TABLE OF resb,
        lt_stpo   TYPE STANDARD TABLE OF stpo,
        ls_resb   LIKE LINE OF lt_resb,
        ls_stpo   LIKE LINE OF lt_stpo.

** i_dt1 : contain list of record from CAUFV
**         according to selection screen
**
** i_dt2 : contain list of record from RESB
**         according to i_dt1 & selection screen


  SELECT werks objnr auart aufnr plnbez rsnum bedid
  FROM caufv
  INTO CORRESPONDING FIELDS OF TABLE i_dt1
  WHERE plnbez IN so_matnr AND
        werks EQ p_werks AND
        auart EQ p_auart AND
        aufnr IN so_aufnr AND
        plnbez IN so_matnr AND
        autyp EQ '40'
  ORDER BY werks auart aufnr plnbez.
** AUTYP EQ 40, the order number selected only PP order.

**itaba[] = itabb[].
**sort itab by aufnr.
**delete adjacent duplicates from itab comparing aufnr.
**check first. IF NOT i_ddtemp1[] is INITIAL.

  IF sy-subrc EQ 0.
***comment by Rahmadi:
***Please use KEY or INDEX if you are using ALL ENTRIES
***AUFNR is not a key nor index, RSNUM is preferebly used
***since the selected data must have been reserved earlier
    SELECT a~matnr a~charg a~erfmg a~erfme a~splrv a~aufnr
           a~werks a~vornr a~meins a~posnr
    FROM resb AS a JOIN mara AS b ON a~matnr = b~matnr
    INTO CORRESPONDING FIELDS OF TABLE i_dt2
    FOR ALL ENTRIES IN i_dt1
    WHERE
***added by Rahmadi -- performance tuning
          a~rsnum = i_dt1-rsnum AND
***end of addition
          a~aufnr = i_dt1-aufnr AND
          a~werks EQ p_werks AND
          a~splrv NE space AND
          a~charg NE space AND
          a~xloek NE 'X' AND
          a~erfmg NE 0 AND
          b~mtart EQ p_mtart.

    SORT i_dt2 BY matnr splrv charg.

    lt_dt2[] = i_dt2[].
    LOOP AT lt_dt2 INTO ls_dt2.
      IF ls_dt2-meins = ls_dt2-erfme.
        DELETE TABLE lt_dt2 FROM ls_dt2.
      ENDIF.
    ENDLOOP.

    IF lt_dt2[] IS NOT INITIAL.
      SELECT *
        FROM resb
        INTO CORRESPONDING FIELDS OF TABLE lt_resb
        FOR ALL ENTRIES IN lt_dt2
        WHERE aufnr = lt_dt2-aufnr
          AND matnr = lt_dt2-matnr
          AND stlty <> space
          AND stlnr <> space
          AND stlkn <> space.

      IF lt_resb[] IS NOT INITIAL.
        SELECT *
          FROM stpo
          INTO CORRESPONDING FIELDS OF TABLE lt_stpo
          FOR ALL ENTRIES IN lt_resb
          WHERE stlty = lt_resb-stlty
            AND stlnr = lt_resb-stlnr
            AND stlkn = lt_resb-stlkn.
      ENDIF.
    ENDIF.
**rsnum = i_dt1-rsnum AND, this field not always filled.
**mesti ditambahkan index, utk aufnr atau mencari field key lainnya.

    SELECT stat objnr
    FROM jest
    INTO CORRESPONDING FIELDS OF TABLE i_objnr
    FOR ALL ENTRIES IN i_dt1
    WHERE objnr EQ i_dt1-objnr AND
          stat  IN r_istat     AND
          inact EQ ''.

    CLEAR: wa_objnr.
    LOOP AT i_objnr INTO wa_objnr.
      CASE wa_objnr-stat.
        WHEN 'I0002'.
        WHEN OTHERS.
          DELETE i_objnr WHERE objnr EQ wa_objnr-objnr.
      ENDCASE.
      CLEAR: wa_objnr.
    ENDLOOP.
  ENDIF.

  SORT i_objnr BY objnr.    "added by Rahmadi

**     IF sy-subrc EQ 0.
**       loop at i_dt2.
**          move-corresponding i_dt2 to i_dt2_sum.
**          collect i_dt2_sum.
**       endloop.
**     ENDIF.
**         READ TABLE i_dt2 INTO wa_dt2
**         WITH KEY aufnr = wa_dt1-aufnr werks = wa_dt1-werks
**         BINARY SEARCH.

  CLEAR: wa_dt1.
  LOOP AT i_dt1 INTO wa_dt1.
    READ TABLE i_objnr INTO wa_objnr WITH KEY objnr = wa_dt1-objnr
         BINARY SEARCH.   "by Rahmadi
    IF sy-subrc EQ 0.

***comment by Rahmadi -- put your LOCKING FUNCTION here
      AT NEW aufnr.
        ld_islocked = 0.

        CALL FUNCTION 'ENQUEUE_ESORDER'
         EXPORTING
           mode_aufk            = 'E'
           mandt                = sy-mandt
           aufnr                = wa_dt1-aufnr
*               X_AUFNR              = ' '
*               _SCOPE               = '2'
*               _WAIT                = ' '
*               _COLLECT             = ' '
         EXCEPTIONS
           foreign_lock         = 1
           system_failure       = 2
           OTHERS               = 3.

        IF sy-subrc <> 0.
          ld_islocked = 1.
          wa_lock-aufnr = wa_dt1-aufnr.
          CASE sy-subrc.
            WHEN 1.
              CONCATENATE 'Process order is locked by' sy-msgv1
              INTO wa_lock-msg
              SEPARATED BY space.
            WHEN OTHERS.
              wa_lock-msg = 'system failure'.
          ENDCASE.
          APPEND wa_lock TO i_lock.
        ENDIF.
      ENDAT.

      IF ld_islocked = 0.
        CLEAR: wa_dt,wa_dt2.
        LOOP AT i_dt2 INTO wa_dt2
        WHERE aufnr = wa_dt1-aufnr AND
              werks = wa_dt1-werks.

          CLEAR ls_resb.
          READ TABLE lt_resb INTO ls_resb
                             WITH KEY aufnr = wa_dt2-aufnr
                                      matnr = wa_dt2-matnr
                                      posnr = wa_dt2-posnr.
          IF sy-subrc = 0.
            CLEAR ls_stpo.
            READ TABLE lt_stpo INTO ls_stpo
                               WITH KEY stlty = ls_resb-stlty
                                        stlnr = ls_resb-stlnr
                                        stlkn = ls_resb-stlkn.
            IF sy-subrc = 0.
              wa_dt2-erfmg  = ls_stpo-menge.
            ENDIF.
          ENDIF.

          SELECT SINGLE name1 FROM t001w
          INTO (wa_dt1-name1)
          WHERE werks EQ wa_dt1-werks.

          SELECT SINGLE charg FROM afpo
          INTO (wa_dt1-charg_f)
          WHERE aufnr EQ wa_dt1-aufnr.

          SELECT SINGLE maktg FROM makt
          INTO (wa_dt1-maktg_f)
          WHERE matnr EQ wa_dt1-plnbez.

*       on change of material, then wa_dt-lot reset become 0 again.
*      wa_dt-lot will icrement by 1 if on change of SPLRV
          ON CHANGE OF wa_dt2-matnr.
            wa_dt-lot = 0.
          ENDON.

          ON CHANGE OF wa_dt2-matnr OR wa_dt2-splrv.

*     this variable, used for indicator the sequence number of batch...
            ld_batchnbr = 1.

            wa_dt-werks = wa_dt1-werks.
            wa_dt-name1 = wa_dt1-name1.
            wa_dt-auart = wa_dt1-auart.
            wa_dt-aufnr = wa_dt1-aufnr.
            wa_dt-plnbez = wa_dt1-plnbez.
            wa_dt-maktg_f = wa_dt1-maktg_f.
            wa_dt-charg_f = wa_dt1-charg_f.

            wa_dt-matnr = wa_dt2-matnr.
            wa_dt-splrv = wa_dt2-splrv.
            wa_dt-vornr = wa_dt2-vornr.

            SELECT SINGLE maktg FROM makt
            INTO (wa_dt-maktg_r)
            WHERE matnr EQ wa_dt2-matnr.

            SELECT SINGLE ltxa1 FROM afvc
            INTO (wa_dt-ltxa1)
            WHERE vornr EQ wa_dt2-vornr AND
                  bedid EQ wa_dt1-bedid.

            wa_dt-charg1 = wa_dt2-charg.
            wa_dt-erfmg1 = wa_dt2-erfmg.
            wa_dt-erfme = wa_dt2-erfme.
            WRITE wa_dt-erfmg1 TO wa_dt-erfmg1t UNIT wa_dt-erfme.

            wa_dt-charg2  = space.
            wa_dt-erfmg2  = 0.
            wa_dt-erfmg2t = space.
            wa_dt-charg3  = space.
            wa_dt-erfmg3  = 0.
            wa_dt-erfmg3t = space.
            wa_dt-charg4  = space.
            wa_dt-erfmg4  = 0.
            wa_dt-erfmg4t = space.
            wa_dt-charg5  = space.
            wa_dt-erfmg5  = 0.
            wa_dt-erfmg5t = space.
            wa_dt-charg6  = space.
            wa_dt-erfmg6  = 0.
            wa_dt-erfmg6t = space.

            wa_dt-erfmgtot = wa_dt2-erfmg.

            wa_dt-lot = wa_dt-lot + 1.

            wa_dt-vornr = wa_dt2-vornr.

            APPEND wa_dt TO i_dt.

            ld_batchnbr = ld_batchnbr + 1.

            CONTINUE.
          ENDON.

          IF ld_batchnbr = 2.
            wa_dt-charg2 = wa_dt2-charg.
            wa_dt-erfmg2 = wa_dt2-erfmg.
            WRITE wa_dt-erfmg2 TO wa_dt-erfmg2t UNIT wa_dt2-erfme.
            MODIFY i_dt FROM wa_dt TRANSPORTING charg2 erfmg2 erfmg2t
            WHERE matnr EQ wa_dt2-matnr AND
                  splrv EQ wa_dt2-splrv AND
                  aufnr EQ wa_dt2-aufnr.
          ENDIF.

          IF ld_batchnbr = 3.
            wa_dt-charg3 = wa_dt2-charg.
            wa_dt-erfmg3 = wa_dt2-erfmg.
            WRITE wa_dt-erfmg3 TO wa_dt-erfmg3t UNIT wa_dt2-erfme.
            MODIFY i_dt FROM wa_dt TRANSPORTING charg3 erfmg3 erfmg3t
            WHERE matnr EQ wa_dt2-matnr AND
                  splrv EQ wa_dt2-splrv AND
                  aufnr EQ wa_dt2-aufnr.
          ENDIF.

          IF ld_batchnbr = 4.
            wa_dt-charg4 = wa_dt2-charg.
            wa_dt-erfmg4 = wa_dt2-erfmg.
            WRITE wa_dt-erfmg4 TO wa_dt-erfmg4t UNIT wa_dt2-erfme.
            MODIFY i_dt FROM wa_dt TRANSPORTING charg4 erfmg4 erfmg4t
            WHERE matnr EQ wa_dt2-matnr AND
                  splrv EQ wa_dt2-splrv AND
                  aufnr EQ wa_dt2-aufnr.
          ENDIF.

          IF ld_batchnbr = 5.
            wa_dt-charg5 = wa_dt2-charg.
            wa_dt-erfmg5 = wa_dt2-erfmg.
            WRITE wa_dt-erfmg5 TO wa_dt-erfmg5t UNIT wa_dt2-erfme.
            MODIFY i_dt FROM wa_dt TRANSPORTING charg5 erfmg5 erfmg5t
            WHERE matnr EQ wa_dt2-matnr AND
                  splrv EQ wa_dt2-splrv AND
                  aufnr EQ wa_dt2-aufnr.
          ENDIF.

          IF ld_batchnbr = 6.
            wa_dt-charg6 = wa_dt2-charg.
            wa_dt-erfmg6 = wa_dt2-erfmg.
            WRITE wa_dt-erfmg6 TO wa_dt-erfmg6t UNIT wa_dt2-erfme.
            MODIFY i_dt FROM wa_dt TRANSPORTING charg6 erfmg6 erfmg6t
            WHERE matnr EQ wa_dt2-matnr AND
                  splrv EQ wa_dt2-splrv AND
                  aufnr EQ wa_dt2-aufnr.
          ENDIF.

          wa_dt-erfmgtot = wa_dt-erfmgtot + wa_dt2-erfmg.

          MODIFY i_dt FROM wa_dt TRANSPORTING erfmgtot
          WHERE matnr EQ wa_dt2-matnr AND
                splrv EQ wa_dt2-splrv AND
                  aufnr EQ wa_dt2-aufnr.

          ld_batchnbr = ld_batchnbr + 1.

*          CLEAR: wa_dt,wa_dt2.

        ENDLOOP.
      ENDIF.
    ENDIF.

    CLEAR: wa_dt1.
  ENDLOOP.

* make 2 pairs of record! --> become 1 new record
* 2 record of wa_dt --> 1 record of wa_out
  CLEAR wa_out.
  CLEAR wa_dt.
  ld_indicator = 0.

  IF pa_excel IS INITIAL.
    LOOP AT i_dt INTO wa_dt.
      IF ld_indicator = 0.
        wa_out-werks = wa_dt-werks.
        wa_out-name1 = wa_dt-name1.
        wa_out-auart = wa_dt-auart.
        wa_out-aufnr = wa_dt-aufnr.
        wa_out-plnbez = wa_dt-plnbez.
        wa_out-maktg_f = wa_dt-maktg_f.
        wa_out-charg_f = wa_dt-charg_f.
        wa_out-matnr = wa_dt-matnr.
        wa_out-splrv = wa_dt-splrv.
        wa_out-maktg_r = wa_dt-maktg_r.
        wa_out-erfme = wa_dt-erfme.
        wa_out-charg1 = wa_dt-charg1.
        wa_out-erfmg1 = wa_dt-erfmg1.
        wa_out-charg2 = wa_dt-charg2.
        wa_out-erfmg2 = wa_dt-erfmg2.
        wa_out-charg3 = wa_dt-charg3.
        wa_out-erfmg3 = wa_dt-erfmg3.
        wa_out-charg4 = wa_dt-charg4.
        wa_out-erfmg4 = wa_dt-erfmg4.
        wa_out-charg5 = wa_dt-charg5.
        wa_out-erfmg5 = wa_dt-erfmg5.
        wa_out-charg6 = wa_dt-charg6.
        wa_out-erfmg6 = wa_dt-erfmg6.
        wa_out-erfmg1t = wa_dt-erfmg1t.
        wa_out-erfmg2t = wa_dt-erfmg2t.
        wa_out-erfmg3t = wa_dt-erfmg3t.
        wa_out-erfmg4t = wa_dt-erfmg4t.
        wa_out-erfmg5t = wa_dt-erfmg5t.
        wa_out-erfmg6t = wa_dt-erfmg6t.
        CONDENSE wa_out-erfmg1t.
        CONDENSE wa_out-erfmg2t.
        CONDENSE wa_out-erfmg3t.
        CONDENSE wa_out-erfmg4t.
        CONDENSE wa_out-erfmg5t.
        CONDENSE wa_out-erfmg6t.
        wa_out-erfmgtot = wa_dt-erfmgtot.
        wa_out-lot = wa_dt-lot.
        wa_out-vornr = wa_dt-vornr.
        wa_out-ltxa1 = wa_dt-ltxa1.
      ENDIF.

      IF ld_indicator = 1.
        wa_out-erfme_2 = wa_dt-erfme.
        wa_out-name1_2 = wa_dt-name1.
        wa_out-aufnr_2 = wa_dt-aufnr.
        wa_out-maktg_f_2 = wa_dt-maktg_f.
        wa_out-charg_f_2 = wa_dt-charg_f.
        wa_out-lot_2 = wa_dt-lot.
        wa_out-maktg_r_2 = wa_dt-maktg_r.
        wa_out-matnr_2 = wa_dt-matnr.
        wa_out-charg1_2 = wa_dt-charg1.
        wa_out-erfmg1_2 = wa_dt-erfmg1.
        wa_out-charg2_2 = wa_dt-charg2.
        wa_out-erfmg2_2 = wa_dt-erfmg2.
        wa_out-charg3_2 = wa_dt-charg3.
        wa_out-erfmg3_2 = wa_dt-erfmg3.
        wa_out-charg4_2 = wa_dt-charg4.
        wa_out-erfmg4_2 = wa_dt-erfmg4.
        wa_out-charg5_2 = wa_dt-charg5.
        wa_out-erfmg5_2 = wa_dt-erfmg5.
        wa_out-charg6_2 = wa_dt-charg6.
        wa_out-erfmg6_2 = wa_dt-erfmg6.
        wa_out-erfmgtot_2 = wa_dt-erfmgtot.
        wa_out-erfmg1t_2 = wa_dt-erfmg1t.
        wa_out-erfmg2t_2 = wa_dt-erfmg2t.
        wa_out-erfmg3t_2 = wa_dt-erfmg3t.
        wa_out-erfmg4t_2 = wa_dt-erfmg4t.
        wa_out-erfmg5t_2 = wa_dt-erfmg5t.
        wa_out-erfmg6t_2 = wa_dt-erfmg6t.
        CONDENSE wa_out-erfmg1t_2.
        CONDENSE wa_out-erfmg2t_2.
        CONDENSE wa_out-erfmg3t_2.
        CONDENSE wa_out-erfmg4t_2.
        CONDENSE wa_out-erfmg5t_2.
        CONDENSE wa_out-erfmg6t_2.

        wa_out-vornr_2 = wa_dt-vornr.
        wa_out-ltxa1_2 = wa_dt-ltxa1.
      ENDIF.

      IF ld_indicator = 1.
        PERFORM f_add_title CHANGING wa_out.
        APPEND wa_out TO i_out.
      ENDIF.

      AT LAST.
        IF ld_indicator = 0.
          PERFORM f_add_title CHANGING wa_out.
          APPEND wa_out TO i_out.
        ENDIF.
      ENDAT.

      ld_indicator = ld_indicator + 1.
      IF ld_indicator = 2.
        ld_indicator = 0.
        CLEAR wa_out.
      ENDIF.
    ENDLOOP.
  ENDIF.

*  break bcdik.

ENDFORM.                    " f_get_data
*&---------------------------------------------------------------------*
*&      Form  f_validate_data
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM f_validate_data.

ENDFORM.                    " f_validate_data
*&---------------------------------------------------------------------*
*&      Form  f_process_data
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM f_process_data.

*  CALL FUNCTION 'C14A_POPUP_LIST_DISPLAY'
*    EXPORTING
*      i_callback                    =
*      i_callback_program            =
*      i_title                       =
*      i_col                         =
*      i_row                         =
*      i_width                       =
*      i_height                      =
**     I_TEXT_WIDTH                  =
**     I_FLG_SHOW_PRINT_BUTTON       = ESP1_FALSE
**   EXCEPTIONS
**     NO_CALLBACK_SPECIFIED         = 1
**     OTHERS                        = 2
*            .
*  IF sy-subrc <> 0.
**   MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
**           WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4.
**ENDIF.

  IF NOT i_lock IS INITIAL.
    PERFORM f_popup_list
            USING 'F_WRITE_DISP_TICKET_LOCKED'
                  'List of LOCKED Order Number'
                  30
                  5
                  75
                  15
                  'X'.
  ENDIF.

ENDFORM.                    "f_process_data

*&---------------------------------------------------------------------*
*&      Form  F_POPUP_LIST
*&---------------------------------------------------------------------*
*&  This routine displays log in popup screen
*&---------------------------------------------------------------------*

FORM f_popup_list
     USING fu_form
           fu_title
           fu_col
           fu_row
           fu_width
           fu_height
           fu_flag_show_print_button.

  DATA: ld_formname(30) TYPE c,
        ld_repid LIKE sy-repid.

  ld_formname = fu_form.
  TRANSLATE ld_formname TO UPPER CASE.
  ld_repid = sy-repid.

  CALL FUNCTION 'C14A_POPUP_LIST_DISPLAY'
    EXPORTING
      i_callback              = ld_formname
      i_callback_program      = ld_repid
      i_title                 = fu_title
      i_col                   = fu_col
      i_row                   = fu_row
      i_width                 = fu_width
      i_height                = fu_height
      i_flg_show_print_button = fu_flag_show_print_button
    EXCEPTIONS
      no_callback_specified   = 1
      OTHERS                  = 2.
ENDFORM.                    " F_POPUP_ERROR_LIST

" f_process_data

*---------------------------------------------------------------------*
*       FORM F_WRITE_DISP_TICKET_LOCKED                               *
*---------------------------------------------------------------------*
*       ........                                                      *
*---------------------------------------------------------------------*
FORM f_write_disp_ticket_locked.
  LOOP AT i_lock INTO wa_lock.
    WRITE: / wa_lock-aufnr, wa_lock-msg.
    CLEAR: wa_lock.
  ENDLOOP.
ENDFORM.                    "f_write_disp_ticket_locked



*&---------------------------------------------------------------------*
*&      Form  f_print_form
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM f_print_form.

  DATA ld_count LIKE sy-tabix.
  DATA ld_mod LIKE sy-tabix.

  PERFORM f_determine_smrt_funcmod USING p_tdform
                                         d_smrt_funcmod
                                         d_frm_subrc.

*  CLEAR d_ctrl_param-no_dialog.

  IF d_frm_subrc IS INITIAL.
* call the generated function module of the form
*    IF p_disp = 'X'.
*      LOOP AT i_dt INTO wa_dt.
*
** One Spool
*        AT FIRST.
*          d_ctrl_param-no_close = 'X'.
*        ENDAT.
*
** to cater multiple printing
*        AT LAST.
*          d_ctrl_param-no_close = space.
*        ENDAT.
*
*        CALL FUNCTION d_smrt_funcmod
*             EXPORTING
*                  control_parameters = d_ctrl_param
*                  output_options     = d_output_opt
*                  user_settings      = space
*                  wa_out             = wa_dt
*             TABLES
*                  i_out              = i_dt.
*
** One Spool
*        d_ctrl_param-no_open = 'X'.
*      ENDLOOP.
*    ELSE.

    LOOP AT i_out INTO wa_out.
*      ld_count = ld_count + 1.
*      ld_mod = ld_count MOD 25.

* One Spool
      AT FIRST.
*      IF ld_mod = 1.
        d_ctrl_param-no_close = 'X'.
*      ENDIF.
      ENDAT.

* to cater multiple printing
*      IF ld_mod = 0.
*        d_ctrl_param-no_close = space.
*      ENDIF.

      AT LAST.
        d_ctrl_param-no_close = space.
      ENDAT.

      CALL FUNCTION d_smrt_funcmod
        EXPORTING
          control_parameters = d_ctrl_param
          output_options     = d_output_opt
          user_settings      = space
          wa_out             = wa_out
        TABLES
          i_out              = i_out.

* One Spool
*      IF ld_mod <> 0.
      d_ctrl_param-no_open = 'X'.
*      ELSE.
*        d_ctrl_param-no_open = space.
*      ENDIF.
    ENDLOOP.
*    ENDIF.

  ENDIF.

*  d_output_opt-tdnoprint = p_disp.

*  LOOP AT i_dt INTO wa_dt.
*
*    WRITE:/ wa_dt-werks, wa_dt-name1.
*    WRITE:/ 'DISPENSING TICKET BAHAN BAKU'.
*    WRITE:/ 'No. PODO:', wa_dt-aufnr.
*    WRITE:/ wa_dt-plnbez,wa_dt-maktg_f.
*    WRITE:/ 'No. BATCH:',wa_dt-charg_f.
*    WRITE:/ 'LOT:',wa_dt-lot.
*    SKIP 1.
*    WRITE:/ 'Bahan Baku',wa_dt-maktg_r.
*    WRITE:/ 'No. Cross Index',wa_dt-matnr.
*    WRITE:/ 'No. Analisa(1)',wa_dt-charg2,'No. Analisa(2)',wa_dt-charg3
  .
*    WRITE:/ 'Jumlah(1)',wa_dt-ERFMg2,wa_dt-ERFMe,
*            'Jumlah(2)',wa_dt-ERFMg3,wa_dt-ERFMe.
*    WRITE:/ 'Total',wa_dt-ERFMgtot,wa_dt-ERFMe.
*    SKIP 1.
*    WRITE:/ 'Paraf Operator'.
*    WRITE:/ 'Paraf Insp. QC'.
*    WRITE:/ 'Tgl. Timbang'.
*    SKIP 1.
*    WRITE:/ sy-uline.
*  ENDLOOP.



ENDFORM.                    " f_print_form
*&---------------------------------------------------------------------*
*&      Form  f_free_memory
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM f_free_memory.

  CLEAR: wa_dt,wa_dt1,wa_dt2,wa_hd,wa_tj02t,wa_objnr.
  CLEAR: i_dt,i_dt1,i_dt2,i_tj02t,i_objnr.
  REFRESH: i_dt,i_dt1,i_dt2,i_tj02t,i_objnr.

  CALL FUNCTION 'DEQUEUE_ALL'
* EXPORTING
*   _SYNCHRON       = ' '
            .

ENDFORM.                    " f_free_memory

*&---------------------------------------------------------------------*
*&      Form  f_get_printer_def
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM f_get_printer_def USING fu_uname
                       CHANGING fc_print.

  CLEAR fc_print.
  SELECT SINGLE spld INTO fc_print
                     FROM usr01
                     WHERE bname = fu_uname.

ENDFORM.                    " f_get_printer_def

*&---------------------------------------------------------------------*
*&      Form  F_EXCEL_LAYOUT
*&---------------------------------------------------------------------*
FORM f_excel_layout  TABLES   pt_excel    STRUCTURE zgdppst0010
                     USING    pv_template TYPE bds_propva
                              pv_file     TYPE localfile.

  DATA : l_iref_template    TYPE REF TO cl_bds_document_set,
         l_oref_container   TYPE REF TO cl_gui_custom_container,
         l_iref_control     TYPE REF TO i_oi_container_control,
         l_iref_document    TYPE REF TO i_oi_document_proxy,
         l_retcode          TYPE soi_ret_string.

  DATA : lt_signature       TYPE sbdst_signature,
         lw_signature       TYPE bapisignat,
         lt_uri             TYPE sbdst_uri,
         lw_uri             TYPE bapiuri,
         lt_sheet           TYPE soi_sheets_table,
         lw_sheet           TYPE soi_sheets.

  DATA : lt_fields          TYPE STANDARD TABLE OF rfc_fields,
         lv_last_row        TYPE i,
         lv_last_col        TYPE i.

  DATA : lv_top             TYPE i,
         lv_row             TYPE i,
         lv_subrc           TYPE sy-subrc,
         lv_text(256).

  CALL METHOD c_oi_container_control_creator=>get_container_control
    IMPORTING
      control = l_iref_control
      retcode = l_retcode.

  CHECK l_retcode = c_oi_errors=>ret_ok.

  CALL METHOD l_iref_control->init_control
    EXPORTING
      r3_application_name      = pv_template
      inplace_enabled          = 'X'
      inplace_scroll_documents = 'X'
      parent                   = l_oref_container
    IMPORTING
      retcode                  = l_retcode.

  CHECK l_retcode = c_oi_errors=>ret_ok.

  CREATE OBJECT l_iref_template.

  lw_signature-prop_name  = 'BDS_DESCRIPTION'.
  lw_signature-prop_value = pv_template.
  APPEND lw_signature TO lt_signature.

  REFRESH lt_uri.

  CALL METHOD l_iref_template->get_with_url
    EXPORTING
      classname       = 'ZDISPENSING'
      classtype       = 'OT'
      object_key      = 'ZOBJECT'
    CHANGING
      uris            = lt_uri
      signature       = lt_signature
    EXCEPTIONS
      nothing_found   = 1
      error_kpro      = 2
      internal_error  = 3
      parameter_error = 4
      not_authorized  = 5
      not_allowed     = 6.

  CLEAR lw_uri.

  READ TABLE lt_uri INTO lw_uri INDEX 1.

  CHECK sy-subrc = 0.

  CALL METHOD l_iref_control->get_document_proxy
    EXPORTING
      document_type  = 'Excel.Sheet'
    IMPORTING
      document_proxy = l_iref_document
      retcode        = l_retcode.

  CHECK l_retcode = c_oi_errors=>ret_ok.

  CALL METHOD l_iref_document->open_document
    EXPORTING
      document_url = lw_uri-uri
      open_inplace = 'X'
    IMPORTING
      retcode      = l_retcode.

  CHECK l_retcode = c_oi_errors=>ret_ok.

  FREE l_iref_error.

  CALL METHOD l_iref_document->get_spreadsheet_interface
    IMPORTING
      error           = l_iref_error
      sheet_interface = l_iref_spreadsheet.

  CALL METHOD l_iref_spreadsheet->get_sheets
    IMPORTING
      sheets = lt_sheet
      error  = l_iref_error.

  CHECK l_iref_error->error_code = c_oi_errors=>ret_ok.

  CLEAR lw_sheet.

  READ TABLE lt_sheet INTO lw_sheet INDEX 1.

  CHECK sy-subrc = 0.

  CALL METHOD l_iref_spreadsheet->select_sheet
    EXPORTING
      name  = lw_sheet-sheet_name
    IMPORTING
      error = l_iref_error.

  CHECK l_iref_error->error_code = c_oi_errors=>ret_ok.

  REFRESH lt_fields.

  CALL FUNCTION 'DP_GET_FIELDS_FROM_TABLE'
    TABLES
      data   = pt_excel
      fields = lt_fields.

*  lv_last_row = LINES( pt_excel ).
*
*  lv_last_col = LINES( lt_fields ).
*
*  CALL METHOD l_iref_spreadsheet->set_selection
*    EXPORTING
*      left    = 1
*      top     = 2
*      rows    = lv_last_row
*      columns = lv_last_col.
*
*  CALL METHOD l_iref_spreadsheet->insert_range
*    EXPORTING
*      columns = lv_last_col
*      rows    = lv_last_row
*      name    = pv_template.
*
*  CALL METHOD l_iref_spreadsheet->insert_one_table
*    EXPORTING
*      data_table   = pt_excel[]
*      fields_table = lt_fields
*      rangename    = pv_template.

  lv_top  = 2.

  LOOP AT pt_excel.
    PERFORM fill_cell USING lv_top 2 pt_excel-name1 'S' '1' '' ''.
    lv_row  = lv_top + 1.
    PERFORM fill_cell USING lv_row 2 'DISPENSING TICKET BAHAN BAKU' 'H' '1' '' ''.
    lv_row  = lv_row + 1.
    PERFORM f_text USING 'No. PODO :' pt_excel-aufnr '' '0' ''
                   CHANGING lv_text.
    PERFORM fill_cell USING lv_row 2 lv_text 'S' '1' '' ''.
    lv_row  = lv_row + 1.
    PERFORM fill_cell USING lv_row 2 pt_excel-maktg_f 'H1' '1' '' ''.
    lv_row  = lv_row + 1.
    PERFORM f_text USING 'No. BATCH :' pt_excel-charg_f '' '' ''
                   CHANGING lv_text.
    PERFORM fill_cell USING lv_row 2 lv_text 'S' '1' '' ''.
    lv_row  = lv_row + 1.
    PERFORM f_text USING 'No. :' pt_excel-lot '' '0' ''
                   CHANGING lv_text.
    PERFORM fill_cell USING lv_row 2 lv_text 'S' '1' '' ''.

    lv_row  = lv_row + 1.
    PERFORM fill_cell USING lv_row 1 'Opr./Phase :' '' '' '' ''.
    PERFORM f_text USING sy-datum '' '' '' 'D'
                   CHANGING lv_text.
    PERFORM fill_cell USING lv_row 3 lv_text '' '' '' ''.
    lv_row  = lv_row + 1.
    PERFORM f_text USING pt_excel-vornr pt_excel-ltxa1 '' '' ''
                   CHANGING lv_text.
    PERFORM fill_cell USING lv_row 1 lv_text '' '' '' ''.
    PERFORM fill_cell USING lv_row 3 sy-uname '' '' '' ''.
    lv_row  = lv_row + 1.
    PERFORM fill_cell USING lv_row 1 'Bahan Baku' '' '' '' ''.
    PERFORM fill_cell USING lv_row 2 pt_excel-maktg_r '' '' '' ''.
    lv_row  = lv_row + 1.
    PERFORM fill_cell USING lv_row 1 'No. Cross Index' '' '' '' ''.
    PERFORM fill_cell USING lv_row 2 pt_excel-matnr '' '' '' ''.
    lv_row  = lv_row + 1.
    PERFORM fill_cell USING lv_row 1 'Weighing Booth' '' '' '' ''.

    CASE pt_excel-werks.
      WHEN '0101'.
        lv_text = '1.1 / 1.2 / 2.1 / 2.2 / 2.3 / 3.1 / 3.2 / 3.3'.
        PERFORM fill_cell USING lv_row 2 lv_text '' '' '' ''.
        lv_row  = lv_row + 1.
        lv_text = '4.1 / 4.2 / 4.3 / 5.1 / 5.2 / 5.3 / 6.1 / 6.2'.
        PERFORM fill_cell USING lv_row 2 lv_text '' '' '' ''.
      WHEN '0102'.
        lv_text = '1.1 / 1.2 / 1.3'.
        PERFORM fill_cell USING lv_row 2 lv_text '' '' '' ''.
      WHEN '0901'.
        lv_text = '1.1 / 1.2 / 1.3 / 1.4 / 2.1 / 2.2 / 2.3'.
        PERFORM fill_cell USING lv_row 2 lv_text '' '' '' ''.
    ENDCASE.

* Batch
    PERFORM f_batch_line USING 'Int. Batch (1) :' pt_excel-charg1
                               'Int. Batch (2) :' pt_excel-charg2
                               'Jumlah (1) :' pt_excel-erfmg1t pt_excel-erfme
                               'Jumlah (2) :' pt_excel-erfmg2t pt_excel-erfme
                         CHANGING lv_row.
    PERFORM f_batch_line USING 'Int. Batch (3) :' pt_excel-charg3
                               'Int. Batch (4) :' pt_excel-charg4
                               'Jumlah (3) :' pt_excel-erfmg3t pt_excel-erfme
                               'Jumlah (4) :' pt_excel-erfmg4t pt_excel-erfme
                         CHANGING lv_row.
    PERFORM f_batch_line USING 'Int. Batch (5) :' pt_excel-charg5
                               'Int. Batch (6) :' pt_excel-charg6
                               'Jumlah (5) :' pt_excel-erfmg5t pt_excel-erfme
                               'Jumlah (6) :' pt_excel-erfmg6t pt_excel-erfme
                         CHANGING lv_row.

* Footer
    lv_row = lv_row + 2.
    PERFORM f_text USING 'Paraf Operator' '' '' '' ''
                   CHANGING lv_text.
    PERFORM fill_cell USING lv_row 1 lv_text '' '' '127' ''.
    PERFORM fill_cell USING lv_row 2 '' '' '' '127' ''.
    lv_row = lv_row + 1.
    PERFORM f_text USING 'Paraf Pengawas' '' '' '' ''
                   CHANGING lv_text.
    PERFORM fill_cell USING lv_row 1 lv_text '' '' '127' ''.
    PERFORM fill_cell USING lv_row 2 '' '' '' '127' ''.
    lv_row = lv_row + 1.
    PERFORM f_text USING 'Tanggal Timbang' '' '' '' ''
                   CHANGING lv_text.
    PERFORM fill_cell USING lv_row 1 lv_text '' '' '127' ''.
    PERFORM fill_cell USING lv_row 2 '' '' '' '127' ''.

    lv_top = lv_top + 26.
  ENDLOOP.

  CALL METHOD l_iref_document->save_as
    EXPORTING
      file_name = pv_file
    IMPORTING
      retcode   = l_retcode.

  IF l_retcode = 'OK'.
    lv_subrc = 0.
  ELSE.
    lv_subrc = 4.
  ENDIF.

  CALL METHOD l_iref_document->release_document
    IMPORTING
      retcode = l_retcode.

  FREE : l_iref_spreadsheet, l_iref_document.

  CALL METHOD l_iref_control->release_all_documents.

  CALL METHOD l_iref_control->destroy_control.

  IF lv_subrc IS INITIAL.
    MESSAGE 'Generate Excel file' TYPE 'S'.
  ENDIF.
ENDFORM.                    " F_EXCEL_LAYOUT

*&---------------------------------------------------------------------*
*&      Form  FILL_CELL
*&---------------------------------------------------------------------*
FORM fill_cell  USING    i j val font align typ merge.
  DATA : ranges           TYPE STANDARD TABLE OF soi_range_item
                          WITH DEFAULT KEY,
         excel_input      TYPE STANDARD TABLE OF soi_generic_item
                          WITH DEFAULT KEY,
         cells            TYPE soi_cell_table,
         items            TYPE soi_cell_item,
         rangeitem        LIKE LINE OF ranges,
         excel_input_wa   LIKE LINE OF excel_input.

  DATA : columns_number   TYPE i,
         rows_number      TYPE i,
         lv_size          TYPE i,
         lv_bold          TYPE i,
         lv_italic        TYPE i.

  columns_number = 1.
  rows_number = 1.

  CALL METHOD l_iref_spreadsheet->insert_range_dim
    EXPORTING
      name     = 'cell'
      no_flush = 'X'
      top      = i
      left     = j
      rows     = rows_number
      columns  = columns_number
    IMPORTING
      error    = l_iref_error.
*  APPEND l_iref_error.

  REFRESH : ranges, excel_input.
  rangeitem-name    = 'cell'.
  rangeitem-columns = 1.
  rangeitem-rows    = 1.
  APPEND rangeitem TO ranges.

  excel_input_wa-column = 1.
  excel_input_wa-row    = 1.
  excel_input_wa-value  = val.
  APPEND excel_input_wa TO excel_input.

  CALL METHOD l_iref_spreadsheet->set_ranges_data
    EXPORTING
      ranges   = ranges
      contents = excel_input
      no_flush = 'X'
    IMPORTING
      error    = l_iref_error.
*  APPEND doi_errors.

  CASE font.
    WHEN 'H'.
      lv_size    = 16.
      lv_bold    = 1.
      lv_italic  = -1.
    WHEN 'H1'.
      lv_size    = 14.
      lv_bold    = 1.
      lv_italic  = -1.
    WHEN 'S'.
      lv_size    = -1.
      lv_bold    = 1.
      lv_italic  = -1.
    WHEN space.
      lv_size    = -1.
      lv_bold    = -1.
      lv_italic  = -1.
    WHEN OTHERS.
      lv_size    = -1.
      lv_bold    = -1.
      lv_italic  = 1.
  ENDCASE.

  CALL METHOD l_iref_spreadsheet->set_font
    EXPORTING
      rangename = 'cell'
      family    = space
      size      = lv_size
      bold      = lv_bold
      italic    = lv_italic
      align     = align
      no_flush  = 'X'.

  CALL METHOD l_iref_spreadsheet->set_frame
    EXPORTING
      rangename = 'cell'
      typ       = typ
      color     = space.

  CALL METHOD l_iref_spreadsheet->fit_widest
    EXPORTING
      name     = space
      no_flush = 'X'.

  IF merge IS NOT INITIAL.
*    items-left    = 1.
*    items-rows    = i.
    items-columns = 3.
    APPEND items TO cells.

    CALL METHOD l_iref_spreadsheet->cell_format
      EXPORTING
        no_flush = 'X'
        cells    = cells.
  ENDIF.

  REFRESH : ranges, excel_input, cells.
ENDFORM.                    " FILL_CELL

*&---------------------------------------------------------------------*
*&      Form  F_FILENAME_F4
*&---------------------------------------------------------------------*
FORM f_filename_f4  USING    fu_filename
                    CHANGING fc_filename.
  DATA : lv_path   TYPE string.

  CALL METHOD cl_gui_frontend_services=>directory_browse
    EXPORTING
      window_title    = 'File Directory'
      initial_folder  = 'C:'
    CHANGING
      selected_folder = lv_path.

  CALL METHOD cl_gui_cfw=>flush.

  CONCATENATE lv_path '\' fu_filename sy-datum '.xls' INTO fc_filename.

ENDFORM.                    " F_FILENAME_F4

*&---------------------------------------------------------------------*
*&      Form  F_TEXT
*&---------------------------------------------------------------------*
FORM f_text  USING    fu_text1 fu_text2 fu_separated fu_lead fu_format
             CHANGING fc_text.

  DATA : lv_text1(256),
         lv_text2(256).

  lv_text1  = fu_text1.
  lv_text2  = fu_text2.

  CLEAR fc_text.

  IF fu_lead IS NOT INITIAL.
    SHIFT lv_text2 LEFT DELETING LEADING fu_lead.
  ENDIF.

  CASE fu_format.
    WHEN 'D'.
      WRITE fu_text1 TO lv_text1 DD/MM/YYYY.
  ENDCASE.

  CONCATENATE lv_text1 lv_text2
  INTO fc_text
  SEPARATED BY fu_separated.

  IF fu_lead = 'space'.
    SHIFT fc_text LEFT DELETING LEADING space.
  ENDIF.
ENDFORM.                    " F_TEXT

*&---------------------------------------------------------------------*
*&      Form  F_BATCH_LINE
*&---------------------------------------------------------------------*
FORM f_batch_line  USING    fu_text1 fu_charg1
                            fu_text2 fu_charg2
                            fu_text3 fu_erfmg1t fu_erfme1
                            fu_text4 fu_erfmg2t fu_erfme2
                   CHANGING fc_row.

  DATA : lv_text(256).

  fc_row = fc_row + 1.
  PERFORM f_text USING fu_text1 fu_charg1 '' '' ''
                 CHANGING lv_text.
  PERFORM fill_cell USING fc_row 1 lv_text '' '' '' ''.
  PERFORM f_text USING fu_text2 fu_charg2 '' '' ''
                 CHANGING lv_text.
  PERFORM fill_cell USING fc_row 2 lv_text '' '' '' ''.
  fc_row = fc_row + 1.
  IF fu_erfmg1t IS NOT INITIAL.
    PERFORM f_text USING fu_erfmg1t fu_erfme1 '' 'space' ''
                   CHANGING lv_text.
  ELSE.
    CLEAR lv_text.
  ENDIF.
  PERFORM f_text USING fu_text3 lv_text '' '' ''
                 CHANGING lv_text.
  PERFORM fill_cell USING fc_row 1 lv_text '' '' '' ''.
  IF fu_erfmg2t IS NOT INITIAL.
    PERFORM f_text USING fu_erfmg2t fu_erfme2 '' 'space' ''
                   CHANGING lv_text.
  ELSE.
    CLEAR lv_text.
  ENDIF.
  PERFORM f_text USING fu_text4 lv_text '' '' ''
                 CHANGING lv_text.
  PERFORM fill_cell USING fc_row 2 lv_text '' '' '' ''.
ENDFORM.                    " F_BATCH_LINE

*&---------------------------------------------------------------------*
*&      Form  F_ADD_TITLE
*&---------------------------------------------------------------------*
FORM f_add_title  CHANGING fs_out TYPE zgdppst0011.
  fs_out-mtart  = p_mtart.
  CASE p_mtart.
    WHEN 'ZRM'.
      fs_out-title   = 'DISPENSING TICKET BAHAN BAKU'.
      fs_out-bahan   = 'Bahan Baku'.
      fs_out-timbang = 'Tgl. Timbang'.
    WHEN 'ZPM'.
      fs_out-title   = 'DISPENSING TICKET BAHAN KEMAS'.
      fs_out-bahan   = 'Bahan Kemas'.
      fs_out-timbang = 'Tgl. Penyiapan PM'.
  ENDCASE.
ENDFORM.                    " F_ADD_TITLE
