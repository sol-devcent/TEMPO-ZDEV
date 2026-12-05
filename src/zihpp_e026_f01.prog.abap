*----------------------------------------------------------------------*
***INCLUDE ZF_POST_TREX_ECOM_F01.
*----------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&      Form  F_INIT_DATA
*&---------------------------------------------------------------------*
FORM f_init_data .

ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  F_GET_DATA
*&---------------------------------------------------------------------*
FORM f_get_data CHANGING fc_has_data TYPE abap_bool.
  DATA: lt_seltabs TYPE cl_shdb_seltab=>tt_named_seltables,           "tt_seltab,
        lv_where   TYPE string.

  lt_seltabs = VALUE #(
    ( name = 'MATNR' dref = REF #( s_matnr[] ) )
    ( name = 'WERKS' dref = REF #( s_werks[] ) )
    ( name = 'STLAN' dref = REF #( s_stlan[] ) )
    ( name = 'STLAL' dref = REF #( s_stlal[] ) )
  ).

  TRY.
      cl_shdb_seltab=>combine_seltabs(
        EXPORTING
          it_named_seltabs = lt_seltabs
        RECEIVING
          rv_where         = lv_where
      ).
    CATCH cx_shdb_exception.
      MESSAGE 'Gagal memproses kriteria pencarian multi-selection.' TYPE 'E'.
  ENDTRY.

  IF lv_where IS INITIAL.
    lv_where = '1 = 1'.
  ENDIF.

  TRY.
      zcl_amdp_bom_explosion=>explode_bom(
        EXPORTING
          iv_where_clause = lv_where
          iv_datuv        = p_datuv
        IMPORTING
          et_headers      = gt_hdr
          et_details      = gt_itm
      ).

      IF gt_hdr[] IS INITIAL.
        fc_has_data = abap_false.
        MESSAGE 'No Data' TYPE 'S' DISPLAY LIKE 'E'.
      ELSE.
        fc_has_data = abap_true.
*        gt_itm = CORRESPONDING #( lt_details ).
*        gt_hdr = CORRESPONDING #( lt_headers ).
      ENDIF.

    CATCH cx_amdp_error INTO DATA(lx_amdp_err).
      MESSAGE lx_amdp_err->get_text( ) TYPE 'E'.
  ENDTRY.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  F_PRINT_DATA
*&---------------------------------------------------------------------*
FORM f_print_data .
  PERFORM f_alv TABLES gt_hdr gt_itm.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  F_FREE_MEMORY
*&---------------------------------------------------------------------*
FORM f_free_memory .
  CLEAR: gt_hdr,gt_itm.
ENDFORM.


*&---------------------------------------------------------------------*
*&      Form  F_ALV
*&---------------------------------------------------------------------*
FORM f_alv  TABLES   ft_report1 ft_report2.
  PERFORM f_clear_alv_data.
  PERFORM f_build_fieldcat_hierarchy      TABLES  ft_report1 ft_report2.
  PERFORM f_build_layout_hierarchy        USING   d_layout.
  PERFORM f_build_keyinfo_hierarchy       USING   d_alv_keyinfo.
  PERFORM f_build_sortfield_hierarchy     USING   t_alv_isort[].
  PERFORM f_build_event                   TABLES  t_alv_event[].
  PERFORM f_build_event_exit.
  PERFORM f_build_print_hierarchy         USING   d_print.

  CALL FUNCTION 'REUSE_ALV_HIERSEQ_LIST_DISPLAY'
    EXPORTING
      i_callback_program       = d_repid
      i_callback_pf_status_set = 'F_SET_PF_STATUS'
      i_callback_user_command  = 'F_USER_COMMAND'
      is_layout                = d_layout
      it_fieldcat              = t_alv_fieldcat[]
      it_sort                  = t_alv_isort[]
      i_default                = 'X'
      i_save                   = 'A'
      is_variant               = d_alv_variant
      it_events                = t_alv_event[]
      it_event_exit            = t_event_exit[]
      i_tabname_header         = 'GT_HDR'
      i_tabname_item           = 'GT_ITM'
      is_keyinfo               = d_alv_keyinfo
      is_print                 = d_print
    TABLES
      t_outtab_header          = ft_report1
      t_outtab_item            = ft_report2
    EXCEPTIONS
      program_error            = 1
      OTHERS                   = 2.
ENDFORM.                    " F_ALV
*---------------------------------------------------------------------*
*       FORM f_build_fieldcat_hierarchy                               *
*---------------------------------------------------------------------*
*       ........                                                      *
*---------------------------------------------------------------------*
FORM f_build_fieldcat_hierarchy  TABLES ft_report1 ft_report2.
  REFRESH: t_alv_fieldcat.

  PERFORM f_fieldcatg USING 'GT_HDR':
    'MATNR' 'MAST' 'MATNR' '' '' '' '' '' '' '' '' '' '' '' '' '',
    'WERKS' 'MAST' 'WERKS' '' '' '' '' '' '' '' '' '' '' '' '' '',
    'STLAN' 'MAST' 'STLAN' '' '' '' '' '' '' '' '' '' '' '' '' '',
    'STLNR' 'MAST' 'STLNR' '' '' '' '' '' '' '' '' '' '' '' '' '',
    'STLAL' 'MAST' 'STLAL' '' '' '' '' '' '' '' '' '' '' '' '' '',
    'DATUV' 'STKO' 'DATUV' '' '' '' '' '' '' '' '' '' '' '' '' '',
    'STLST' 'STKO' 'STLST' '' '' '' '' '' '' '' '' '' '' '' '' '',
    'BMENG' 'STKO' 'BMENG' '' '' '' '' '' '' '' '' '' 'BMEIN' '' '' '',
    'BMEIN' 'STKO' 'BMEIN' '' '' '' '' '' '' '' '' '' '' '' '' '',
    'STKTX' 'STKO' 'STKTX' '' '' '' '' '' '' '' '' '' '' '' '' ''.

  PERFORM f_fieldcatg USING 'GT_ITM':
    'STLKN' 'STPO' 'STLKN' '' '' '' '' '' '' '' '' '' '' '' '' '',
    'POSNR' 'STPO' 'POSNR' '' '' '' '' '' '' '' '' '' '' '' '' '',
    'POSTP' 'STPO' 'POSTP' '' '' '' '' '' '' '' '' '' '' '' '' '',
    'IDNRK' 'STPO' 'IDNRK' '' '' '' '' '' '' '' '' '' '' '' '' '',
    'MENGE' 'STPO' 'MENGE' '' '' '' '' '' '' '' '' '' 'MEINS' '' '' '',
*    'MEINS' 'STPO' 'MEINS' '' '' '' '' '' '' '' '' '' '' '' '' '',
    'ISOCODE' 'T006' 'ISOCODE' '' '' '' '' '' '' '' '' '' '' '' '' '',
    'ALPGR' 'STPO' 'ALPGR' '' '' '' '' '' '' '' '' '' '' '' '' '',
    'ALPRF' 'STPO' 'ALPRF' '' '' '' '' '' '' '' '' '' '' '' '' '',
    'ALPST' 'STPO' 'ALPST' '' '' '' '' '' '' '' '' '' '' '' '' '',
    'EWAHR' 'STPO' 'EWAHR' '' '' '' '' '' '' '' '' '' '' '' '' '',
    'SANKA' 'STPO' 'SANKA' '' '' '' '' '' '' '' '' '' '' '' '' '',
    'LGORT' 'STPO' 'LGORT' '' '' '' '' '' '' '' '' '' '' '' '' '',
    'SORTF' 'STPO' 'SORTF' '' '' '' '' '' '' '' '' '' '' '' '' '',
    'STVKN' 'STPO' 'STVKN' '' '' '' '' '' '' '' '' '' '' '' '' ''.

  CALL FUNCTION 'REUSE_ALV_FIELDCATALOG_MERGE'
    EXPORTING
      i_internal_tabname     = 'GT_HDR'
    CHANGING
      ct_fieldcat            = t_alv_fieldcat[]
    EXCEPTIONS
      inconsistent_interface = 1
      program_error          = 2
      OTHERS                 = 3.

  CALL FUNCTION 'REUSE_ALV_FIELDCATALOG_MERGE'
    EXPORTING
      i_internal_tabname     = 'GT_ITM'
    CHANGING
      ct_fieldcat            = t_alv_fieldcat[]
    EXCEPTIONS
      inconsistent_interface = 1
      program_error          = 2
      OTHERS                 = 3.

ENDFORM.                    " F_build_fieldcat_hierarchy

*---------------------------------------------------------------------*
*       FORM f_build_layout_hierarchy                                 *
*---------------------------------------------------------------------*
*       ........                                                      *
*---------------------------------------------------------------------*
*  -->  FU_LAYOUT                                                     *
*---------------------------------------------------------------------*
FORM f_build_layout_hierarchy  USING fu_layout TYPE slis_layout_alv.
  fu_layout-zebra              = 'X'.
  fu_layout-colwidth_optimize  = ' '.
  fu_layout-no_colhead         = space.
  fu_layout-group_change_edit  = 'X'.
  fu_layout-detail_popup       = 'X'.
*  fu_layout-box_fieldname      = 'CHKBX'.
  fu_layout-expand_fieldname   = 'EXPAND'.
  fu_layout-expand_all         = 'X'.
*  fu_layout-totals_text        = 'Grand Total'.
*  fu_layout-subtotals_text     = 'Subtotal PRCTR'.
ENDFORM.                    "f_build_layout_hierarchy

*---------------------------------------------------------------------*
*       FORM f_build_keyinfo_hierarchy                                *
*---------------------------------------------------------------------*
*       ........                                                      *
*---------------------------------------------------------------------*
*  -->  FU_KEYINFO                                                    *
*---------------------------------------------------------------------*
FORM f_build_keyinfo_hierarchy  USING fu_keyinfo TYPE slis_keyinfo_alv.
  fu_keyinfo-header01 = 'MATNR'.
  fu_keyinfo-item01   = 'MATNR'.

  fu_keyinfo-header01 = 'WERKS'.
  fu_keyinfo-item01   = 'WERKS'.

  fu_keyinfo-header01 = 'STLAN'.
  fu_keyinfo-item01   = 'STLAN'.

  fu_keyinfo-header01 = 'STLNR'.
  fu_keyinfo-item01   = 'STLNR'.

  fu_keyinfo-header01 = 'STLAL'.
  fu_keyinfo-item01   = 'STLAL'.
ENDFORM.                    " f_build_keyinfo_hierarchy

*---------------------------------------------------------------------*
*       FORM f_build_sortfield_hierarchy                              *
*---------------------------------------------------------------------*
FORM f_build_sortfield_hierarchy  USING fu_sort TYPE slis_t_sortinfo_alv.
  DATA: ld_sort TYPE slis_sortinfo_alv.

  CLEAR ld_sort.
  ld_sort-fieldname = 'MATNR'.
  ld_sort-tabname   = 'GT_HDR'.
  ld_sort-up        = 'X'.
  APPEND ld_sort TO fu_sort.

  CLEAR ld_sort.
  ld_sort-fieldname = 'WERKS'.
  ld_sort-tabname   = 'GT_HDR'.
  ld_sort-up        = 'X'.
  APPEND ld_sort TO fu_sort.

  CLEAR ld_sort.
  ld_sort-fieldname = 'STLNR'.
  ld_sort-tabname   = 'GT_HDR'.
  ld_sort-up        = 'X'.
  APPEND ld_sort TO fu_sort.

  CLEAR ld_sort.
  ld_sort-fieldname = 'STLAL'.
  ld_sort-tabname   = 'GT_HDR'.
  ld_sort-up        = 'X'.
  APPEND ld_sort TO fu_sort.

  CLEAR ld_sort.
  ld_sort-fieldname = 'POSNR'.
  ld_sort-tabname   = 'GT_ITM'.
  ld_sort-up        = 'X'.
  APPEND ld_sort TO fu_sort.
ENDFORM.                    "f_build_sortfield_hierarchy

*---------------------------------------------------------------------*
*       FORM f_build_print_hierarchy                                  *
*---------------------------------------------------------------------*
*       ........                                                      *
*---------------------------------------------------------------------*
*  -->  FU_PRINT                                                      *
*---------------------------------------------------------------------*
FORM f_build_print_hierarchy  USING fu_print TYPE slis_print_alv.
  fu_print-no_print_listinfos    = 'X'.
  fu_print-no_print_selinfos     = 'X'.
  fu_print-no_coverpage          = 'X'.
  fu_print-no_print_hierseq_item = 'X'.
ENDFORM.                    "f_build_print_hierarchy

*&---------------------------------------------------------------------*
*&      Form  F_FIELDCATG
*&---------------------------------------------------------------------*
*&  Emphasize
*&  - 1st char = C (color property)
*&  - 2nd char = color code (from 0 to 7)
*&    0 = background color
*&    1 = blue
*&    2 = gray
*&    3 = yellow
*&    4 = blue/gray
*&    5 = green
*&    6 = red
*&    7 = orange
*&  - 3rd char = intensified (0=off, 1=on)
*&  - 4th char = inverse display (0=off, 1=on)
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
                          VALUE(fu_input)
                          VALUE(fu_emphasize).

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
  ld_fieldcat-emphasize         = fu_emphasize.
  APPEND ld_fieldcat TO t_alv_fieldcat.
  CLEAR ld_fieldcat.
ENDFORM.                    " F_FIELDCATG

*---------------------------------------------------------------------*
*       FORM F_BUILD_EVENT
*---------------------------------------------------------------------*
FORM f_build_event TABLES ft_events LIKE t_events.
  REFRESH: ft_events.
  CLEAR ft_events.
  ft_events-name = slis_ev_top_of_page.
  ft_events-form = 'F_TOP_OF_PAGE'.
  APPEND ft_events.
ENDFORM.                    "F_BUILD_EVENT

*---------------------------------------------------------------------*
*       FORM F_BUILD_EVENT_EXIT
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
ENDFORM.                    "F_BUILD_EVENT_EXIT

*---------------------------------------------------------------------*
*       FORM F_TOP_OF_PAGE
*---------------------------------------------------------------------*
FORM f_top_of_page.
  PERFORM f_hdr_uline.
  PERFORM f_hdr_line1 USING sy-title.
  PERFORM f_hdr_line2 USING ''.
  PERFORM f_hdr_line3 USING ''.
  PERFORM f_hdr_uline.
ENDFORM.                    "F_TOP_OF_PAGE

*&---------------------------------------------------------------------*
*&      Form  F_CLEAR_ALV_DATA
*&---------------------------------------------------------------------*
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
ENDFORM.                    " F_CLEAR_ALV_DATA

*---------------------------------------------------------------------*
*       FORM F_SET_PF_STATUS
*---------------------------------------------------------------------*
FORM f_set_pf_status USING rt_extab TYPE slis_t_extab.
  DATA: fcode     TYPE TABLE OF sy-ucomm,
        is_layout TYPE lvc_s_layo.
  DATA: lv_title  TYPE string.

  APPEND '&SIM'  TO fcode.
  APPEND '&CAN'  TO fcode.
  APPEND '&FORM'  TO fcode.

  lv_title = 'Download MD BOM'.
  gv_func_text = |@15@ Download Data|.

  sy-lsind = 0.
  SET PF-STATUS 'STANDARD' EXCLUDING fcode.
  SET TITLEBAR 'TITLE' WITH lv_title.
ENDFORM.                    " F_SET_PF_STATUS

*---------------------------------------------------------------------*
*       FORM f_user_command                                           *
*---------------------------------------------------------------------*
FORM f_user_command USING fu_ucomm LIKE sy-ucomm
                          fu_selfield TYPE slis_selfield.
  DATA: lt_dynpread    LIKE dynpread OCCURS 0 WITH HEADER LINE.

  REFRESH: lt_dynpread.
  CASE fu_ucomm.
    WHEN '&IC1'.
*      CASE fu_selfield-fieldname.
*        WHEN 'BELNR'.
*          READ TABLE gt_hdr ASSIGNING FIELD-SYMBOL(<fs_hdr>) INDEX fu_selfield-tabindex.
*          IF sy-subrc = 0.
*            SET PARAMETER ID 'BLN' FIELD <fs_hdr>-belnr.
*            SET PARAMETER ID 'BUK' FIELD <fs_hdr>-bukrs.
*            SET PARAMETER ID 'GJR' FIELD <fs_hdr>-budat(4).
*            CALL TRANSACTION 'FB03' AND SKIP FIRST SCREEN.
*          ENDIF.
*
*        WHEN OTHERS.
*      ENDCASE.

    WHEN '&POS'.
      PERFORM f_posting.
*      PERFORM f_posting_ole.
      fu_selfield-refresh = 'X'.

    WHEN OTHERS.
  ENDCASE.
ENDFORM.                    "f_user_command

*&---------------------------------------------------------------------*
*&      Form  F_ALV_VARIANT_EXIST
*&---------------------------------------------------------------------*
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
*&      Form  F_POSTING
*&---------------------------------------------------------------------*
FORM f_posting .
  IF gt_hdr IS INITIAL.
    MESSAGE 'Tidak ada data untuk diunduh ke Excel.' TYPE 'S' DISPLAY LIKE 'W'.
    RETURN.
  ENDIF.

  " Inisialisasi awal string XML
  DATA(lv_xml_string) = |<?xml version="1.0" encoding="utf-8"?>\n| &&

                        |<Workbook xmlns="urn:schemas-microsoft-com:office:spreadsheet"\n| &&
                        | xmlns:o="urn:schemas-microsoft-com:office:office"\n| &&
                        | xmlns:x="urn:schemas-microsoft-com:office:excel"\n| &&
                        | xmlns:ss="urn:schemas-microsoft-com:office:spreadsheet">\n|.

  " ------------------------------------------------------------------
  " SHEET 1: BOM Header
  " ------------------------------------------------------------------
  " Gunakan penulisan standar 'lv_xml_string = lv_xml_string && ...' untuk kompatibilitas penuh
  lv_xml_string = lv_xml_string &&

                  |  <Worksheet ss:Name="BOM Header">\n| &&
                  |    <Table>\n| &&
                  |      <Column ss:Width="120"/>\n| &&
                  |      <Column ss:Width="60"/>\n| &&
                  |      <Column ss:Width="80"/>\n| &&
                  |      <Column ss:Width="60"/>\n| &&
                  |      <Column ss:Width="80"/>\n| &&
                  |      <Column ss:Width="60"/>\n| &&
                  |      <Column ss:Width="90"/>\n| &&
                  |      <Column ss:Width="50"/>\n| &&
                  |      <Column ss:Width="150"/>\n| &&
                  |      <Row>\n| &&
                  |        <Cell><Data ss:Type="String">Material Number</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Plant</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">BOM Usage</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Alternative BOM</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Valid From</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">BOM Status</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Base Quantity</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">UoM</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Alternative Text</Data></Cell>\n| &&
                  |      </Row>\n|.

  LOOP AT gt_hdr ASSIGNING FIELD-SYMBOL(<fs_h>).
    lv_xml_string = lv_xml_string &&

                    |      <Row>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_h>-matnr }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_h>-werks }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_h>-stlan }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_h>-stlal }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_h>-datuv }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_h>-stlst }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="Number">{ <fs_h>-bmeng }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_h>-bmein }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_h>-stktx }</Data></Cell>\n| &&
                    |      </Row>\n|.
  ENDLOOP.

  lv_xml_string = lv_xml_string && |    </Table>\n  </Worksheet>\n|.

  " ------------------------------------------------------------------
  " SHEET 2: BOM Item
  " ------------------------------------------------------------------
  lv_xml_string = lv_xml_string &&

                  |  <Worksheet ss:Name="BOM Item">\n| &&
                  |    <Table>\n| &&
                  |      <Column ss:Width="120"/>\n| &&
                  |      <Column ss:Width="60"/>\n| &&
                  |      <Column ss:Width="80"/>\n| &&
                  |      <Column ss:Width="60"/>\n| &&
                  |      <Column ss:Width="80"/>\n| &&
                  |      <Column ss:Width="80"/>\n| &&
                  |      <Column ss:Width="60"/>\n| &&
                  |      <Column ss:Width="90"/>\n| &&
                  |      <Column ss:Width="50"/>\n| &&
                  |      <Column ss:Width="120"/>\n| &&
                  |      <Column ss:Width="70"/>\n| &&
                  |      <Column ss:Width="50"/>\n| &&
                  |      <Column ss:Width="120"/>\n| &&
                  |      <Column ss:Width="90"/>\n| &&
                  |      <Column ss:Width="50"/>\n| &&
                  |      <Column ss:Width="60"/>\n| &&
                  |      <Column ss:Width="60"/>\n| &&
                  |      <Column ss:Width="60"/>\n| &&
                  |      <Column ss:Width="60"/>\n| &&
                  |      <Column ss:Width="60"/>\n| &&
                  |      <Column ss:Width="80"/>\n| &&
                  |      <Column ss:Width="80"/>\n| &&
                  |      <Column ss:Width="80"/>\n| &&
                  |      <Row>\n| &&
                  |        <Cell><Data ss:Type="String">Material Number</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Plant</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">BOM Usage</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Alternative BOM</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Item ID (STLKN)</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Valid From Date</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">BOM Status</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Base Qty</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">UoM</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Alt Text</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">BOM Item Number</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Item Category</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">BOM Component</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Component Qty</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Component UoM</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Alt Group</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Ranking Order</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Strategy</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Usage Prob</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Relevancy to Costing</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Issue Location</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Sort String</Data></Cell>\n| &&
                  |        <Cell><Data ss:Type="String">Item node</Data></Cell>\n| &&
                  |      </Row>\n|.

  LOOP AT gt_itm ASSIGNING FIELD-SYMBOL(<fs_d>).
    lv_xml_string = lv_xml_string &&

                    |      <Row>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_d>-matnr }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_d>-werks }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_d>-stlan }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_d>-stlal }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_d>-stlkn }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_d>-datuv }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_d>-stlst }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="Number">{ <fs_d>-bmeng }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_d>-bmein }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_d>-stktx }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_d>-posnr }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_d>-postp }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_d>-idnrk }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="Number">{ <fs_d>-menge }</Data></Cell>\n| &&
