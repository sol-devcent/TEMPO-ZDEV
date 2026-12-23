*----------------------------------------------------------------------*
*   INCLUDE ZTDS_REPORT_TEMPF01                                        *
*----------------------------------------------------------------------*

*---------------------------------------------------------------------*
*       FORM f_init_data                                              *
*---------------------------------------------------------------------*
*       ........                                                      *
*---------------------------------------------------------------------*
FORM f_init_data.

ENDFORM.                    "f_init_data

*---------------------------------------------------------------------*
*       FORM f_get_data                                               *
*---------------------------------------------------------------------*
*       ........                                                      *
*---------------------------------------------------------------------*
FORM f_get_data.
  DATA: BEGIN OF lt_mkpf OCCURS 0,
          bwart TYPE mseg-bwart,
          werks TYPE mseg-werks,
          matnr TYPE mseg-matnr,
          charg TYPE mseg-charg,
          budat TYPE mkpf-budat,
        END OF lt_mkpf.
  DATA: BEGIN OF lt_qals OCCURS 0,
          "          aufnr     TYPE qals-aufnr,
          werk      TYPE qals-werk,
          matnr     TYPE qals-matnr,
          charg     TYPE qals-charg,
          prueflos  TYPE qals-prueflos,
          lmenge01  TYPE qals-lmenge01,
          lmengezub TYPE qals-lmengezub,
          pastrterm TYPE qals-pastrterm,
          stat35    TYPE qals-stat35,
          stat34    TYPE qals-stat34,
          budat     TYPE qals-budat,
        END OF lt_qals.
  DATA: lt_qals1 TYPE STANDARD TABLE OF qals WITH HEADER LINE.
  DATA: lt_aufm TYPE STANDARD TABLE OF aufm WITH HEADER LINE.
  DATA: lt_qals_ceinm LIKE TABLE OF lt_qals WITH HEADER LINE.
  DATA: lt_qals_cinsm LIKE TABLE OF lt_qals WITH HEADER LINE.
  DATA: lt_result TYPE STANDARD TABLE OF t_result WITH HEADER LINE.
  DATA: ls_result LIKE LINE OF i_result.
  DATA: ls_result1 LIKE LINE OF i_result.
  DATA: lt_marc TYPE STANDARD TABLE OF marc WITH HEADER LINE.
  DATA: lv_sw(1).
  SELECT * INTO CORRESPONDING FIELDS OF TABLE i_result
    FROM mchb AS a JOIN makt AS b ON a~matnr = b~matnr AND
                                     b~spras = sy-langu
**                   JOIN marc AS c ON c~matnr = a~matnr AND
**                                     c~werks = a~werks
                   JOIN mara AS d ON d~matnr = a~matnr
    WHERE werks IN s_werks
      AND a~matnr IN s_matnr
      AND a~charg IN s_charg
      AND a~lvorm  EQ space
      AND mstae EQ space
"      AND lgort NOT IN ( '30U0', '20U0' )
      AND mtart IN ( 'ZPHA', 'ZCGB', 'ZCGN' ).
  CLEAR: lt_result[], lv_sw.
**         clabs       LIKE mchb-clabs,
**         cinsm       LIKE mchb-cinsm,
**         ceinm       like MCHB-CEINM,

  DELETE i_result[] WHERE clabs EQ 0 AND cinsm EQ 0 AND ceinm EQ 0.
  DELETE i_result[] WHERE lgort(3) EQ '30U'.
  DELETE i_result[] WHERE lgort(3) EQ '20U'.
  LOOP AT i_result INTO ls_result.
    CLEAR: ls_result-lgort.
    COLLECT ls_result INTO lt_result.
  ENDLOOP.
  DATA: lv_bldat TYPE sy-datum.
  i_result[] = lt_result[].
  SORT lt_result BY werks matnr charg.
  DELETE ADJACENT DUPLICATES FROM lt_result COMPARING werks matnr charg.
  IF lt_result[] IS NOT INITIAL.
    lv_bldat = sy-datum - 14.
    SELECT * INTO CORRESPONDING FIELDS OF TABLE lt_aufm FROM aufm
      FOR ALL ENTRIES IN lt_result
      WHERE werks = lt_result-werks
        AND matnr = lt_result-matnr
        AND charg = lt_result-charg
        AND bwart = '101'
        AND bldat >= lv_bldat .

    SELECT * INTO TABLE lt_marc FROM marc
      FOR ALL ENTRIES IN lt_result
    WHERE matnr = lt_result-matnr
      AND werks = lt_result-werks.
    SELECT werk matnr charg prueflos pastrterm lmengezub lmenge01 stat35 stat34 budat INTO CORRESPONDING FIELDS OF TABLE lt_qals1
      FROM qals
      FOR ALL ENTRIES IN lt_result
    WHERE matnr = lt_result-matnr
      AND charg = lt_result-charg
      AND werk = lt_result-werks
      AND ( lmenge01 <> 0 OR lmengezub <> 0 )
 "     AND ( stat35 EQ space  OR stat34 EQ 'X' ) " QA   stat34 = 'X' --> Rest  --> ceinm
      AND insmk = 'X'.
* stat34 = ' ' and stat35 = ' ' --> QA  -->  lmengezub
* stat34 = 'X' and stat35 = 'X'          lmenge01
  ENDIF.
  CLEAR: lt_qals[].
  LOOP AT lt_qals1.
    MOVE-CORRESPONDING lt_qals1 TO lt_qals.
    COLLECT lt_qals.
  ENDLOOP.
  DATA: ld_ctr TYPE i.
  DATA: lv_ceinm TYPE mchb-ceinm.
  DATA: lv_ceinm1 TYPE mchb-ceinm.
  DATA: lv_cinsm TYPE mchb-cinsm.
  DATA: lv_cinsm1 TYPE mchb-cinsm.
  DATA: lv_prueflos TYPE qals-prueflos.
