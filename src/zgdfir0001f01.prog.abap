*----------------------------------------------------------------------*
*   INCLUDE ZGDFIR0001F01                                        *
*----------------------------------------------------------------------*
FORM f_init_data.
  SELECT *
    FROM t247
    INTO CORRESPONDING FIELDS OF TABLE t_period
    WHERE spras EQ sy-langu.

  IF so_budat-low(6) EQ so_budat-high(6).
    SELECT SINGLE ktx
      FROM t247
      INTO va_ktxlow
      WHERE spras EQ sy-langu AND
            mnr   EQ so_budat-low+4(2).
    CONCATENATE va_ktxlow so_budat-low(4) INTO va_month
      SEPARATED BY space.
  ELSE.
    SELECT SINGLE ktx
      FROM t247
      INTO va_ktxlow
      WHERE spras EQ sy-langu AND
            mnr   EQ so_budat-low+4(2).
    SELECT SINGLE ktx
      FROM t247
      INTO va_ktxhigh
      WHERE spras EQ sy-langu AND
            mnr   EQ so_budat-high+4(2).

    CONCATENATE va_ktxlow so_budat-low(4) INTO va_ktxlow
      SEPARATED BY space.
    CONCATENATE va_ktxhigh so_budat-high(4) INTO va_ktxhigh
      SEPARATED BY space.
    CONCATENATE va_ktxlow 'to' va_ktxhigh INTO va_month
      SEPARATED BY space.
  ENDIF.

  SELECT *
    FROM zffeerpt
    INTO CORRESPONDING FIELDS OF TABLE t_zffeerpt
    WHERE versc EQ pa_versc.
  t_column[] = t_zffeerpt[].
  SORT t_zffeerpt BY ekgrp bsart.
  DELETE ADJACENT DUPLICATES FROM t_zffeerpt COMPARING ekgrp bsart.
  SORT t_column BY colmn.
  DELETE ADJACENT DUPLICATES FROM t_column COMPARING colmn.

  SELECT *
    FROM zgdfidt0001
    INTO CORRESPONDING FIELDS OF TABLE t_zgdfidt0001
    FOR ALL ENTRIES IN t_zffeerpt
    WHERE ekgrp EQ t_zffeerpt-ekgrp AND
          bsart EQ t_zffeerpt-bsart.
  SORT t_zgdfidt0001 BY hkont_mt.
  DELETE ADJACENT DUPLICATES FROM t_zgdfidt0001 COMPARING hkont_mt.

  ra_hkont-low    = '0315300210'.
  ra_hkont-sign   = 'E'.
  ra_hkont-option = 'EQ'.
  APPEND ra_hkont.
  ra_hkont-low    = '0142100020'.
  ra_hkont-sign   = 'E'.
  ra_hkont-option = 'EQ'.
  APPEND ra_hkont.
  LOOP AT t_zgdfidt0001.
    ra_hkont-low    = t_zgdfidt0001-hkont_mt.
    ra_hkont-sign   = 'E'.
    ra_hkont-option = 'EQ'.
    APPEND ra_hkont.
  ENDLOOP.

  IF radio3 EQ 'X'.
    SELECT *
      FROM zffeerange
      INTO CORRESPONDING FIELDS OF TABLE t_zffeerange
      WHERE versr EQ pa_versr.
    DESCRIBE TABLE t_zffeerange LINES va_zrow1.
  ENDIF.
ENDFORM.                    "f_init_data

*---------------------------------------------------------------------*
*       FORM f_get_data                                               *
*---------------------------------------------------------------------*
*       ........                                                      *
*---------------------------------------------------------------------*
FORM f_get_data.
  DATA: ld_adrnr LIKE t001-adrnr.

  IF NOT t_zffeerpt[] IS INITIAL.
    SELECT *
      FROM s911
      INTO CORRESPONDING FIELDS OF TABLE t_s911
      FOR ALL ENTRIES IN t_zffeerpt
      WHERE bukrs IN so_bukrs         AND
            ekgrp EQ t_zffeerpt-ekgrp AND
            bsart EQ t_zffeerpt-bsart AND
            belnr NE space            AND
            budat IN so_budat.
  ENDIF.

*--- ambil nama company ( ADRC )
  IF NOT t_s911[] IS INITIAL.
    LOOP AT t_s911.
      t_name1-bukrs = t_s911-bukrs.
      COLLECT t_name1.
      t_xblnr-belnr = t_s911-belnr.
      t_xblnr-budat = t_s911-budat.
      t_xblnr-stjah = t_s911-stjah.
      COLLECT t_xblnr.
    ENDLOOP.
  ENDIF.
  IF NOT t_name1[] IS INITIAL.
    SORT t_name1 BY bukrs.
    LOOP AT t_name1.
      SELECT SINGLE adrnr
        FROM t001
        INTO ld_adrnr
        WHERE bukrs EQ t_name1-bukrs.
      IF sy-subrc EQ 0.
        SELECT SINGLE name1 sort2
          FROM adrc
          INTO (t_name1-name1, t_name1-sort2)
          WHERE addrnumber EQ ld_adrnr.
        IF sy-subrc EQ 0.
          MODIFY t_name1 TRANSPORTING name1 sort2.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDIF.

  IF NOT t_name1[] IS INITIAL.
    LOOP AT t_name1.
      ra_kunnr-low    = t_name1-sort2.
      ra_kunnr-sign   = 'I'.
      ra_kunnr-option = 'EQ'.
      APPEND ra_kunnr.
    ENDLOOP.

    SELECT *
      FROM knb1
      INTO CORRESPONDING FIELDS OF TABLE t_knb1
      WHERE kunnr IN ra_kunnr AND
            bukrs EQ '8160'.
  ENDIF.

  IF NOT t_xblnr[] IS INITIAL.
    SORT t_xblnr BY belnr budat stjah.
*--- ambil no. invoice ( BKPF )
    SELECT *
      FROM bkpf
      INTO CORRESPONDING FIELDS OF TABLE t_bkpf
      FOR ALL ENTRIES IN t_xblnr
      WHERE bukrs EQ '8160'        AND
            belnr EQ t_xblnr-belnr AND
            budat EQ t_xblnr-budat AND
            gjahr EQ t_xblnr-stjah
      ORDER BY PRIMARY KEY.   "SOH: Shell SCI Adjustment 20240222 KRS

    IF NOT t_bkpf[] IS INITIAL.
      t_bkpf1[] = t_bkpf[].
      DELETE ADJACENT DUPLICATES FROM t_bkpf1
        COMPARING belnr budat gjahr.
*--- ambil VAT OUT & Customer ( BSEG )
      SELECT bukrs belnr gjahr kunnr buzei dmbtr hkont
        FROM bseg
        INTO CORRESPONDING FIELDS OF TABLE t_bseg
        FOR ALL ENTRIES IN t_bkpf1
        WHERE bukrs EQ '8160'        AND
              belnr EQ t_bkpf1-belnr AND
              gjahr EQ t_bkpf1-gjahr
        ORDER BY PRIMARY KEY.     "SOH: Shell SCI Adjustment 20240222 KRS

      IF NOT t_bseg[] IS INITIAL.
        t_bseg_h[] = t_bseg[].
        DELETE t_bseg_h WHERE hkont IN ra_hkont.
        t_bseg_c[] = t_bseg[].
        DELETE t_bseg_c WHERE kunnr EQ space.
      ENDIF.

      IF NOT t_bseg_h[] IS INITIAL.
        SORT t_bseg_h BY belnr gjahr hkont.
        LOOP AT t_bseg_h.
          CASE t_bseg_h-hkont.
            WHEN '0315300210'.
              t_bseg_v-belnr = t_bseg_h-belnr.
              t_bseg_v-gjahr = t_bseg_h-gjahr.
              t_bseg_v-dmbtr = t_bseg_h-dmbtr.
              COLLECT t_bseg_v.
            WHEN '0841170012'.
              t_bseg_s-belnr = t_bseg_h-belnr.
              t_bseg_s-gjahr = t_bseg_h-gjahr.
              t_bseg_s-dmbtr = t_bseg_h-dmbtr.
              COLLECT t_bseg_s.
            WHEN '0142100020'.
              t_bseg_p-belnr = t_bseg_h-belnr.
              t_bseg_p-gjahr = t_bseg_h-gjahr.
              t_bseg_p-dmbtr = t_bseg_h-dmbtr.
              COLLECT t_bseg_p.
          ENDCASE.
        ENDLOOP.
      ENDIF.
    ENDIF.
  ENDIF.