*                    |        <Cell><Data ss:Type="String">{ <fs_d>-meins }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_d>-isocode }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_d>-alpgr }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_d>-alprf }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_d>-alpst }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="Number">{ <fs_d>-ewahr }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_d>-sanka }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_d>-lgort }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_d>-sortf }</Data></Cell>\n| &&
                    |        <Cell><Data ss:Type="String">{ <fs_d>-stvkn }</Data></Cell>\n| &&
                    |      </Row>\n|.
  ENDLOOP.

  lv_xml_string = lv_xml_string && |    </Table>\n  </Worksheet>\n</Workbook>|.

  " ====================================================================
  " 5. KONVERSI BINER & DOWNLOAD FILE KE PC LOKAL (KOREKSI MODERN)
  " ====================================================================
  DATA: lt_binary_data TYPE solix_tab,
        lv_length      TYPE i.

  " Cukup panggil fungsi statis cl_abap_codepage secara langsung (Aman & Kompatibel)
  DATA(lv_xstring) = cl_abap_codepage=>convert_to( source = lv_xml_string codepage = `UTF-8` ).

  " Konversi data xstring ke bentuk solix_tab untuk GUI Download
  cl_bcs_convert=>xstring_to_solix(
    EXPORTING iv_xstring = lv_xstring
    RECEIVING et_solix   = lt_binary_data ).