* CLABS ---> Unres. use
* CINSM  --> QA
* CEINM --> Rest USe

  "  data: lt_qals_ceinm like TABLE OF lt_qals.
  "  data: lt_qals_cinsm like TABLE OF lt_qals.
  lt_qals_ceinm[] = lt_qals[].
  lt_qals_cinsm[] = lt_qals[].

  DELETE lt_qals_cinsm[] WHERE stat34 EQ 'X' AND stat35 EQ 'X' .
  DELETE lt_qals_ceinm[] WHERE stat34 EQ space AND stat35 EQ space.

  CLEAR lt_result[].
  SORT i_result BY werks matnr charg DESCENDING.
  SORT lt_qals_ceinm BY werk matnr charg pastrterm DESCENDING.
  SORT lt_qals_cinsm BY werk matnr charg pastrterm DESCENDING.
  LOOP AT i_result INTO ls_result1.
    CLEAR: ls_result-qty_prd, ld_ctr, lv_sw.
    MOVE-CORRESPONDING ls_result1 TO ls_result.
    IF ls_result-clabs NE 0.
      CLEAR: ls_result-ceinm, ls_result-cinsm.
      APPEND ls_result TO lt_result.
    ENDIF.
    READ TABLE lt_marc WITH KEY
    werks = ls_result-werks
    matnr = ls_result-matnr
    BINARY SEARCH.

    CLEAR: ld_ctr, lv_prueflos.
    IF ls_result1-ceinm NE 0.
      lv_ceinm = ls_result1-ceinm.
      CLEAR: ld_ctr, lv_prueflos.
      LOOP AT lt_qals_ceinm WHERE werk = ls_result-werks
               AND matnr = ls_result-matnr
               AND charg = ls_result-charg
               AND stat34 = 'X'
               AND stat35 = 'X'
               AND lmenge01 NE 0.
        CLEAR: ls_result-clabs, ls_result-ceinm, ls_result-cinsm.
        IF lt_qals_ceinm-lmenge01 NE 0.
          ADD 1 TO ld_ctr.
          ls_result-ceinm = lt_qals_ceinm-lmenge01.
          ls_result-budat = lt_qals_ceinm-pastrterm.
          lt_marc-webaz = VALUE #( lt_marc[ matnr = ls_result-matnr
                                            werks = ls_result-werks ]-webaz OPTIONAL ).
          ls_result-est_release = ls_result-budat + lt_marc-webaz + 1.
          lv_prueflos = ls_result-prueflos  = lt_qals_ceinm-prueflos.
          lv_ceinm  = lv_ceinm  - ls_result-ceinm.
          IF lv_ceinm LE 0 AND ld_ctr = 1.
            ls_result-ceinm = ls_result1-ceinm.
            APPEND ls_result TO lt_result.
            CLEAR: ls_result-ceinm, ls_result-cinsm, ls_result-gstri, ls_result-est_release, ls_result-prueflos.
            EXIT.
          ENDIF.
          lv_sw = '1'.
          APPEND ls_result TO lt_result.
          CLEAR: ls_result-ceinm, ls_result-cinsm, ls_result-gstri, ls_result-est_release, ls_result-prueflos.
        ENDIF.
      ENDLOOP.
      ls_result-line_ce = ld_ctr.
      IF ld_ctr = 1.
        ls_result-ceinm = ls_result1-ceinm.
      ENDIF.
      IF lv_ceinm NE 0 AND lv_sw = '1'.
        LOOP AT lt_result INTO ls_result WHERE prueflos = lv_prueflos.
          ls_result-ceinm = ls_result-ceinm + lv_ceinm.
          MODIFY lt_result FROM ls_result TRANSPORTING   ceinm.
          EXIT.
        ENDLOOP.
      ENDIF.
    ENDIF.
    MOVE-CORRESPONDING ls_result1 TO ls_result.
    CLEAR: ld_ctr, lv_prueflos, lv_sw.
    IF ls_result1-cinsm NE 0.
      lv_cinsm = ls_result-cinsm.
      CLEAR: ld_ctr, lv_prueflos.
      LOOP AT lt_qals_cinsm WHERE werk = ls_result-werks
               AND matnr = ls_result-matnr
               AND charg = ls_result-charg
               AND stat34 = ' '
               AND stat35 = ' '
               AND lmengezub NE 0.
        CLEAR: ls_result-clabs, ls_result-ceinm, ls_result-cinsm.
        IF lt_qals_cinsm-lmengezub NE 0.
          ADD 1 TO ld_ctr.
          ls_result-cinsm = lt_qals_cinsm-lmengezub.
          ls_result-budat = lt_qals_cinsm-pastrterm.
          lt_marc-webaz = VALUE #( lt_marc[ matnr = ls_result-matnr
                                            werks = ls_result-werks ]-webaz OPTIONAL ).
          ls_result-est_release = ls_result-budat + lt_marc-webaz + 1.
          lv_prueflos = ls_result-prueflos  = lt_qals_cinsm-prueflos.
          lv_cinsm1 = lv_cinsm.
          lv_cinsm = lv_cinsm - ls_result-cinsm.
          IF lv_cinsm LE 0 AND ld_ctr = 1.
            ls_result-cinsm = ls_result1-cinsm.
            APPEND ls_result TO lt_result.
            lv_sw = '1'.
            CLEAR: ls_result-ceinm, ls_result-cinsm, ls_result-gstri, ls_result-est_release, ls_result-prueflos.
            EXIT.
          ENDIF.
          APPEND ls_result TO lt_result.
          lv_sw = '1'.
          CLEAR: ls_result-ceinm, ls_result-cinsm, ls_result-gstri, ls_result-est_release, ls_result-prueflos.
        ENDIF.
      ENDLOOP.
      ls_result-line_ci = ld_ctr.
      IF ld_ctr = 1.
        ls_result-cinsm = ls_result1-cinsm.
      ENDIF.
      IF lv_cinsm NE 0 AND lv_sw = '1'.
        LOOP AT lt_result INTO ls_result WHERE prueflos = lv_prueflos.
          ls_result-cinsm = ls_result-cinsm + lv_cinsm.
          IF ls_result-cinsm LE 0.
            ls_result-cinsm =  0.
          ENDIF.
          MODIFY lt_result FROM ls_result TRANSPORTING cinsm.
          EXIT.
        ENDLOOP.
      ENDIF.
    ENDIF.
    "    MODIFY i_result FROM ls_result TRANSPORTING cinsm line_ci ceinm line_ce.
    CLEAR: ls_result.
  ENDLOOP.