ENDFORM.                    "f_get_data

*---------------------------------------------------------------------*
*       FORM f_print_data                                             *
*---------------------------------------------------------------------*
*       ........                                                      *
*---------------------------------------------------------------------*
FORM f_print_data.
  CASE 'X'.
    WHEN radio1.
      PERFORM f_alv TABLES t_result1.
    WHEN radio2.
      PERFORM f_alv TABLES t_result21.
    WHEN radio3.
      PERFORM f_alv TABLES t_result32.
    WHEN radio4.
      PERFORM f_alv TABLES t_result41.
    WHEN radio5.
      PERFORM f_alv TABLES t_result5.
    WHEN radio6.
      SUBMIT zgdfi_e0001
        USING SELECTION-SCREEN '9000'
        WITH p_crb EQ space
        WITH p_rep EQ 'X'
        USING SELECTION-SET 'ZGDFIR0001'
        AND RETURN.
  ENDCASE.
ENDFORM.                    "f_print_data

*---------------------------------------------------------------------*
*       FORM f_alv                                                    *
*---------------------------------------------------------------------*
*       ........                                                      *
*---------------------------------------------------------------------*
*  -->  FT_DATA                                                       *
*---------------------------------------------------------------------*
FORM f_alv TABLES ft_report.
  PERFORM f_gui_message USING 'Write Data in Progress ...' ''.
  PERFORM f_clear_alv_data.
  PERFORM f_build_fieldcat    TABLES  ft_report.
  PERFORM f_build_layout      USING   d_layout.
  PERFORM f_build_sortfield   USING   t_alv_isort[].
  PERFORM f_build_event       TABLES  t_alv_event[].
  PERFORM f_build_event_exit.
  PERFORM f_build_print       USING   d_print.
*  PERFORM f_alv_variant_exist USING   p_vari
*                                      d_alv_variant.

  CALL FUNCTION 'REUSE_ALV_LIST_DISPLAY'
    EXPORTING
*   I_INTERFACE_CHECK              = ' '
*   I_BYPASSING_BUFFER             =
*   I_BUFFER_ACTIVE                = ' '
    i_callback_program             = d_repid
    i_callback_pf_status_set       = 'F_SET_PF_STATUS'
    i_callback_user_command        = 'F_USER_COMMAND'
*   I_STRUCTURE_NAME               =
    is_layout                      = d_layout
    it_fieldcat                    = t_alv_fieldcat[]
*   IT_EXCLUDING                   =
*   IT_SPECIAL_GROUPS              =
    it_sort                        = t_alv_isort[]
*   IT_FILTER                      =
*   IS_SEL_HIDE                    =
    i_default                      = 'X'
    i_save                         = 'A'
    is_variant                     = d_alv_variant
    it_events                      = t_alv_event[]
    it_event_exit                  = t_event_exit[]
    is_print                       = d_print
*   IS_REPREP_ID                   =
*   I_SCREEN_START_COLUMN          = 0
*   I_SCREEN_START_LINE            = 0
*   I_SCREEN_END_COLUMN            = 0
*   I_SCREEN_END_LINE              = 0
* IMPORTING
*   E_EXIT_CAUSED_BY_CALLER        =
*   ES_EXIT_CAUSED_BY_USER         =
    TABLES
      t_outtab                       = ft_report
   EXCEPTIONS
     program_error                  = 1
     OTHERS                         = 2.
  IF sy-subrc <> 0.
* MESSAGE ID SY-MSGID TYPE SY-MSGTY NUMBER SY-MSGNO
*         WITH SY-MSGV1 SY-MSGV2 SY-MSGV3 SY-MSGV4.
  ENDIF.
ENDFORM.                    "f_alv