*              ev_size    = lv_length ).

  IF sy-batch = 'X'.
    " ------------------------------------------------------------------
    " JIKA BACKGROUND: Simpan ke Application Server
    " ------------------------------------------------------------------
    DATA: lv_server_path TYPE string.

    " Tentukan path folder server Anda di sini
    lv_server_path = '/inbound/test/BOM_' && sy-datum && '_' && sy-uzeit && '.xls'.

    OPEN DATASET lv_server_path FOR OUTPUT IN BINARY MODE.
    IF sy-subrc = 0.
      TRANSFER lv_xstring TO lv_server_path.
      CLOSE DATASET lv_server_path.
      MESSAGE |File berhasil disimpan di server: { lv_server_path }| TYPE 'S'.
    ELSE.
      MESSAGE 'Gagal membuka file di server.' TYPE 'E'.
    ENDIF.

  ELSE.
    " ------------------------------------------------------------------
    " JIKA FOREGROUND: Jalankan kode dialog & GUI Download
    " ------------------------------------------------------------------

    " --- Sisa baris kode di bawahnya (file_save_dialog & gui_download) tetap sama ---
    DATA: lv_filename TYPE string,
          lv_path     TYPE string,
          lv_fullpath TYPE string.

    cl_gui_frontend_services=>file_save_dialog(
      EXPORTING
        window_title      = 'Simpan Data BOM ke Excel'
        default_extension = 'xls'
        file_filter       = 'Excel Worksheet (*.xls)|*.xls'
      CHANGING
        filename          = lv_filename
        path              = lv_path
        fullpath          = lv_fullpath
      EXCEPTIONS
        OTHERS            = 1 ).

    IF sy-subrc = 0 AND lv_fullpath IS NOT INITIAL.
      cl_gui_frontend_services=>gui_download(
        EXPORTING
          bin_filesize              = lv_length
          filename                  = lv_fullpath
          filetype                  = 'BIN'
        CHANGING
          data_tab                  = lt_binary_data
        EXCEPTIONS
          OTHERS                    = 1 ).

      IF sy-subrc = 0.
        MESSAGE 'Data BOM Berhasil diunduh!' TYPE 'S'.
      ENDIF.
    ENDIF.
  ENDIF.