**  LOOP AT i_result INTO ls_result.
**    IF ls_result-line_ci = 1.
**      LOOP AT lt_result INTO ls_result1 WHERE werks = ls_result-werks AND matnr = ls_result-matnr AND charg = ls_result-charg.
**        ls_result1-cinsm = ls_result-cinsm.
**        MODIFY lt_result FROM ls_result1 TRANSPORTING  cinsm.
**      ENDLOOP.
**    ENDIF.
**    IF ls_result-line_ce = 1.
**      LOOP AT lt_result INTO ls_result1 WHERE werks = ls_result-werks AND matnr = ls_result-matnr AND charg = ls_result-charg.
**        ls_result1-ceinm = ls_result-ceinm.
**        MODIFY lt_result FROM ls_result1 TRANSPORTING  ceinm.
**      ENDLOOP.
**    ENDIF.
**  ENDLOOP.
  i_result[] = lt_result[].
  LOOP AT i_result INTO ls_result.
    ls_result-tot_qty  = ls_result-ceinm + ls_result-clabs + ls_result-cinsm.
    CALL FUNCTION 'MD_CONVERT_MATERIAL_UNIT'
      EXPORTING
        i_matnr              = ls_result-matnr
        i_in_me              = ls_result-meins
        i_out_me             = 'KAR'
        i_menge              = ls_result-tot_qty
      IMPORTING
        e_menge              = ls_result-qty_in_kar
      EXCEPTIONS
        error_in_application = 1
        error                = 2
        OTHERS               = 3.

    CALL FUNCTION 'MD_CONVERT_MATERIAL_UNIT'
      EXPORTING
        i_matnr              = ls_result-matnr
        i_in_me              = ls_result-meins
        i_out_me             = 'PAL'
        i_menge              = ls_result-tot_qty
      IMPORTING
        e_menge              = ls_result-qty_in_pal
      EXCEPTIONS
        error_in_application = 1
        error                = 2
        OTHERS               = 3.
**         weight      LIKE mara-gewei,
**         volom       LIKE mara-voleh,
**         tot_weight  LIKE mara-gewei,
**         tot_vol     LIKE mara-voleh,

    ls_result-uom_kar = 'KAR'.
    ls_result-uom_pal = 'PAL'.
    ls_result-weight = ls_result-tot_qty * ls_result-brgew.
    CALL FUNCTION 'UNIT_CONVERSION_SIMPLE'
      EXPORTING
        input                = ls_result-weight
        round_sign           = 'X'
        unit_in              = ls_result-gewei
        unit_out             = 'KG'
      IMPORTING
        output               = ls_result-tot_weight
      EXCEPTIONS
        conversion_not_found = 01
        division_by_zero     = 02
        input_invalid        = 03
        overflow             = 04
        output_invalid       = 05
        units_missing        = 06
        unit_in_not_found    = 07
        unit_out_not_found   = 08.

    ls_result-uom_kg = 'KG'.
    ls_result-uom_m3 = 'M3'.

    ls_result-volom = ls_result-tot_qty * ls_result-volum.

    CALL FUNCTION 'UNIT_CONVERSION_SIMPLE'
      EXPORTING
        input                = ls_result-volom
        round_sign           = 'X'
        unit_in              = ls_result-voleh
        unit_out             = 'M3'
      IMPORTING
        output               = ls_result-tot_vol
      EXCEPTIONS
        conversion_not_found = 01
        division_by_zero     = 02
        input_invalid        = 03
        overflow             = 04
        output_invalid       = 05
        units_missing        = 06
        unit_in_not_found    = 07
        unit_out_not_found   = 08.
    SORT lt_aufm BY werks matnr charg.
    READ TABLE lt_aufm WITH KEY werks = ls_result-werks
                                matnr = ls_result-matnr
                                charg = ls_result-charg.
    IF sy-subrc EQ 0.
      ls_result-aufnr = lt_aufm-aufnr.
    ENDIF.
    ls_result-overdue = sy-datum - ls_result-est_release.

    MODIFY i_result FROM ls_result.
    CLEAR: ls_result.
  ENDLOOP.
  DELETE i_result[] WHERE tot_qty = 0.
  IF p_check = 'X'.
    lt_result[] = i_result[].
    CLEAR: i_result[].
    LOOP AT lt_result INTO ls_result.
      MOVE-CORRESPONDING ls_result TO ls_result1.
      CLEAR: ls_result1-charg, ls_result1-prueflos. "ls_result1-est_release, ls_result1-budat,
      COLLECT ls_result1 INTO i_result.
    ENDLOOP.
  ENDIF.

ENDFORM.                    "f_get_data

*---------------------------------------------------------------------*
*       FORM f_print_data                                             *
*---------------------------------------------------------------------*
*       ........                                                      *
*---------------------------------------------------------------------*
FORM f_print_data.
  PERFORM f_alv TABLES i_result.
ENDFORM.                    "f_print_data

*---------------------------------------------------------------------*
*       FORM f_alv                                                    *
*---------------------------------------------------------------------*
*       ........                                                      *
*---------------------------------------------------------------------*
*  -->  FT_DATA                                                       *
*---------------------------------------------------------------------*
FORM f_alv TABLES ft_report.
  DATA: lv_func(22),
        lv_title    TYPE lvc_title.

  PERFORM f_gui_message USING 'Write Data in Progress ...' ''.
  PERFORM f_clear_alv_data.
  PERFORM f_build_fieldcat    TABLES  ft_report.
  PERFORM f_build_layout      USING   d_layout.
  PERFORM f_build_sortfield   USING   t_alv_isort[].
  PERFORM f_build_event_exit.
  PERFORM f_build_print       USING   d_print.
  PERFORM f_alv_variant_exist USING   pa_vari
                                      d_alv_variant.