*---------------------------------------------------------------------*
*       FORM f_fieldcat                                               *
*---------------------------------------------------------------------*
*       ........                                                      *
*---------------------------------------------------------------------*
FORM f_build_fieldcat TABLES ft_report.
  DATA: ld_jdl(40),
        ld_jdl1(40),
        ld_jdl2(40),
        ld_jdl3(40).

  REFRESH: t_alv_fieldcat.
  CASE 'X'.
    WHEN radio1.
      PERFORM f_fieldcatg USING ft_report:
        'BUKRS' 'S911' 'BUKRS' '' '' '' '' '' '' '' '' '' '' '' '' 'X',
        'NAME1' '' '' '' '30' 'Company' '' '' '' '' '' '' '' '' '' 'X',
        'KUNNR' 'KNA1' 'KUNNR' '' '' '' '' '' '' '' '' '' '' '' '' 'X',
        'BELNR' 'S911' 'BELNR' '' '' '' '' 'X' '' '' '' '' '' '' '' 'X',
        'XBLNR' '' '' '' '16' 'No.Invoice' '' '' '' '' '' '' '' '' 'X' '',
        'FAKTURNO' '' '' '' '20' 'Faktur Pajak No.' '' '' '' '' '' '' '' '' '' '',
        'BLDAT' '' '' '' '10' 'Date Inv.' '' '' '' '' '' '' '' '' '' 'X'.
      DEFINE mac_header1.
        read table t_column index &1.
        if sy-subrc eq 0 and not t_column is initial.
          ld_jdl = t_column-txt2.
          perform f_fieldcatg using ft_report:
            'FEE&1' '' '' '' '15' ld_jdl 'X' '' '' '' '' 'HWAER' ''
            '' '' ''.
        endif.
      END-OF-DEFINITION.
      mac_header1 : 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15,
                    16, 17.
      PERFORM f_fieldcatg USING ft_report:
        'TOTAL_FEE' '' '' '' '15' 'Total' 'X' '' '' '' '' 'HWAER' '' ''
        '' '',
        'DMBT1' '' '' '' '15' 'VAT OUT' 'X' '' '' '' '' 'HWAER' '' ''
        '' '',
        'DMBT2' '' '' '' '15' 'STAMP' 'X' '' '' '' '' 'HWAER' '' '' ''
        '',
        'DMBT3' '' '' '' '15' 'PREPAID' 'X' '' '' '' '' 'HWAER' '' '' ''
        '',
        'DUEDT' '' '' '' '10' 'Due Date' '' '' '' '' '' '' '' '' '' '',
        'TOTAL2' '' '' '' '15' 'GRAND TOTAL' 'X' '' '' '' '' 'HWAER' ''
        '' '' ''.

    WHEN radio2.
      PERFORM f_fieldcatg USING ft_report:
        'BUKRS' 'S911' 'BUKRS' '' '' '' '' '' '' '' '' '' '' '' '' 'X',
        'NAME1' '' '' '' '30' 'Company' '' '' '' '' '' '' '' '' '' 'X',
        'KUNNR' 'KNA1' 'KUNNR' '' '' '' '' '' '' '' '' '' '' '' '' 'X'.
      DEFINE mac_header1.
        read table t_column index &1.
        if sy-subrc eq 0 and not t_column is initial.
          concatenate t_column-txt2 'PO' into ld_jdl1
            separated by space.
          concatenate t_column-txt2 'VALUE' into ld_jdl2
            separated by space.
          concatenate t_column-txt2 'FEE' into ld_jdl3
            separated by space.
          perform f_fieldcatg using ft_report:
            'COUNT&1' '' '' '' '15' ld_jdl1 'X' '' '' '' '' '' '' '' ''
            '',
            'VALUE&1' '' '' '' '15' ld_jdl2 'X' '' '' '' '' 'HWAER' ''
            '' '' '',
            'FEE&1' '' '' '' '15' ld_jdl3 'X' '' '' '' '' 'HWAER' ''
            '' '' ''.
        endif.
      END-OF-DEFINITION.
      mac_header1 : 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15,
                    16.
      PERFORM f_fieldcatg USING ft_report:
        'TOTAL_COUNT' '' '' '' '15' 'Total PO' 'X' '' '' '' '' '' '' ''
        '' '',
        'TOTAL_VALUE' '' '' '' '15' 'Total Value' 'X' '' '' '' ''
        'HWAER' '' '' '' '',
        'TOTAL_FEE' '' '' '' '15' 'Total Fee' 'X' '' '' '' '' 'HWAER' ''
        '' '' ''.

    WHEN radio3.
      PERFORM f_fieldcatg USING ft_report:
        'KBETR' '' '' '' '11' 'RANGE' '' '' '' '' '' 'HWAER' '' '' 'R'
        'X'.
      DEFINE mac_header1.
        read table t_column index &1.
        if sy-subrc eq 0 and not t_column is initial.
          concatenate t_column-txt2 'PO' into ld_jdl1
            separated by space.
          concatenate t_column-txt2 'VALUE' into ld_jdl2
            separated by space.
          concatenate t_column-txt2 'FEE' into ld_jdl3
            separated by space.
          perform f_fieldcatg using ft_report:
            'COUNT&1' '' '' '' '15' ld_jdl1 'X' '' '' '' '' '' '' '' ''
            '',
            'VALUE&1' '' '' '' '15' ld_jdl2 'X' '' '' '' '' 'HWAER' ''
            '' '' '',
            'FEE&1' '' '' '' '15' ld_jdl3 'X' '' '' '' '' 'HWAER' ''
            '' '' ''.
        endif.
      END-OF-DEFINITION.
      mac_header1 : 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15,
                    16.
      PERFORM f_fieldcatg USING ft_report:
        'TOTAL_COUNT' '' '' '' '15' 'Total PO' 'X' '' '' '' '' '' '' ''
        '' '',
        'TOTAL_VALUE' '' '' '' '15' 'Total Value' 'X' '' '' '' ''
        'HWAER' '' '' '' '',
        'TOTAL_FEE' '' '' '' '15' 'Total Fee' 'X' '' '' '' '' 'HWAER' ''
        '' '' ''.

    WHEN radio4.
      PERFORM f_fieldcatg USING ft_report:
        'BUKRS' 'S911' 'BUKRS' '' '' '' '' '' '' '' '' '' '' '' '' 'X',
        'NAME1' '' '' '' '30' 'Company' '' '' '' '' '' '' '' '' '' 'X',
        'KUNNR' 'KNA1' 'KUNNR' '' '' '' '' '' '' '' '' '' '' '' '' 'X'.
      DEFINE mac_header1.
        read table t_period index &1.
        if sy-subrc eq 0 and not t_period is initial.
          concatenate t_period-ktx '(Rp)' into ld_jdl
            separated by space.
          perform f_fieldcatg using ft_report:
            'FEE&1' '' '' '' '15' ld_jdl 'X' '' '' '' '' 'HWAER' ''
            '' '' ''.
        endif.
      END-OF-DEFINITION.
      mac_header1 : 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12.
      PERFORM f_fieldcatg USING ft_report:
        'TOTAL_FEE' '' '' '' '15' 'Total' 'X' '' '' '' '' 'HWAER' ''
        '' '' '',
        'PERSEN' '' '' '' '8' '%' 'X' '' '2' '' '' '' '' '' '' ''.

    WHEN radio5.
      PERFORM f_fieldcatg USING ft_report:
        'COLMN' '' '' 'X' '' '' '' '' '' '' '' '' '' '' '' '',
        'TXT1' '' '' '' '30' 'DEPARTMENT' '' '' '' '' '' '' '' '' ''
        'X'.
      DEFINE mac_header1.
        read table t_period index &1.
        if sy-subrc eq 0 and not t_period is initial.
          concatenate t_period-ktx '(Rp)' into ld_jdl
            separated by space.
          perform f_fieldcatg using ft_report:
            'FEE&1' '' '' '' '15' ld_jdl 'X' '' '' '' '' 'HWAER' ''
            '' '' ''.
        endif.
      END-OF-DEFINITION.
      mac_header1 : 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12.
      PERFORM f_fieldcatg USING ft_report:
        'TOTAL_FEE' '' '' '' '15' 'Total' 'X' '' '' '' '' 'HWAER' ''
        '' '' '',
        'PERSEN' '' '' '' '8' '%' 'X' '' '2' '' '' '' '' '' '' ''.
  ENDCASE.
ENDFORM.                    " F_FIELDCAT

*---------------------------------------------------------------------*
*       FORM f_fieldcats                                              *
*---------------------------------------------------------------------*
*       ........                                                      *
*---------------------------------------------------------------------*
*  -->  FU_FNAME                                                      *
*  -->  FU_OUTLEN                                                     *
*  -->  FU_NOSIGN                                                     *
*  -->  FU_NOOUT                                                      *
*  -->  FU_TEXT                                                       *
*  -->  FU_REFTB                                                      *
*  -->  FU_REFFNAME                                                   *
*  -->  FU_DECIMALS                                                   *
*---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&      Form  F_FIELDCATG
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM f_fieldcatg USING    value(fu_types)
                          value(fu_fname)
                          value(fu_reftb)
                          value(fu_refld)
                          value(fu_noout)
                          value(fu_outln)
                          value(fu_fltxt)
                          value(fu_dosum)
                          value(fu_hotsp)
                          value(fu_dec)
                          value(fu_waers)
                          value(fu_meins)
                          value(fu_waers_f)
                          value(fu_meins_f)
                          value(fu_checkbox)
                          value(fu_just)
                          value(fu_key).

  DATA: ld_fieldcat  TYPE  slis_fieldcat_alv.
  CLEAR: ld_fieldcat.
  ld_fieldcat-tabname           = fu_types.
  ld_fieldcat-fieldname         = fu_fname.
  ld_fieldcat-ref_tabname       = fu_reftb.
  ld_fieldcat-ref_fieldname     = fu_refld.
  ld_fieldcat-no_out            = fu_noout.
  ld_fieldcat-outputlen         = fu_outln.
  ld_fieldcat-seltext_l         = fu_fltxt.
  ld_fieldcat-seltext_m         = fu_fltxt.
  ld_fieldcat-seltext_s         = fu_fltxt.
  ld_fieldcat-reptext_ddic      = fu_fltxt.
  ld_fieldcat-no_out            = fu_noout.
  ld_fieldcat-do_sum            = fu_dosum.
  ld_fieldcat-hotspot           = fu_hotsp.
  ld_fieldcat-decimals_out      = fu_dec.
  ld_fieldcat-currency          = fu_waers.
  ld_fieldcat-quantity          = fu_meins.
  ld_fieldcat-qfieldname        = fu_meins_f.
  ld_fieldcat-cfieldname        = fu_waers_f.
  ld_fieldcat-checkbox          = fu_checkbox.
  ld_fieldcat-just              = fu_just.
  ld_fieldcat-key               = fu_key.
  APPEND ld_fieldcat TO t_alv_fieldcat.
  CLEAR ld_fieldcat.