ENDFORM.

*&---------------------------------------------------------------------*
*&      Form  F_GET_DATA_WITH_FM
*&---------------------------------------------------------------------*
FORM f_get_data_with_fm  CHANGING fc_has_data.
  DATA: lt_stb    TYPE STANDARD TABLE OF stpox,
        lt_matcat TYPE STANDARD TABLE OF cscmat,
        ls_topmat TYPE cstmat,
        lv_capid  TYPE capid. "VALUE 'BEST'.

  SELECT *
    FROM mast
    INTO TABLE @DATA(lt_mast)
    WHERE matnr IN @s_matnr
      AND werks IN @s_werks
      AND stlan IN @s_stlan
      AND stlal IN @s_stlal
    ORDER BY PRIMARY KEY.

  IF sy-subrc = 0.
    LOOP AT lt_mast INTO DATA(ls_mast).
      CALL FUNCTION 'CS_BOM_EXPL_MAT_V2'
        EXPORTING
          capid                 = lv_capid
          datuv                 = p_datuv
          mehrs                 = 'X'
          mtnrv                 = ls_mast-matnr
          stlal                 = ls_mast-stlal
          stlan                 = ls_mast-stlan
          werks                 = ls_mast-werks
        IMPORTING
          topmat                = ls_topmat
        TABLES
          stb                   = lt_stb
          matcat                = lt_matcat
        EXCEPTIONS
          alt_not_found         = 1
          call_invalid          = 2
          material_not_found    = 3
          missing_authorization = 4
          no_bom_found          = 5
          no_plant_data         = 6
          no_suitable_bom_found = 7
          conversion_error      = 8
          OTHERS                = 9.

      IF sy-subrc = 0.
        DATA(lt_stb_temp) = lt_stb[].
        SORT lt_stb_temp BY meins.
        DELETE ADJACENT DUPLICATES FROM lt_stb_temp COMPARING meins.
        SELECT msehi, isocode INTO TABLE @DATA(lt_t006)
          FROM t006 FOR ALL ENTRIES IN @lt_stb_temp
          WHERE msehi = @lt_stb_temp-meins.

        APPEND INITIAL LINE TO gt_hdr ASSIGNING FIELD-SYMBOL(<fs_hdr>).
        <fs_hdr>-matnr  = ls_mast-matnr.
        <fs_hdr>-werks  = ls_mast-werks.
        <fs_hdr>-stlan  = ls_mast-stlan.
        <fs_hdr>-stlnr  = ls_mast-stlnr.
        <fs_hdr>-stlal  = ls_mast-stlal.
        <fs_hdr>-datuv  = ls_topmat-datuv.
        <fs_hdr>-stlst  = ls_topmat-stlst.
        <fs_hdr>-bmeng  = ls_topmat-bmeng.
        <fs_hdr>-bmein  = ls_topmat-bmein.
        <fs_hdr>-stktx  = ls_topmat-stktx.
        <fs_hdr>-expand = 'X'.

        LOOP AT lt_stb INTO DATA(ls_stb) WHERE ttidx = 1.
          APPEND INITIAL LINE TO gt_itm ASSIGNING FIELD-SYMBOL(<fs_itm>).
          <fs_itm>-matnr   = ls_mast-matnr.
          <fs_itm>-werks   = ls_mast-werks.
          <fs_itm>-stlan   = ls_stb-stlan. "ls_mast-stlan.
          <fs_itm>-stlnr   = ls_stb-stlnr. "ls_mast-stlnr.
          <fs_itm>-stlal   = ls_stb-stlal. "ls_mast-stlal.
          <fs_itm>-datuv   = ls_stb-datuv. "ls_topmat-datuv.
          <fs_itm>-stlst   = ls_topmat-stlst.
          <fs_itm>-bmeng   = ls_topmat-bmeng.
          <fs_itm>-bmein   = ls_topmat-bmein.
          <fs_itm>-stktx   = ls_topmat-stktx.
          <fs_itm>-stlkn   = ls_stb-stlkn.
          <fs_itm>-posnr   = ls_stb-posnr.
          <fs_itm>-postp   = ls_stb-postp.
          <fs_itm>-idnrk   = ls_stb-idnrk.
          <fs_itm>-menge   = ls_stb-menge.
          <fs_itm>-meins   = ls_stb-meins.
          <fs_itm>-alpgr   = ls_stb-alpgr.
          <fs_itm>-alprf   = ls_stb-alprf.
          <fs_itm>-alpst   = ls_stb-alpst.
          <fs_itm>-ewahr   = ls_stb-ewahr.
          <fs_itm>-sanka   = ls_stb-sanka.
          <fs_itm>-lgort   = ls_stb-lgort.
          <fs_itm>-sortf   = ls_stb-sortf.
          <fs_itm>-stvkn   = ls_stb-stvkn.
          <fs_itm>-isocode = VALUE #( lt_t006[ msehi = ls_stb-meins ]-isocode ).
        ENDLOOP.
      ENDIF.
      CLEAR: lt_stb,ls_stb,ls_topmat,lt_matcat.
    ENDLOOP.

    IF gt_hdr[] IS INITIAL .
      fc_has_data = abap_false.
      MESSAGE 'No Data' TYPE 'S' DISPLAY LIKE 'E'.
    ELSE.
      fc_has_data = abap_true.
    ENDIF.

  ELSE.
    fc_has_data = abap_false.
    MESSAGE 'No Data' TYPE 'S' DISPLAY LIKE 'E'.
  ENDIF.
ENDFORM.