**  IF pa_grid IS NOT INITIAL.
  lv_func    = 'REUSE_ALV_GRID_DISPLAY'.
  lv_title   = sy-title.
**  ELSE.
  PERFORM f_build_event       TABLES  t_alv_event[].
**  lv_func    = 'REUSE_ALV_LIST_DISPLAY'.
**  ENDIF.
  PERFORM f_build_event       TABLES  t_alv_event[].

  CALL FUNCTION lv_func
    EXPORTING
      i_callback_program       = d_repid
      i_callback_pf_status_set = 'F_SET_PF_STATUS'
      i_callback_user_command  = 'F_USER_COMMAND'
      i_grid_title             = lv_title
      is_layout                = d_layout
      it_fieldcat              = t_alv_fieldcat[]
      it_sort                  = t_alv_isort[]
      i_default                = 'X'
      i_save                   = 'A'
      is_variant               = d_alv_variant
      it_events                = t_alv_event[]
      it_event_exit            = t_event_exit[]
      is_print                 = d_print
    TABLES
      t_outtab                 = ft_report
    EXCEPTIONS
      program_error            = 1
      OTHERS                   = 2.
ENDFORM.                    "f_alv

*---------------------------------------------------------------------*
*       FORM f_fieldcat                                               *
*---------------------------------------------------------------------*
*       ........                                                      *
*---------------------------------------------------------------------*
FORM f_build_fieldcat TABLES ft_report.
  REFRESH: t_alv_fieldcat.

**         qty_prd     LIKE caufv-gamng,
**         gstri       LIKE caufv-gstri,
**         est_release LIKE sy-datum,
**         tot_qty     LIKE caufv-gamng,
**         qty_in_car  LIKE caufv-gamng,
**         qty_in_pal  LIKE caufv-gamng,
**         tot_weight  LIKE mara-gewei,
**         tot_vol     LIKE mara-voleh,
  "    sort gt_coufv by werks matnr charg.


  PERFORM f_fieldcatg USING ft_report:
    'AUFNR' 'QALS' 'AUFNR' '' '' '' '' '' '' '' '' '' '' '' '',
    'WERKS' 'MCHB' 'WERKS' '' '' '' '' '' '' '' '' '' '' '' '',
"    'LGORT' 'MCHB' 'LGORT' '' '' '' '' '' '' '' '' '' '' '' '',
    'MATNR' 'MCHB' 'MATNR' '' '' '' '' '' '' '' '' '' '' '' ''.
  IF p_check NE 'X'.
    PERFORM f_fieldcatg USING ft_report:
      'CHARG' 'MCHB' 'CHARG' '' '' '' '' '' '' '' '' '' '' '' ''.
  ENDIF.
  PERFORM f_fieldcatg USING ft_report:
    'MAKTX' 'MAKT' 'MAKTX' '' '' '' '' '' '' '' '' '' '' '' '',
 "   ls_result-cinsm = ls_result-cinsm + ls_result-ceinm.

    'PRUEFLOS' 'QALS' 'PRUEFLOS' 'X' '' '' '' '' '' '' '' '' '' '' '',
    'CLABS' 'MCHB' 'CLABS' '' '15' '' '' '' '' '' '' '' 'MEINS' '' '',
    'CEINM' 'MCHB' 'CEINM' '' '15' '' '' '' '' '' '' '' 'MEINS' '' '',
    'CINSM' 'MCHB' 'CINSM' '' '15' '' '' '' '' '' '' '' 'MEINS' '' '',
    'TOT_QTY' '' '' 'X' '15' 'Tot Qty' '' '' '' '' '' '' 'MEINS' '' '',
    'MEINS' 'MARA' 'MEINS' '' '' '' '' '' '' '' '' '' '' '' '',
"    'GSTRI' 'CAUFV' 'GSTRI' '' '' '' '' '' '' '' '' '' '' '' '',
    'BUDAT' 'MKPF' 'BUDAT' '' 'X' 'GR Date' '' '' '' '' '' '' '' '' '',
    'EST_RELEASE' 'CAUFV' 'GSTRI' '' '' 'Est QC Release' '' '' '' '' '' '' '' '' '',
    'OVERDUE' '' '' '' '' 'Over due' '' '' '' '' '' '' '' '' '',
    'QTY_IN_KAR' '' '' 'X' '15' 'Qty Kar' '' '' '' '' '' '' 'UOM_KAR' '' '',
    'UOM_KAR' 'MARA' 'MEINS' 'X' '' '' '' '' '' '' '' '' '' '' '',
    'QTY_IN_PAL' '' '' 'X' '15' 'Qty Pal' '' '' '' '' '' '' 'UOM_PAL' '' '',
    'UOM_PAL' 'MARA' 'MEINS' 'X' '' '' '' '' '' '' '' '' '' '' '',
    'TOT_WEIGHT' '' '' '' '15' 'Total Weight' '' '' '' '' '' '' 'UOM_KG' '' '',
    'UOM_KG' 'MARA' 'GEWEI' '' '' '' '' '' '' '' '' '' '' '' '',
    'TOT_VOL' '' '' '' '15' 'Total Volum' '' '' '' '' '' '' 'UOM_M3' '' '',
    'UOM_M3' 'MARA' 'VOLEH' '' '' '' '' '' '' '' '' '' '' '' ''.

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
FORM f_fieldcatg USING    VALUE(fu_types)
                          VALUE(fu_fname)
                          VALUE(fu_reftb)
                          VALUE(fu_refld)
                          VALUE(fu_noout)
                          VALUE(fu_outln)
                          VALUE(fu_fltxt)
                          VALUE(fu_dosum)
                          VALUE(fu_hotsp)
                          VALUE(fu_dec)
                          VALUE(fu_waers)
                          VALUE(fu_meins)
                          VALUE(fu_waers_f)
                          VALUE(fu_meins_f)
                          VALUE(fu_checkbox)
                          VALUE(fu_input).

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
  ld_fieldcat-input             = fu_input.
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
  fu_layout-zebra              = 'X'.
  fu_layout-colwidth_optimize  = space.
  fu_layout-no_colhead         = space.
  fu_layout-group_change_edit  = 'X'.
  fu_layout-detail_popup       = 'X'.