ENDFORM.                    " F_FIELDCATG

*---------------------------------------------------------------------*
*       FORM f_build_event                                            *
*---------------------------------------------------------------------*
*       ........                                                      *
*---------------------------------------------------------------------*
*  -->  FT_EVENTS                                                     *
*---------------------------------------------------------------------*
FORM f_build_event TABLES ft_events LIKE t_events.
  REFRESH: ft_events.
  CLEAR ft_events.
  ft_events-name = slis_ev_top_of_page.
  ft_events-form = 'F_TOP_OF_PAGE'.
  APPEND ft_events.

*  CLEAR ft_events.
*  ft_events-name = slis_ev_end_of_page.
*  ft_events-form = 'F_END_OF_PAGE'.
*  APPEND ft_events.

*  CLEAR ft_events.
*  ft_events-name = slis_ev_before_line_output.
*  ft_events-form = 'F_BEFORE_LINE_OUTPUT'.
*  APPEND ft_events.

*  CLEAR ft_events.
*  ft_events-name = slis_ev_after_line_output.
*  ft_events-form = 'F_AFTER_LINE_OUTPUT'.
*  APPEND ft_events.
*
*  CLEAR ft_events.
*  ft_events-name = slis_ev_subtotal_text.
*  ft_events-form = 'F_SUBTOTAL'.
*  APPEND ft_events.
ENDFORM.                    "f_build_event

*---------------------------------------------------------------------*
*       FORM f_build_event_exit                                       *
*---------------------------------------------------------------------*
*       ........                                                      *
*---------------------------------------------------------------------*
FORM f_build_event_exit.
  CLEAR t_event_exit.
  t_event_exit-ucomm = '&OUP'.
  t_event_exit-after = 'X'.
  APPEND t_event_exit.

  CLEAR t_event_exit.
  t_event_exit-ucomm = '&ODN'.
  t_event_exit-after = 'X'.
  APPEND t_event_exit.
ENDFORM.                    "f_build_event_exit

*---------------------------------------------------------------------*
*       FORM f_build_layout                                           *
*---------------------------------------------------------------------*
*       ........                                                      *
*---------------------------------------------------------------------*
*  -->  FU_LAYOUT                                                     *
*---------------------------------------------------------------------*
FORM f_build_layout USING fu_layout TYPE slis_layout_alv.
* fu_layout-f2code             = '&ETA'.
* fu_layout-zebra              = 'X'.
  fu_layout-colwidth_optimize  = space.
  fu_layout-no_colhead         = space.
  fu_layout-group_change_edit  = 'X'.
ENDFORM.                    "f_build_layout

*---------------------------------------------------------------------*
*       FORM f_build_print                                            *
*---------------------------------------------------------------------*
*       ........                                                      *
*---------------------------------------------------------------------*
*  -->  FU_PRINT                                                      *
*---------------------------------------------------------------------*
FORM f_build_print USING fu_print TYPE slis_print_alv.
  fu_print-no_print_listinfos = 'X'.
  fu_print-no_print_selinfos  = 'X'.
  fu_print-no_coverpage       = 'X'.
  fu_print-no_print_hierseq_item = 'X'.
ENDFORM.                    "f_build_print

*---------------------------------------------------------------------*
*       FORM f_build_sortfield                                        *
*---------------------------------------------------------------------*
*       ........                                                      *
*---------------------------------------------------------------------*
*  -->  FU_SORT                                                       *
*---------------------------------------------------------------------*
FORM f_build_sortfield USING fu_sort TYPE slis_t_sortinfo_alv.
  DATA: ld_sort TYPE slis_sortinfo_alv.

  CASE 'X'.
    WHEN radio1.
      CLEAR ld_sort.
      ld_sort-fieldname = 'KUNNR'.
      ld_sort-up        = 'X'.
      ld_sort-group     = 'UL'.
      ld_sort-subtot    = 'X'.
      APPEND ld_sort TO fu_sort.

    WHEN radio2.
      CLEAR ld_sort.
      ld_sort-fieldname = 'BUKRS'.
      ld_sort-up        = 'X'.
      APPEND ld_sort TO fu_sort.

    WHEN radio3.
      CLEAR ld_sort.
      ld_sort-fieldname = 'ZROW1'.
      ld_sort-up        = 'X'.
      ld_sort-subtot    = 'X'.
      APPEND ld_sort TO fu_sort.

    WHEN radio4.
      CLEAR ld_sort.
      ld_sort-fieldname = 'BUKRS'.
      ld_sort-up        = 'X'.
      APPEND ld_sort TO fu_sort.

    WHEN radio5.
      CLEAR ld_sort.
      ld_sort-fieldname = 'COLMN'.
      ld_sort-up        = 'X'.
      APPEND ld_sort TO fu_sort.
  ENDCASE.
ENDFORM.                    "f_build_sortfield

*---------------------------------------------------------------------*
*       FORM f_top_of_page                                            *
*---------------------------------------------------------------------*
*       ........                                                      *
*---------------------------------------------------------------------*
FORM f_top_of_page.
  PERFORM f_header_line1 USING ''.
  PERFORM f_header_line2 USING ''.
  PERFORM f_header_line3 USING ''.
  PERFORM f_header_line4 USING ''.
  PERFORM f_header_line5 USING ''.
  PERFORM f_header_line6 USING ''.
ENDFORM.                    "f_top_of_page

*&---------------------------------------------------------------------*
*&      Form  F_FREE_MEMORY
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM f_free_memory.

* here free all the internal table used in the program.

ENDFORM.                    " F_FREE_MEMORY
*&---------------------------------------------------------------------*
*&      Form  f_clear_alv_data
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM f_clear_alv_data.
  CLEAR:t_alv_fieldcat,
        t_alv_event,
        t_events,
        t_alv_isort,
        t_alv_filter,
        t_event_exit,
        d_alv_isort,
        d_alv_variant,
        d_alv_list_scroll,
        d_alv_sort_postn,
        d_alv_keyinfo,
        d_alv_fieldcat,
        d_alv_formname,
        d_alv_ucomm,
        d_alv_print,
        d_alv_repid,
        d_alv_tabix,
        d_alv_subrc,
        d_alv_screen_start_column,
        d_alv_screen_start_line,
        d_alv_screen_end_column,
        d_alv_screen_end_line,
        d_alv_layout,
        d_layout,
        d_repid,
        d_print.


  REFRESH: t_alv_fieldcat,
           t_alv_event,
           t_events,
           t_alv_isort,
           t_alv_filter,
           t_event_exit.

  d_repid = sy-repid.
ENDFORM.                    " f_clear_alv_data

*---------------------------------------------------------------------*
*       FORM f_set_pf_status                                          *
*---------------------------------------------------------------------*
FORM f_set_pf_status USING rt_extab TYPE slis_t_extab.
  sy-lsind = 0.
  SET PF-STATUS 'STANDARD'.
ENDFORM.                    " F_SET_PF_STATUS


*---------------------------------------------------------------------*
*       FORM f_gui_message                                            *
*---------------------------------------------------------------------*
FORM f_gui_message USING fu_text1 fu_text2.
  DATA: ld_text1(100)    TYPE c.

  CONCATENATE fu_text1 fu_text2 INTO ld_text1
              SEPARATED BY space.
  CALL FUNCTION 'SAPGUI_PROGRESS_INDICATOR'
    EXPORTING
      percentage = 0
      text       = ld_text1.
ENDFORM.                    "f_gui_message