*  fu_layout-box_fieldname      = 'CHECK'.
ENDFORM.                    "f_build_layout

*---------------------------------------------------------------------*
*       FORM f_build_print                                            *
*---------------------------------------------------------------------*
*       ........                                                      *
*---------------------------------------------------------------------*
*  -->  FU_PRINT                                                      *
*---------------------------------------------------------------------*
FORM f_build_print USING fu_print TYPE slis_print_alv.
  fu_print-no_print_listinfos    = 'X'.
  fu_print-no_print_selinfos     = 'X'.
  fu_print-no_coverpage          = 'X'.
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

  CLEAR ld_sort.
  ld_sort-fieldname = 'WERKS'.
  ld_sort-up        = 'X'.
  APPEND ld_sort TO fu_sort.

  ld_sort-fieldname = 'MATNR'.
  ld_sort-up        = 'X'.
  APPEND ld_sort TO fu_sort.

  ld_sort-fieldname = 'EST_RELEASE'.
  ld_sort-up        = 'X'.
  APPEND ld_sort TO fu_sort.


ENDFORM.                    "f_build_sortfield

*---------------------------------------------------------------------*
*       FORM f_top_of_page                                            *
*---------------------------------------------------------------------*
*       ........                                                      *
*---------------------------------------------------------------------*
FORM f_top_of_page.
  PERFORM f_hdr_uline.
  PERFORM f_hdr_line1 USING sy-title.
  PERFORM f_hdr_line2 USING ''.
  PERFORM f_hdr_line3 USING ''.
  PERFORM f_hdr_uline.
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
*&      Form  f_process_data
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM f_process_data.
ENDFORM.                    " f_process_data

*---------------------------------------------------------------------*
*       FORM f_user_command                                           *
*---------------------------------------------------------------------*
FORM f_user_command USING fu_ucomm LIKE sy-ucomm
                          fu_selfield TYPE slis_selfield.
  DATA: lt_dynpread    LIKE dynpread OCCURS 0 WITH HEADER LINE.

  REFRESH: lt_dynpread.

**  CASE fu_ucomm.
**    WHEN '&POS'.
**      PERFORM f_post_entries.
**  ENDCASE.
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
*&---------------------------------------------------------------------*
*&      Form  F_PRINT_DATA1
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM f_print_data1 .

*  PERFORM f_write_csv_file.
  PERFORM f_write_xls_file.

ENDFORM.


*&---------------------------------------------------------------------*
*&      Form  F_WRITE_CSV_FILE
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*  -->  p1        text
*  <--  p2        text
*----------------------------------------------------------------------*
FORM f_write_csv_file .
  DATA: ls_result LIKE LINE OF i_result.
  DATA: gt_download TYPE truxs_t_text_data,
        lv_path     TYPE char128,
        lv_date(10), lv_time(10),
        gv_filename TYPE char100,
        gv_type(1).
  DATA: BEGIN OF lt_data OCCURS 0,
          aufnr           LIKE aufm-aufnr,
          werks           LIKE mchb-werks,
          lgort           LIKE mchb-lgort,
          mtart(15), "          LIKE mara-mtart,
          matnr           LIKE mara-matnr,
          charg           LIKE mchb-charg,
          maktx           LIKE makt-maktx,
          prueflos(25), "       TYPE qals-prueflos,
          clabs(15), "       LIKE mchb-clabs,
          cinsm(15), "       LIKE mchb-cinsm,
          ceinm(15), "       LIKE mchb-ceinm,
          tot_qty(15), "     LIKE caufv-gamng,
          meins(10), "          LIKE zmdtpico-meins,
          budat           TYPE mkpf-budat,
          est_release(15), "    LIKE sy-datum,
          overdue(10), "        TYPE i,
*          qty_in_kar(15), "  LIKE caufv-gamng,
*          uom_kar(10), "        LIKE mara-meins,
*          qty_in_pal(15), "  LIKE caufv-gamng,
*          uom_pal(10), "        LIKE mara-meins,
*          tot_weight(15), "  TYPE meng15,
*          uom_kg(10), "         LIKE mara-gewei,
*          tot_vol(15), "     TYPE meng15,
*          uom_m3(10), "         LIKE mara-voleh,
        END OF lt_data.


  lt_data-aufnr  = 'Order Number'.
  lt_data-werks  = 'Plant'.
  lt_data-lgort  = 'Sloc'.
  lt_data-mtart  = 'Mat. Type'.
  lt_data-matnr  = 'Material'.
  lt_data-charg  = 'Batch'.
  lt_data-maktx  = 'Material Description'.
  lt_data-prueflos = 'Inspection Lot No.'.
  lt_data-clabs   = 'Unrestricted'.
  lt_data-cinsm   = 'Qual.Insp.'.
  lt_data-ceinm   = 'Restricted-Use'.
  lt_data-tot_qty  = 'Total Qty'.
  lt_data-meins    = 'Uom'.
  lt_data-budat    = 'GR Date'.
  lt_data-est_release = 'Est QC Rel'.
  lt_data-overdue   = 'Overdue'.
*  lt_data-qty_in_kar  = 'Qty in Carton'.
*  lt_data-uom_kar     = 'Uom Car'.
*  lt_data-qty_in_pal  = 'Qty in Pallet'.
*  lt_data-uom_pal    = 'Uom Pallet'.
*  lt_data-tot_weight  = 'Total Weight'.
*  lt_data-uom_kg     = 'Uom Weight'.
*  lt_data-tot_vol    = 'Total Volum'.
*  lt_data-uom_m3     = 'Uom Vol'.
  APPEND lt_data.

  LOOP AT i_result INTO ls_result.
    MOVE-CORRESPONDING ls_result TO lt_data.
    WRITE ls_result-clabs  TO lt_data-clabs NO-GROUPING NO-SIGN DECIMALS 0 NO-GAP.
    WRITE ls_result-cinsm  TO lt_data-cinsm NO-GROUPING NO-SIGN DECIMALS 0 NO-GAP.
    WRITE ls_result-ceinm  TO lt_data-ceinm NO-GROUPING NO-SIGN DECIMALS 0 NO-GAP.
    WRITE ls_result-tot_qty  TO lt_data-tot_qty NO-GROUPING NO-SIGN DECIMALS 0 NO-GAP.
*    WRITE ls_result-qty_in_kar  TO lt_data-qty_in_kar NO-GROUPING NO-SIGN DECIMALS 0 NO-GAP.
*    WRITE ls_result-qty_in_pal  TO lt_data-qty_in_pal NO-GROUPING NO-SIGN DECIMALS 0 NO-GAP.
*    WRITE ls_result-tot_weight  TO lt_data-tot_weight NO-GROUPING NO-SIGN DECIMALS 0 NO-GAP.
*    WRITE ls_result-tot_vol  TO lt_data-tot_vol NO-GROUPING NO-SIGN DECIMALS 0 NO-GAP.

    APPEND lt_data.
  ENDLOOP.


  CALL METHOD zcl_util=>m_concate_text_separator
    EXPORTING
      pti_data      = lt_data[]
      pvi_separator = ';'
    IMPORTING
      pto_data      = gt_download.

  lv_date = sy-datum.
  lv_time = sy-uzeit.
  CONDENSE: lv_date, lv_time.
  CONCATENATE 'Report_' lv_date '_' lv_time '.csv' INTO gv_filename.
  CONDENSE: gv_filename, p_path_s.
  CONCATENATE p_path_s '/' gv_filename INTO lv_path.
  CALL METHOD zcl_util=>m_download_dataset_linefeed
    EXPORTING
      param_name = lv_path
      pti_data   = gt_download[].
  WRITE: /  lv_path.
  IF p_back = 'X'.
    LOOP AT gt_download ASSIGNING FIELD-SYMBOL(<fs>).
      WRITE: / <fs>.
    ENDLOOP.
  ENDIF.
  PERFORM f_send_csv_from_server USING lv_path.


ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  f_send_csv_from_server
*&---------------------------------------------------------------------*
FORM f_send_csv_from_server USING p_path.
  DATA: lv_filepath TYPE string,
        lv_xstring  TYPE xstring.

  " Deklarasi Objek Email CL_BCS
  DATA: lo_send_request TYPE REF TO cl_bcs,
        lo_document     TYPE REF TO cl_document_bcs,
        lo_recipient    TYPE REF TO if_recipient_bcs,
        lo_sender       TYPE REF TO if_sender_bcs,
        lt_message_body TYPE bcsy_text,
        lt_solix        TYPE solix_tab,
        lv_file_size    TYPE so_obj_len,
        lv_sent         TYPE os_boolean,
        lx_bcs          TYPE REF TO cx_bcs.
  DATA: lv_email TYPE adr6-smtp_addr.

  " Tentukan path lokasi file CSV Anda di server AL11
  lv_filepath = p_path. "'/usr/sap/interfaces/Data_Laporan.csv'.


  CLEAR: lv_xstring, lt_message_body[], lt_solix[].

  " ====================================================================
  " 1. BACA FILE CSV DARI SERVER AL11 LANGSUNG KE XSTRING
  " ====================================================================
  OPEN DATASET lv_filepath FOR INPUT IN BINARY MODE.

  IF sy-subrc = 0.
    READ DATASET lv_filepath INTO lv_xstring.
    CLOSE DATASET lv_filepath.
  ELSE.
    MESSAGE 'Gagal membuka file CSV di server AL11. Periksa path atau authorization.' TYPE 'E'.
    EXIT.
  ENDIF.

  IF lv_xstring IS INITIAL.
    MESSAGE 'File CSV di server kosong / tidak mengandung data.' TYPE 'E'.
    EXIT.
  ENDIF.

  " Hitung ukuran byte aktual file CSV untuk mail server
  lv_file_size = xstrlen( lv_xstring ).

  " ====================================================================
  " 2. PROSES PENGIRIMAN EMAIL VIA CL_BCS
  " ====================================================================
  TRY.
      " Inisialisasi Kirim Email
      lo_send_request = cl_bcs=>create_persistent( ).

      " Buat Teks Badan Email
      APPEND 'Halo Team,'                          TO lt_message_body.
      APPEND ' '                                   TO lt_message_body.
      APPEND 'Terlampir file data CSV hasil ekstraksi dari server SAP.' TO lt_message_body.
      APPEND 'Mohon diperiksa kembali.'            TO lt_message_body.

      " Set Subjek dan Dokumen Utama Email
**      lo_document = cl_document_bcs=>create_document(
**                      i_type    = 'RAW'
**                      i_text    = lt_message_body
**                      i_subject = 'Notifikasi Ekstraksi Data CSV Server (Auto-generated)' ).

      lo_document = cl_document_bcs=>create_document(
                      i_type    = 'RAW'
                      i_text    = lt_message_body
                      i_subject = 'Laporan Hasil Report ALV SAP (Auto-generated)' ).


      " KUNCI UTAMA: Potong biner XSTRING murni CSV ke tabel internal SOLIX_TAB
      lt_solix = cl_document_bcs=>xstring_to_solix( ip_xstring = lv_xstring ).

      " Tambahkan Lampiran File CSV
      lo_document->add_attachment(
        i_attachment_type    = 'CSV'             " <-- Format Ekstensi Lampiran
        i_attachment_subject = 'Data_Laporan'     " <-- Nama File Lampiran
        i_attachment_size    = lv_file_size       " <-- Kunci Ukuran File Asli
        i_att_content_hex    = lt_solix[] ).     " <-- Umpan tabel biner murni CSV

      " Hubungkan dokumen ke objek pengiriman
      lo_send_request->set_document( lo_document ).

      " Set Pengirim (Otomatis mengambil User ID SAP aktif)
      lo_sender = cl_sapuser_bcs=>create( sy-uname ).
      lo_send_request->set_sender( lo_sender ).

      " Masukkan Alamat Email Penerima
      lv_email = p_email.
      lo_recipient = cl_cam_address_bcs=>create_internet_address( lv_email ).
      lo_send_request->add_recipient( i_recipient = lo_recipient ).

      " Eksekusi Kirim Email ke Antrean Mail Server (SOST)
      lv_sent = lo_send_request->send( i_with_error_screen = 'X' ).

      IF lv_sent = 'X'.
        COMMIT WORK.
        MESSAGE 'Email CSV sukses masuk antrean! Periksa T-Code: SOST.' TYPE 'S'.
      ELSE.
        ROLLBACK WORK.
        MESSAGE 'Gagal meneruskan email ke antrean sistem.' TYPE 'I'.
      ENDIF.

    CATCH cx_bcs INTO lx_bcs.
      MESSAGE 'Terjadi kesalahan internal pada engine BCS SAP.' TYPE 'E'.
  ENDTRY.