*&---------------------------------------------------------------------*
*&      Form  F_ALV_VARIANT_EXIST
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM f_alv_variant_exist USING     fu_vari
                         CHANGING  fc_alv_variant STRUCTURE disvariant.

  IF NOT fu_vari IS INITIAL.
    MOVE fu_vari TO fc_alv_variant-variant.
    fc_alv_variant-report = d_repid.
    CALL FUNCTION 'REUSE_ALV_VARIANT_EXISTENCE'
      EXPORTING
        i_save        = 'A'
      CHANGING
        cs_variant    = fc_alv_variant
      EXCEPTIONS
        wrong_input   = 1
        not_found     = 2
        program_error = 3
        OTHERS        = 4.
    IF sy-subrc <> 0.
      IF NOT sy-msgid IS INITIAL.
        MESSAGE ID sy-msgid TYPE sy-msgty NUMBER sy-msgno
                WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
      ENDIF.
    ENDIF.
  ELSE.
    CLEAR fc_alv_variant.
    fc_alv_variant-report = sy-repid.
  ENDIF.
ENDFORM.                    " F_ALV_VARIANT_EXIST

*&---------------------------------------------------------------------*
*&      Form  f_validate_data
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM f_validate_data.
  DATA: ld_row    LIKE sy-tabix,
        ld_zbd1t  LIKE bseg-zbd1t,
        ld_tabix  TYPE sy-tabix,
        ld_grand  TYPE wertv9,
        ld_other  TYPE i,
        ld_kzwi1  LIKE s911-kzwi1.

  SORT t_s911 BY belnr budat stjah.
  SORT t_bkpf BY belnr budat gjahr.
  SORT t_bseg_c BY belnr gjahr.

  LOOP AT t_s911.
    t_main-vrsio = t_s911-vrsio.
    t_main-bukrs = t_s911-bukrs.
    t_main-belnr = t_s911-belnr.
    t_main-ebeln = t_s911-ebeln.
    t_main-stjah = t_s911-stjah.
    t_main-netwr = t_s911-netwr.
    t_main-hwaer = t_s911-hwaer.
    t_main-kzwi1 = t_s911-kzwi1.
    t_main-netwr = t_s911-netwr.

    ld_kzwi1 = ABS( t_s911-kzwi1 ).
    IF t_s911-ebeln(1) NE 'X'.
      READ TABLE t_zffeerange WITH KEY kbetr = ld_kzwi1.
      IF sy-subrc EQ 0.
        WRITE t_zffeerange-kbetr TO t_main-kbetr CURRENCY 'IDR'.
        t_main-zrow1 = t_zffeerange-zrow1.
      ELSE.
        CLEAR: t_main-kbetr, t_main-zrow1.
      ENDIF.
    ELSE.
      t_main-kbetr = 'OTHER'.
      t_main-zrow1 = va_zrow1 + 1.
      ld_other = 1.
    ENDIF.

    READ TABLE t_zffeerpt WITH KEY ekgrp = t_s911-ekgrp
                                   bsart = t_s911-bsart.
    IF sy-subrc EQ 0.
      t_main-colmn = t_zffeerpt-colmn.
    ELSE.
      CLEAR: t_main-colmn.
    ENDIF.

    READ TABLE t_bkpf WITH KEY belnr = t_s911-belnr
                               budat = t_s911-budat
                               gjahr = t_s911-stjah
    BINARY SEARCH.
    IF sy-subrc EQ 0.
      t_main-xblnr = t_bkpf-xblnr.
      t_main-bldat = t_bkpf-bldat.
      t_main-budat = t_bkpf-budat.
    ELSE.
      CLEAR: t_main-xblnr, t_main-bldat, t_main-budat.
    ENDIF.

    READ TABLE t_bseg_c WITH KEY belnr = t_s911-belnr
                                 gjahr = t_s911-stjah
    BINARY SEARCH.
    IF sy-subrc EQ 0.
      t_main-kunnr = t_bseg_c-kunnr.
    ELSE.
      CLEAR: t_main-kunnr.
    ENDIF.

    READ TABLE t_name1 WITH KEY bukrs = t_s911-bukrs.
    IF sy-subrc EQ 0.
      t_main-name1 = t_name1-name1.
      READ TABLE t_knb1 WITH KEY kunnr = t_name1-sort2.
      IF sy-subrc EQ 0.
        ld_zbd1t = t_knb1-zterm+2(2).
        t_main-duedt = t_main-bldat + ld_zbd1t.
      ELSE.
        CLEAR: t_main-duedt.
      ENDIF.
    ELSE.
      CLEAR: t_main-name1.
    ENDIF.
    COLLECT t_main.
  ENDLOOP.

  IF radio3 EQ 'X' AND
    ld_other IS INITIAL.
    t_main-kbetr = 'OTHER'.
    t_main-zrow1 = va_zrow1 + 1.
    t_main-kzwi1 = 0.
    t_main-netwr = 0.
    COLLECT t_main.
  ENDIF.

  CASE 'X'.
    WHEN radio1 OR
      radio2 OR
      radio3.
      DEFINE mac_trans1.
      when '&1'.
        t_result-fee&1   = t_main-kzwi1.
        t_result-value&1 = t_main-netwr.
        if ld_other is initial and
          t_main-kbetr eq 'OTHER'.
          t_result-count&1 = 0.
        else.
          if t_main-kzwi1 eq 0.
            t_result-count&1 = 0.
          elseif t_main-kzwi1 lt 0.
            t_result-count&1 = -1.
          else.
            t_result-count&1 = 1.
          endif.
        endif.
      END-OF-DEFINITION.

      SORT t_main BY belnr stjah.
      LOOP AT t_main.
        t_result-bukrs = t_main-bukrs.
        t_result-name1 = t_main-name1.
        t_result-kunnr = t_main-kunnr.
        t_result-belnr = t_main-belnr.
        t_result-xblnr = t_main-xblnr.
        t_result-ebeln = t_main-ebeln.
        t_result-bldat = t_main-bldat.
        t_result-hwaer = t_main-hwaer.
        t_result-dmbt1 = t_main-dmbt1.
        t_result-dmbt2 = t_main-dmbt2.
        t_result-dmbt3 = t_main-dmbt3.
        t_result-duedt = t_main-duedt.
        t_result-stjah = t_main-stjah.
        t_result-kbetr = t_main-kbetr.
        t_result-zrow1 = t_main-zrow1.

        READ TABLE t_column WITH KEY colmn = t_main-colmn.
        ld_row = sy-tabix.
        CASE ld_row.
            mac_trans1: 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14,
                        15, 16, 17.
        ENDCASE.
        COLLECT t_result.
        CLEAR: t_result.
      ENDLOOP.

    WHEN radio4 OR
      radio5.
      DEFINE mac_trans1.
      when '&1'.
        t_result4-fee&1   = t_main-kzwi1.
      END-OF-DEFINITION.

      SORT t_main BY belnr stjah.
      LOOP AT t_main.
        t_result4-bukrs = t_main-bukrs.
        t_result4-name1 = t_main-name1.
        t_result4-kunnr = t_main-kunnr.
        t_result4-colmn = t_main-colmn.
        t_result4-belnr = t_main-belnr.
        t_result4-xblnr = t_main-xblnr.
        t_result4-ebeln = t_main-ebeln.
        t_result4-budat = t_main-budat.
        t_result4-hwaer = t_main-hwaer.
        t_result4-dmbt1 = t_main-dmbt1.
        t_result4-dmbt2 = t_main-dmbt2.
        t_result4-dmbt3 = t_main-dmbt3.
        t_result4-duedt = t_main-duedt.
        t_result4-stjah = t_main-stjah.

        READ TABLE t_period WITH KEY mnr = t_main-budat+4(2).
        ld_row = sy-tabix.
        CASE ld_row.
            mac_trans1: 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13.
        ENDCASE.
        COLLECT t_result4.
        CLEAR: t_result4.
      ENDLOOP.
  ENDCASE.

  CASE 'X'.
    WHEN radio1.
      SORT t_result BY bukrs belnr.
    WHEN radio2.
      SORT t_result BY bukrs ebeln.
  ENDCASE.

  IF radio1 EQ 'X' OR
    radio2 EQ 'X' OR
    radio3 EQ 'X'.
    LOOP AT t_result.
      t_result-total_count = t_result-count1 + t_result-count2 +
                             t_result-count3 + t_result-count4 +
                             t_result-count5 + t_result-count6 +
                             t_result-count7 + t_result-count8 +
                             t_result-count9 + t_result-count10 +
                             t_result-count11 + t_result-count12 +
                             t_result-count13 + t_result-count14 +
                             t_result-count15 + t_result-count16 + t_result-count17.

      t_result-total_value = t_result-value1 + t_result-value2 +
                             t_result-value3 + t_result-value4 +
                             t_result-value5 + t_result-value6 +
                             t_result-value7 + t_result-value8 +
                             t_result-value9 + t_result-value10 +
                             t_result-value11 + t_result-value12 +
                             t_result-value13 + t_result-value14 +
                             t_result-value15 + t_result-value16 + t_result-value17.

      t_result-total_fee = t_result-fee1 + t_result-fee2 +
                           t_result-fee3 + t_result-fee4 +
                           t_result-fee5 + t_result-fee6 +
                           t_result-fee7 + t_result-fee8 +
                           t_result-fee9 + t_result-fee10 +
                           t_result-fee11 + t_result-fee12 +
                           t_result-fee13 + t_result-fee14 +
                           t_result-fee15 + t_result-fee16 + + t_result-fee17.

      MODIFY t_result TRANSPORTING total_count total_value total_fee.

      CASE 'X'.
        WHEN radio1.
          t_result1 = t_result.
          t_result1-ebeln = space.
          t_result1-kbetr = space.
          t_result1-zrow1 = space.
          COLLECT t_result1.

        WHEN radio2.
          t_result2 = t_result.