ENDFORM. "f_send_csv_from_server

*&---------------------------------------------------------------------*
*&      Form  F_WRITE_XLS_FILE
*&---------------------------------------------------------------------*
FORM f_write_xls_file .
  IF i_result[] IS INITIAL.
    MESSAGE 'Tidak ada data untuk diunduh ke Excel.' TYPE 'S' DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.

  " Inisialisasi string XML Spreadsheet
  DATA(lv_xml_string) = |<?xml version="1.0" encoding="utf-8"?>\n| &&

                        |<Workbook xmlns="urn:schemas-microsoft-com:office:spreadsheet"\n| &&
                        | xmlns:o="urn:schemas-microsoft-com:office:office"\n| &&
                        | xmlns:x="urn:schemas-microsoft-com:office:excel"\n| &&
                        | xmlns:ss="urn:schemas-microsoft-com:office:spreadsheet">\n| &&
                        |  <Worksheet ss:Name="Stock Report">\n| &&
                        |    <Table>\n|.

  " Set Lebar Kolom Excel
  lv_xml_string = lv_xml_string &&

                  |      <Column ss:Width="100"/>\n| && " Order Number
                  |      <Column ss:Width="50"/>\n|  && " Plant
                  |      <Column ss:Width="50"/>\n|  && " Sloc
                  |      <Column ss:Width="70"/>\n|  && " Mat. Type
                  |      <Column ss:Width="100"/>\n| && " Material
                  |      <Column ss:Width="90"/>\n|  && " Batch
                  |      <Column ss:Width="180"/>\n| && " Description
                  |      <Column ss:Width="110"/>\n| && " Inspection Lot
                  |      <Column ss:Width="80"/>\n|  && " Unrestricted
                  |      <Column ss:Width="80"/>\n|  && " Qual. Insp
                  |      <Column ss:Width="90"/>\n|  && " Restricted
                  |      <Column ss:Width="80"/>\n|  && " Total Qty
                  |      <Column ss:Width="50"/>\n|  && " Uom
                  |      <Column ss:Width="80"/>\n|  && " GR Date
                  |      <Column ss:Width="80"/>\n|  && " Est QC Rel
                  |      <Column ss:Width="60"/>\n|.   " Overdue

  " Buat Judul Kolom
  lv_xml_string = lv_xml_string &&

                  |      <Row>\n| &&
                  |        <Cell><Data ss:Type="String">Order Number</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Plant</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Sloc</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Mat. Type</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Material</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Batch</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Material Description</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Inspection Lot No.</Data></Cell>\n| &&
*                  |        <Cell><Data ss:Type="String">Unrestricted</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Qual.Insp.</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Restricted-Use</Data></Cell>\n| &&
*                  |        <Cell><Data ss:Type="String">Total Qty</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Uom</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">GR Date</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Est QC Rel</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Overdue</Data></Cell>\n| &&
                  |      </Row>\n|.

  LOOP AT i_result ASSIGNING FIELD-SYMBOL(<fs_res>).

    DATA: lv_date_gr  TYPE c LENGTH 10,
          lv_date_rel TYPE c LENGTH 10.

    WRITE <fs_res>-budat TO lv_date_gr.

    IF <fs_res>-est_release IS NOT INITIAL.
      WRITE <fs_res>-est_release TO lv_date_rel.
    ELSE.
      CLEAR lv_date_rel.
    ENDIF.

    lv_xml_string = lv_xml_string &&

                    |      <Row>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_res>-aufnr }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_res>-werks }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_res>-lgort }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_res>-mtart }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_res>-matnr }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_res>-charg }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_res>-maktx }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ |{ <fs_res>-prueflos ALPHA = OUT }| }</Data></Cell>\n| &&
*                    |        <Cell><Data ss:Type="Number">{ <fs_res>-clabs }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="Number">{ <fs_res>-cinsm }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="Number">{ <fs_res>-ceinm }</Data></Cell>\n| &&
*                    |        <Cell><Data ss:Type="Number">{ <fs_res>-tot_qty }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_res>-meins }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ lv_date_gr }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ lv_date_rel }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="Number">{ <fs_res>-overdue }</Data></Cell>\n| &&
                    |      </Row>\n|.
  ENDLOOP.

  " Tutup struktur dokumen tabel XML Excel
  lv_xml_string = lv_xml_string && |    </Table>\n  </Worksheet>\n</Workbook>|.


  " PROSES BINER & KONVERSI DATA (CL_BCS_CONVERT)
  DATA: lt_binary_data TYPE solix_tab,
        lv_length      TYPE i.

  " Ubah string teks XML ke format XSTRING dengan pengodean UTF-8
  DATA(lv_xstring) = cl_abap_codepage=>convert_to( source = lv_xml_string codepage = `UTF-8` ).

  " Dapatkan hitungan byte biner murni secara dinamis untuk dikirim ke fungsi download
  lv_length = xstrlen( lv_xstring ).

  " Panggil metode BCS Konversi dari string biner ke bentuk SOLIX_TAB
  cl_bcs_convert=>xstring_to_solix(
    EXPORTING iv_xstring = lv_xstring
    RECEIVING et_solix   = lt_binary_data ).