*          t_result2-belnr = space.
          t_result2-xblnr = space.
          t_result2-kbetr = space.
          t_result2-zrow1 = space.
          COLLECT t_result2.

        WHEN radio3.
          t_result3 = t_result.
          t_result3-belnr = space.
          t_result3-xblnr = space.
          t_result3-kunnr = space.
          COLLECT t_result3.
      ENDCASE.
    ENDLOOP.
  ELSEIF radio4 EQ 'X'.
    PERFORM f_get_ekpo.
    LOOP AT t_result4.
      t_result4-total_fee = t_result4-fee1 + t_result4-fee2 +
                            t_result4-fee3 + t_result4-fee4 +
                            t_result4-fee5 + t_result4-fee6 +
                            t_result4-fee7 + t_result4-fee8 +
                            t_result4-fee9 + t_result4-fee10 +
                            t_result4-fee11 + t_result4-fee12 + t_result4-fee13.

      MODIFY t_result4 TRANSPORTING total_fee.
      ADD t_result4-total_fee TO ld_grand.

      IF t_result4-bukrs = '8330'.
        CLEAR gt_ekpo.
        READ TABLE gt_ekpo WITH KEY ebeln = t_result4-ebeln.
        CASE gt_ekpo-werks.
          WHEN '3301'.
            CONCATENATE t_result4-name1 '1' INTO t_result4-name1
              SEPARATED BY '-'.
          WHEN '3302'.
            CONCATENATE t_result4-name1 '2' INTO t_result4-name1
              SEPARATED BY '-'.
        ENDCASE.
      ENDIF.
      IF t_result4-bukrs = '8360'.
        CLEAR gt_bseg.
        READ TABLE gt_bseg WITH KEY bukrs = '8160'
                                    belnr = t_result4-belnr
                                    gjahr = t_result4-stjah.
        IF gt_bseg-belnr IS NOT INITIAL.
          t_result4-name1 = gt_bseg-sgtxt.
        ENDIF.
      ENDIF.

      t_result41 = t_result4.
      t_result41-colmn = space.
      t_result41-ebeln = space.
      t_result41-belnr = space.
      t_result41-xblnr = space.
      t_result41-stjah = space.
      t_result41-budat = space.
      t_result41-duedt = space.
      COLLECT t_result41.
    ENDLOOP.
  ELSEIF radio5 EQ 'X'.
    LOOP AT t_result4.
      t_result4-total_fee = t_result4-fee1 + t_result4-fee2 +
                            t_result4-fee3 + t_result4-fee4 +
                            t_result4-fee5 + t_result4-fee6 +
                            t_result4-fee7 + t_result4-fee8 +
                            t_result4-fee9 + t_result4-fee10 +
                            t_result4-fee11 + t_result4-fee12 + t_result4-fee13.

      MODIFY t_result4 TRANSPORTING total_fee.

      ADD t_result4-total_fee TO ld_grand.
      t_result5 = t_result4.
      t_result5-bukrs = space.
      t_result5-name1 = space.
      t_result5-kunnr = space.
      t_result5-ebeln = space.
      t_result5-belnr = space.
      t_result5-xblnr = space.
      t_result5-stjah = space.
      t_result5-budat = space.
      t_result5-duedt = space.
      COLLECT t_result5.
    ENDLOOP.
  ENDIF.

  CASE 'X'.
    WHEN radio1.
      PERFORM f_get_zgdtxdt0003.

      SORT t_result1 BY belnr stjah.
      SORT t_bseg_v BY belnr gjahr.
      SORT t_bseg_s BY belnr gjahr.
      SORT gt_zgdtxdt0003 BY vbeln yeartx.
      LOOP AT t_result1.
        READ TABLE t_bseg_v WITH KEY belnr = t_result1-belnr
                                     gjahr = t_result1-stjah
        BINARY SEARCH.
        IF sy-subrc EQ 0.
          t_result1-dmbt1 = t_bseg_v-dmbtr.
        ELSE.
          CLEAR: t_result1-dmbt1.
        ENDIF.

        READ TABLE t_bseg_s WITH KEY belnr = t_result1-belnr
                                     gjahr = t_result1-stjah
        BINARY SEARCH.
        IF sy-subrc EQ 0.
          t_result1-dmbt2 = t_bseg_s-dmbtr.
        ELSE.
          CLEAR: t_result1-dmbt2.
        ENDIF.

        READ TABLE t_bseg_p WITH KEY belnr = t_result1-belnr
                                     gjahr = t_result1-stjah
        BINARY SEARCH.
        IF sy-subrc EQ 0.
          t_result1-dmbt3 = t_bseg_p-dmbtr.
        ELSE.
          CLEAR: t_result1-dmbt3.
        ENDIF.

        t_result1-total2 = t_result1-total_fee + t_result1-dmbt1 +
                           t_result1-dmbt2 - t_result1-dmbt3.

        CLEAR: gt_zgdtxdt0003.
        READ TABLE gt_zgdtxdt0003 WITH KEY vbeln = t_result1-belnr
                                           yeartx = t_result1-stjah.
        WRITE gt_zgdtxdt0003-fakturno TO t_result1-fakturno
          USING EDIT MASK '___.___-__._________'.

        MODIFY t_result1 TRANSPORTING dmbt1 dmbt2 dmbt3 total2 fakturno.
      ENDLOOP.

    WHEN radio2.
      PERFORM f_get_ekpo.
      SORT t_result2 BY bukrs.
      LOOP AT t_result2.
        IF t_result2-bukrs = '8330'.
          CLEAR gt_ekpo.
          READ TABLE gt_ekpo WITH KEY ebeln = t_result2-ebeln.
          CASE gt_ekpo-werks.
            WHEN '3301'.
              CONCATENATE t_result2-name1 '1' INTO t_result2-name1
                SEPARATED BY '-'.
            WHEN '3302'.
              CONCATENATE t_result2-name1 '2' INTO t_result2-name1
                SEPARATED BY '-'.
          ENDCASE.
        ENDIF.
        IF t_result2-bukrs = '8360'.
          CLEAR gt_bseg.
          READ TABLE gt_bseg WITH KEY bukrs = '8160'
                                      belnr = t_result2-belnr
                                      gjahr = t_result2-stjah.
          IF gt_bseg-belnr IS NOT INITIAL.
            t_result2-name1 = gt_bseg-sgtxt.
          ENDIF.

*            WHEN '3603'.
*              CONCATENATE t_result2-name1 '3' INTO t_result2-name1
*                SEPARATED BY '-'.
*            WHEN '3600'.
*              CASE gt_ekpo-lgort.
*                WHEN '1000' OR '1001'.
*                  CONCATENATE t_result2-name1 '1' INTO t_result2-name1
*                    SEPARATED BY '-'.
*                WHEN '1010' OR '1011'.
*                  CONCATENATE t_result2-name1 '2' INTO t_result2-name1
*                    SEPARATED BY '-'.
*              ENDCASE.
*          ENDCASE.
        ENDIF.
        t_result21 = t_result2.
        t_result21-belnr = space.
        t_result21-ebeln = space.
        t_result21-stjah = space.
        t_result21-bldat = space.
        t_result21-duedt = space.
        COLLECT t_result21.
        CLEAR: t_result21.
      ENDLOOP.

    WHEN radio3.
      DELETE t_result3 WHERE zrow1 EQ space.
      SORT t_result3 BY zrow1.
      LOOP AT t_result3.
        t_result31 = t_result3.
        t_result31-bukrs = space.
        t_result31-name1 = space.
        t_result31-ebeln = space.
        t_result31-stjah = space.
        t_result31-bldat = space.
        t_result31-duedt = space.
        COLLECT t_result31.
        CLEAR: t_result31.
      ENDLOOP.

      t_result32[] = t_result31[].

      SORT t_result31 BY zrow1.
      SORT t_zffeerange BY zrow1.
      LOOP AT t_zffeerange.
        READ TABLE t_result31 WITH KEY zrow1 = t_zffeerange-zrow1
        BINARY SEARCH.
        IF sy-subrc NE 0.
          WRITE t_zffeerange-kbetr TO t_result32-kbetr
          CURRENCY t_zffeerange-waers.
          t_result32-zrow1 = t_zffeerange-zrow1.
          t_result32-hwaer = t_zffeerange-waers.
          APPEND t_result32.
        ENDIF.
        CLEAR: t_result31.
      ENDLOOP.

    WHEN radio4.
      LOOP AT t_result41.
        IF NOT ld_grand IS INITIAL.
          t_result41-persen = ( t_result41-total_fee / ld_grand ) * 100.
        ELSE.
          CLEAR: t_result41-persen.
        ENDIF.
        MODIFY t_result41 TRANSPORTING persen.
      ENDLOOP.

    WHEN radio5.
      SORT t_result5 BY colmn.
      SORT t_zffeerpt BY colmn.
      LOOP AT t_result5.
        READ TABLE t_zffeerpt WITH KEY colmn = t_result5-colmn
        BINARY SEARCH.
        IF sy-subrc EQ 0.
          t_result5-txt1 = t_zffeerpt-txt1.
        ELSE.
          CLEAR: t_result5-txt1.
        ENDIF.
        IF NOT ld_grand IS INITIAL.
          t_result5-persen = ( t_result5-total_fee / ld_grand ) * 100.
        ELSE.
          CLEAR: t_result5-persen.
        ENDIF.
        MODIFY t_result5 TRANSPORTING txt1 persen.
      ENDLOOP.
  ENDCASE.
ENDFORM.                    " f_validate_data

*---------------------------------------------------------------------*
*       FORM f_user_command                                           *
*---------------------------------------------------------------------*
FORM f_user_command USING fu_ucomm    LIKE sy-ucomm
                          fu_selfield TYPE slis_selfield.

  DATA: lt_dynpread    LIKE dynpread OCCURS 0 WITH HEADER LINE.
  DATA: ld_bukrs LIKE bsid-bukrs,
        ld_gjahr LIKE bsid-gjahr.

  REFRESH: lt_dynpread.

  CASE fu_ucomm.
    WHEN '&IC1'.
      CASE fu_selfield-fieldname.
        WHEN 'BELNR'.
          ld_bukrs = '8160'.
          ld_gjahr = t_result1-stjah.
          SET PARAMETER ID 'BLN' FIELD fu_selfield-value.
          SET PARAMETER ID 'BUK' FIELD ld_bukrs.
          SET PARAMETER ID 'GJR' FIELD ld_gjahr.
          CALL TRANSACTION 'FB03' AND SKIP FIRST SCREEN.
      ENDCASE.

    WHEN '&POS'.
      PERFORM f_post_entries.
  ENDCASE.
ENDFORM.                    "f_user_command

*&---------------------------------------------------------------------*
*&      Form  f_post_entries
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM f_post_entries.

ENDFORM.                    " f_post_entries

*&---------------------------------------------------------------------*
*&      Form  F_F4_FOR_VARIANT_ALV
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
FORM f_f4_for_variant_alv CHANGING fc_variant.

  DATA: ld_variant LIKE disvariant.
  DATA: ld_repid   LIKE sy-repid.
  ld_repid = sy-repid.
  ld_variant-report   = ld_repid.
  ld_variant-username = sy-uname.

  CALL FUNCTION 'REUSE_ALV_VARIANT_F4'
    EXPORTING
      is_variant = ld_variant
      i_save     = 'A'
    IMPORTING
      es_variant = ld_variant
    EXCEPTIONS
      not_found  = 2.
  IF sy-subrc NE 0.
    MESSAGE ID sy-msgid TYPE 'S'      NUMBER sy-msgno
            WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4.
  ELSE.
    fc_variant = ld_variant-variant.
  ENDIF.
ENDFORM.                    " F_F4_FOR_VARIANT_ALV

*data: gs_lineinfo type kkblo_lineinfo.
FORM f_after_line_output USING lineinfo TYPE slis_lineinfo.
  BREAK-POINT.
ENDFORM.                    "f_after_line_output

*&---------------------------------------------------------------------*
*&      Form  F_HDR_PAD_TITLE1
*&---------------------------------------------------------------------*
*       Prepare the variable with the title text spaced correctly
*----------------------------------------------------------------------*
FORM f_hdr_pad_title1 USING v_left_text v_middle_text v_right_text.

  DATA:
      page_width TYPE i,       " Width of page
      middle_length TYPE i,    " Length of title text
      left_length TYPE i,      " Length of left text
      right_length TYPE i,     " Length of right text
      left_start TYPE i,       " Position on line for start of left tex
      middle_start TYPE i,     " Position on line for start of middl tex
      right_start TYPE i.      " Position on line for start of right tex

*--- Start with a blank title
  CLEAR d_hdr_title.
  page_width = sy-linsz - 1.

*--- Compute space on either side of title allowing vertical border
  COMPUTE middle_length = STRLEN( v_middle_text ).
  COMPUTE left_length = STRLEN( v_left_text ).
  COMPUTE right_length = STRLEN( v_right_text ).

  COMPUTE middle_start = ( sy-linsz - middle_length ) / 2.

*--- Allow for vertical lines
  left_start = 0.
  IF d_hdr_rpt_lines = 'X'.
    d_hdr_title(1) = sy-vline.
    d_hdr_title+page_width(1) = sy-vline.
    left_start = 1.
  ENDIF.
  right_start = sy-linsz - left_start - right_length - 1.