* HANDLING DOWNLOAD: BACKGROUND VS FOREGROUND (DIALOG USER)
*  IF sy-batch = 'X'.
  DATA: lv_server_file TYPE string.

  " Nama file
  DATA(lv_file_name) = |QI_Stk_Od_{ sy-datum }_{ sy-uzeit }.xls|.
  lv_server_file     = |{ p_path_s }{ lv_file_name }|.

  " 1. Proses Backup File ke Server (AL11)
  OPEN DATASET lv_server_file FOR OUTPUT IN BINARY MODE.
  IF sy-subrc = 0.
    TRANSFER lv_xstring TO lv_server_file.
    CLOSE DATASET lv_server_file.
  ENDIF.

  " 2. Proses Kirim Email Menggunakan Object BCS (Business Communication Services)
  TRY.
      " Inisialisasi Dokumen Email
      DATA(lo_send_request) = cl_bcs=>create_persistent( ).

      " Buat Badan Email (Body Text)
      DATA: lt_body_text TYPE bcsy_text.
      APPEND 'Dear Team,' TO lt_body_text.
      APPEND '' TO lt_body_text.
      APPEND 'Berikut kami lampirkan dokumen Laporan QI Stok Overdue, mohon diperiksa kembali.' TO lt_body_text.
      APPEND 'File ini dibuat otomatis oleh sistem SAP.' TO lt_body_text.
      APPEND '' TO lt_body_text.
      APPEND 'Salam,' TO lt_body_text.
      APPEND 'SAP Automated System' TO lt_body_text.

      DATA(lo_document) = cl_document_bcs=>create_document(
        i_type    = 'RAW'
        i_text    = lt_body_text
        i_subject = |[AUTOMATED] Laporan QI Stok Overdue - { sy-datum }| ).

      " Pasang File Excel (XSTRING) sebagai Lampiran / Attachment
      lo_document->add_attachment(
        i_attachment_type    = 'xls'
        i_attachment_subject = |QI_Stock_Overdue_{ sy-datum }|
        i_att_content_hex    = lt_binary_data ). " Memakai data solix_tab hasil konversi di atas

      " Set Dokumen ke Pengirim
      lo_send_request->set_document( lo_document ).

      " Set Pengirim (Otomatis mengambil User ID SAP aktif)
      DATA: lo_sender TYPE REF TO if_sender_bcs.
      lo_sender = cl_sapuser_bcs=>create( sy-uname ).
      lo_send_request->set_sender( lo_sender ).

      " Set Penerima Email
      DATA: lv_email TYPE ad_smtpadr.

      IF p_usgrp IS INITIAL.
        lv_email = p_email.
        DATA(lo_recipient) = cl_cam_address_bcs=>create_internet_address( i_address_string = lv_email ).
        lo_send_request->add_recipient( lo_recipient ).

      ELSE.
        SELECT email_to, email_cc
          FROM zpp_dt001
          WHERE werks  IN @s_werks
            AND usrgrp EQ @p_usgrp
          INTO TABLE @DATA(lt_email).

        IF sy-subrc = 0.
          LOOP AT lt_email ASSIGNING FIELD-SYMBOL(<fs_email>).
            IF <fs_email>-email_to IS NOT INITIAL.
              DATA(lo_to_recipient) = cl_cam_address_bcs=>create_internet_address(
                i_address_string = CONV ad_smtpadr( <fs_email>-email_to ) ).

              lo_send_request->add_recipient(
                i_recipient = lo_to_recipient
                i_copy      = abap_false      " abap_false otomatis menjadi 'To'
              ).
            ENDIF.

            IF <fs_email>-email_cc IS NOT INITIAL.
              DATA(lo_cc_recipient) = cl_cam_address_bcs=>create_internet_address(
                i_address_string = CONV ad_smtpadr( <fs_email>-email_cc ) ).

              lo_send_request->add_recipient(
                i_recipient = lo_cc_recipient
                i_copy      = abap_true       " abap_true otomatis menjadi 'Cc'
              ).
            ENDIF.
          ENDLOOP.
        ENDIF.
      ENDIF.

      " Eksekusi Kirim Email
      DATA(lv_sent_to_all) = lo_send_request->send( i_with_error_screen = 'X' ).

      IF lv_sent_to_all = 'X'.
        COMMIT WORK.
        MESSAGE 'Email sukses masuk antrian! Periksa T-Code: SOST.' TYPE 'S'.
      ELSE.
        ROLLBACK WORK.
        MESSAGE 'Gagal meneruskan email ke antrian sistem.' TYPE 'I'.
      ENDIF.

    CATCH cx_send_req_bcs INTO DATA(lx_bcs).
      " Tangani error jika konfigurasi email SAP (SOST/SCOT) bermasalah
      MESSAGE 'Terjadi kesalahan internal pada engine BCS SAP.' TYPE 'E'.
  ENDTRY.

*  ELSE.
*    " ------------------------------------------------------------------
*    " JIKA FOREGROUND: Tampilkan pop-up dialog simpan ke PC lokal user
*    " ------------------------------------------------------------------
*    DATA: lv_filename TYPE string,
*          lv_path     TYPE string,
*          lv_fullpath TYPE string.
*
*    cl_gui_frontend_services=>file_save_dialog(
*      EXPORTING
*        window_title      = 'Simpan Laporan Stok ke Excel'
*        default_extension = 'xls'
*        file_filter       = 'Excel Spreadsheet (*.xls)|*.xls'
*      CHANGING
*        filename          = lv_filename
*        path              = lv_path
*        fullpath          = lv_fullpath
*      EXCEPTIONS
*        OTHERS            = 1 ).
*
*    IF sy-subrc = 0 AND lv_fullpath IS NOT INITIAL.
*      cl_gui_frontend_services=>gui_download(
*        EXPORTING
*          bin_filesize              = lv_length
*          filename                  = lv_fullpath
*          filetype                  = 'BIN'
*        CHANGING
*          data_tab                  = lt_binary_data
*        EXCEPTIONS
*          OTHERS                    = 1 ).
*
*      IF sy-subrc = 0.
*        MESSAGE 'File Excel berhasil diunduh ke komputer Anda!' TYPE 'S'.
*      ENDIF.
*    ENDIF.
*  ENDIF.
ENDFORM.