*--- Insert texts
  IF left_length <> 0.
    WRITE AT (left_length) v_left_text.
  ENDIF.
  IF middle_length <> 0.
    WRITE AT middle_start(middle_length) v_middle_text.
  ENDIF.
  IF right_length <> 0.
    WRITE AT right_start(right_length) v_right_text.
  ENDIF.
ENDFORM.                    " F_HDR_PAD_TITLE1

*&---------------------------------------------------------------------*
*&      Form  f_modify_screen
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM f_modify_screen.
  CASE 'X'.
    WHEN radio3.
      LOOP AT SCREEN.
        IF screen-group1 = 'VER'.
          screen-active = 1.
        ENDIF.
        MODIFY SCREEN.
      ENDLOOP.
    WHEN OTHERS.
      LOOP AT SCREEN.
        IF screen-group1 = 'VER'.
          screen-active = 0.
        ENDIF.
        MODIFY SCREEN.
      ENDLOOP.
  ENDCASE.
ENDFORM.                    " f_modify_screen

*&---------------------------------------------------------------------*
*&      Form  f_header_line1
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_0479   text
*----------------------------------------------------------------------*
FORM f_header_line1 USING fu_title.
  DATA: company(24) VALUE 'PT. TEMPO NAGADI TRADING',
        page_number(10) VALUE 'Page: nnnn',
        page(4).

*--- Page number
  page = sy-pagno.
  REPLACE 'nnnn' WITH page INTO page_number.

*--- Output line
  PERFORM f_hdr_pad_title1 USING company '' page_number.
ENDFORM.                    " f_header_line1

*&---------------------------------------------------------------------*
*&      Form  f_header_line2
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_0483   text
*----------------------------------------------------------------------*
FORM f_header_line2 USING fu_title.
  DATA: text1(50),
        budat_low(10),
        budat_high(10),
        date(10).

*--- Page number
  WRITE sy-datum TO date.

  CASE 'X'.
    WHEN radio1.
      text1 = 'a member of THE TEMPO GROUP'.
    WHEN radio2 OR
      radio3.
      text1 = 'REIMBURSEMENT AMOUNT'.
      CONCATENATE text1 va_month INTO text1 SEPARATED BY space.
    WHEN radio4 OR
      radio5.
      text1 = 'RECAPITULATION REIMBURSEMENT AMOUNT'.
  ENDCASE.

*--- Output line
  PERFORM f_hdr_pad_title1 USING text1 '' date.
ENDFORM.                    " f_header_line2

*&---------------------------------------------------------------------*
*&      Form  f_header_line3
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_0487   text
*----------------------------------------------------------------------*
FORM f_header_line3 USING fu_title.
  DATA: text2(50),
        time(8).

  CASE 'X'.
    WHEN radio1.
      text2 = 'BINA MULIA II BUILDING JL. HR. RASUNA SAID KAV.11'.
    WHEN radio2 OR
      radio4.
      text2 = 'BREAKDOWN BY COMPANY'.
    WHEN radio3 OR
      radio5.
      text2 = 'BREAKDOWN BY DEPARTMENT'.
  ENDCASE.
*--- Page number
  WRITE sy-uzeit TO time.

*--- Output line
  PERFORM f_hdr_pad_title1 USING text2 '' time.
ENDFORM.                    " f_header_line3

*&---------------------------------------------------------------------*
*&      Form  f_header_line4
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_0491   text
*----------------------------------------------------------------------*
FORM f_header_line4 USING fu_title.
  DATA: text3(50).

  CASE 'X'.
    WHEN radio1.
      text3 = 'JAKARTA 12950 - INDONESIA'.
    WHEN radio4 OR
      radio5.
      text3 = va_month.
  ENDCASE.

*--- Output line
  PERFORM f_hdr_pad_title1 USING text3 '' ''.
ENDFORM.                    " f_header_line4

*&---------------------------------------------------------------------*
*&      Form  f_header_line5
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_0495   text
*----------------------------------------------------------------------*
FORM f_header_line5 USING fu_title.
  DATA: text4(32) VALUE 'PURCHASE FEE ACCOUNT RECEIVABLE',
        middle_start TYPE i,
        middle_length TYPE i.

  CASE 'X'.
    WHEN radio1.
      middle_length = STRLEN( text4 ).
      COMPUTE middle_start = ( sy-linsz - middle_length ) / 2.

*--- Output line
      WRITE: / middle_start, text4.
  ENDCASE.
ENDFORM.                    " f_header_line5

*&---------------------------------------------------------------------*
*&      Form  f_header_line6
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_0499   text
*----------------------------------------------------------------------*
FORM f_header_line6 USING fu_title.
  DATA: text5(50) VALUE 'P.O',
        budat_low(10),
        budat_high(10),
        middle_start TYPE i,
        middle_length TYPE i.

  CASE 'X'.
    WHEN radio1.
      CONCATENATE text5 va_month INTO text5
        SEPARATED BY space.

      middle_length = STRLEN( text5 ).
      COMPUTE middle_start = ( sy-linsz - middle_length ) / 2.

*--- Output line
      WRITE: / middle_start, text5.
  ENDCASE.
ENDFORM.                    " f_header_line6

*&---------------------------------------------------------------------*
*&      Form  F_GET_EKPO
*&---------------------------------------------------------------------*
FORM f_get_ekpo .
  DATA: lt_result2 LIKE t_result2 OCCURS 0 WITH HEADER LINE.
  DATA: lt_result4 LIKE t_result4 OCCURS 0 WITH HEADER LINE.

  IF radio2 = 'X'.

    lt_result2[] = t_result2[].
    SELECT DISTINCT ebeln ebelp matnr bukrs werks lgort matkl menge meins
      INTO CORRESPONDING FIELDS OF TABLE gt_ekpo
      FROM ekpo FOR ALL ENTRIES IN lt_result2
      WHERE ebeln = lt_result2-ebeln
        AND bukrs = lt_result2-bukrs.

    SELECT *
      FROM bseg
      INTO CORRESPONDING FIELDS OF TABLE gt_bseg
      FOR ALL ENTRIES IN lt_result2
      WHERE bukrs = '8160'
        AND belnr = lt_result2-belnr
        AND gjahr = lt_result2-stjah
        AND koart = 'D'.

  ELSEIF radio4 = 'X'.

    lt_result4[] = t_result4[].
    SELECT DISTINCT ebeln ebelp matnr bukrs werks lgort matkl menge meins
      INTO CORRESPONDING FIELDS OF TABLE gt_ekpo
      FROM ekpo FOR ALL ENTRIES IN lt_result4
      WHERE ebeln = lt_result4-ebeln
        AND bukrs = lt_result4-bukrs.

    SELECT *
      FROM bseg
      INTO CORRESPONDING FIELDS OF TABLE gt_bseg
      FOR ALL ENTRIES IN lt_result4
      WHERE bukrs = '8160'
        AND belnr = lt_result4-belnr
        AND gjahr = lt_result4-stjah
        AND koart = 'D'.

  ENDIF.
*    DELETE t_result2 WHERE bukrs NE '8330'
*                       AND bukrs NE '8360'.

ENDFORM.                    " F_GET_EKPO

*&---------------------------------------------------------------------*
*&      Form  F_GET_ZGDTXDT0003
*&---------------------------------------------------------------------*
FORM f_get_zgdtxdt0003 .
  IF t_result1[] IS NOT INITIAL.
    SELECT bukrs brnch busln fakturno masatx batal returcount yeartx vbeln
      INTO CORRESPONDING FIELDS OF TABLE gt_zgdtxdt0003
      FROM zgdtxdt0003 FOR ALL ENTRIES IN t_result1
      WHERE bukrs = '8160'
        AND brnch = '8160'
        AND busln = '99'
        AND yeartx = t_result1-stjah
        AND vbeln = t_result1-belnr.
  ENDIF.
ENDFORM.                    " F_GET_ZGDTXDT0003
