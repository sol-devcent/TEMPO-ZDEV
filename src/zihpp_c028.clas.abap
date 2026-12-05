CLASS zihpp_c028 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_s_selection,
             werks  TYPE mapl-werks,
             plnty  TYPE mapl-plnty,
             datuv  TYPE mapl-datuv,
             r_disp TYPE xfeld,
             r_down TYPE xfeld,
           END OF ty_s_selection.

    TYPES: rt_matnr TYPE RANGE OF mapl-matnr,
           rt_plnnr TYPE RANGE OF mapl-plnnr,
           rt_plnal TYPE RANGE OF mapl-plnal.

    CLASS-METHODS run
      IMPORTING
        is_sel     TYPE ty_s_selection
        it_s_matnr TYPE rt_matnr
        it_s_plnnr TYPE rt_plnnr
        it_s_plnal TYPE rt_plnal.

  PROTECTED SECTION.

  PRIVATE SECTION.
    CLASS-METHODS build_where_clause
      IMPORTING
        is_sel          TYPE ty_s_selection
        it_s_matnr      TYPE rt_matnr
        it_s_plnnr      TYPE rt_plnnr
        it_s_plnal      TYPE rt_plnal
      RETURNING
        VALUE(rv_where) TYPE string.

    CLASS-METHODS finalize_sheet6
      IMPORTING
        it_sheet6        TYPE zcl_amdp_master_recipe=>tt_sheet6
      RETURNING
        VALUE(rt_sheet6) TYPE zcl_amdp_master_recipe=>tt_sheet6.

    CLASS-METHODS finalize_sheet8
      IMPORTING
        it_sheet8              TYPE zcl_amdp_master_recipe=>tt_sheet8
      RETURNING
        VALUE(rt_sheet8_final) TYPE zcl_amdp_master_recipe=>tt_sheet8.

    CLASS-METHODS execute_download
      IMPORTING
        iv_format TYPE string
        it_sheet1 TYPE zcl_amdp_master_recipe=>tt_sheet1
        it_sheet2 TYPE zcl_amdp_master_recipe=>tt_sheet2
        it_sheet3 TYPE zcl_amdp_master_recipe=>tt_sheet3
        it_sheet4 TYPE zcl_amdp_master_recipe=>tt_sheet4
        it_sheet5 TYPE zcl_amdp_master_recipe=>tt_sheet5
        it_sheet6 TYPE zcl_amdp_master_recipe=>tt_sheet6
        it_sheet7 TYPE zcl_amdp_master_recipe=>tt_sheet7
        it_sheet8 TYPE zcl_amdp_master_recipe=>tt_sheet8.

    CLASS-METHODS conv_aobar
      IMPORTING
        iv_aobar            TYPE aobar
      RETURNING
        VALUE(rv_aobar_out) TYPE string.
ENDCLASS.


CLASS zihpp_c028 IMPLEMENTATION.

  METHOD run.
    DATA: lt_sheet1       TYPE zcl_amdp_master_recipe=>tt_sheet1,
          lt_sheet2       TYPE zcl_amdp_master_recipe=>tt_sheet2,
          lt_sheet3       TYPE zcl_amdp_master_recipe=>tt_sheet3,
          lt_sheet4       TYPE zcl_amdp_master_recipe=>tt_sheet4,
          lt_sheet5       TYPE zcl_amdp_master_recipe=>tt_sheet5,
          lt_sheet6       TYPE zcl_amdp_master_recipe=>tt_sheet6,
          lt_sheet7       TYPE zcl_amdp_master_recipe=>tt_sheet7,
          lt_sheet8       TYPE zcl_amdp_master_recipe=>tt_sheet8,
          lt_sheet8_final TYPE zcl_amdp_master_recipe=>tt_sheet8.

    " 1. WHERE clause
    DATA(lv_where_clause) = build_where_clause(
        is_sel     = is_sel
        it_s_matnr = it_s_matnr
        it_s_plnnr = it_s_plnnr
        it_s_plnal = it_s_plnal  ).

    " 2. Panggil AMDP Class
    TRY.
        zcl_amdp_master_recipe=>get_data(
          EXPORTING
            iv_where_clause = lv_where_clause
            iv_datuv        = is_sel-datuv
          IMPORTING
            et_sheet1       = lt_sheet1
            et_sheet2       = lt_sheet2
            et_sheet3       = lt_sheet3
            et_sheet4       = lt_sheet4
            et_sheet5       = lt_sheet5
            et_sheet6       = lt_sheet6
            et_sheet7       = lt_sheet7
            et_sheet8       = lt_sheet8
        ).
      CATCH cx_amdp_error INTO DATA(lx_amdp_err).
        MESSAGE lx_amdp_err->get_text( ) TYPE 'E'.
        RETURN.
    ENDTRY.

    IF lt_sheet1 IS INITIAL AND lt_sheet2 IS INITIAL AND lt_sheet3 IS INITIAL.
      MESSAGE 'No data found' TYPE 'S' DISPLAY LIKE 'W'.
      RETURN.
    ENDIF.

    lt_sheet6 = finalize_sheet6( it_sheet6 = lt_sheet6 ).
    lt_sheet8_final = finalize_sheet8( it_sheet8 = lt_sheet8 ).

    " 3. Proses berdasarkan Radio Button
    CASE 'X'.
      WHEN is_sel-r_disp.
        " --- OPSI 1: DISPLAY DATA ---
        cl_demo_output=>begin_section( 'Sheet 1: Detail sheet Recipe Group' ).
        cl_demo_output=>write( lt_sheet1 ).
        cl_demo_output=>end_section( ).

        cl_demo_output=>begin_section( 'Sheet 2: Detail sheet Recipe Header' ).
        cl_demo_output=>write( lt_sheet2 ).
        cl_demo_output=>end_section( ).

        cl_demo_output=>begin_section( 'Sheet 3: Detail sheet Material Assignment' ).
        cl_demo_output=>write( lt_sheet3 ).
        cl_demo_output=>end_section( ).

        cl_demo_output=>begin_section( 'Sheet 4: Detail sheet Operation' ).
        cl_demo_output=>write( lt_sheet4 ).
        cl_demo_output=>end_section( ).

        cl_demo_output=>begin_section( 'Sheet 5: Detail sheet Phase' ).
        cl_demo_output=>write( lt_sheet5 ).
        cl_demo_output=>end_section( ).

        cl_demo_output=>begin_section( 'Sheet 6: Detail sheet Relationship' ).
        cl_demo_output=>write( lt_sheet6 ).
        cl_demo_output=>end_section( ).

        cl_demo_output=>begin_section( 'Sheet 7: Detail sheet Component Allocation' ).
        cl_demo_output=>write( lt_sheet7 ).
        cl_demo_output=>end_section( ).

        cl_demo_output=>begin_section( 'Sheet 8: Detail sheet Phase Long Text' ).
        cl_demo_output=>write( lt_sheet8_final ).
        cl_demo_output=>end_section( ).

        cl_demo_output=>display( ).

      WHEN is_sel-r_down.
        " --- OPSI 2: DOWNLOAD DATA ---
        execute_download(
          iv_format = 'XLS'
          it_sheet1 = lt_sheet1
          it_sheet2 = lt_sheet2
          it_sheet3 = lt_sheet3
          it_sheet4 = lt_sheet4
          it_sheet5 = lt_sheet5
          it_sheet6 = lt_sheet6
          it_sheet7 = lt_sheet7
          it_sheet8 = lt_sheet8_final
        ).

*      WHEN r_xlsx.
*        execute_download(
*          iv_format = 'XLSX'
*          it_sheet1 = lt_sheet1
*          it_sheet2 = lt_sheet2
*          it_sheet3 = lt_sheet3
*          it_sheet4 = lt_sheet4
*          it_sheet5 = lt_sheet5
*          it_sheet6 = lt_sheet6
*          it_sheet7 = lt_sheet7
*          it_sheet8 = lt_sheet8_final
*        ).
    ENDCASE.
  ENDMETHOD.

  METHOD build_where_clause.
    TRY.
        rv_where = cl_shdb_seltab=>combine_seltabs(
          it_named_seltabs = VALUE #(
            ( name = 'MATNR' dref = REF #( it_s_matnr[] ) )
            ( name = 'PLNNR' dref = REF #( it_s_plnnr[] ) )
            ( name = 'PLNAL' dref = REF #( it_s_plnal[] ) )
          )
          iv_client_field  = ''
        ).
      CATCH cx_shdb_exception.
        CLEAR rv_where.
    ENDTRY.

    DATA(lv_fixed_where) = |WERKS = '{ cl_abap_dyn_prg=>escape_quotes( is_sel-werks ) }'| &&
                           | AND PLNTY = '{ cl_abap_dyn_prg=>escape_quotes( is_sel-plnty ) }'|.

    " Gabungkan parameter dan SELECT-OPTIONS
    rv_where = COND string( WHEN rv_where IS NOT INITIAL
                            THEN |{ lv_fixed_where } AND ( { rv_where } )|
                            ELSE lv_fixed_where ).
  ENDMETHOD.

  METHOD conv_aobar.
    IF iv_aobar IS NOT INITIAL.
      CALL FUNCTION 'CONVERSION_EXIT_AOBAR_OUTPUT'
        EXPORTING
          input  = iv_aobar
        IMPORTING
          output = rv_aobar_out.
    ELSE.
      rv_aobar_out = iv_aobar.
    ENDIF.
  ENDMETHOD.

  METHOD finalize_sheet6.
    rt_sheet6 = VALUE #( FOR wa IN it_sheet6 (
      plnty     = wa-plnty
      plnnr     = wa-plnnr
      plnal     = wa-plnal
      plnkn_up  = wa-plnkn_up
      vornr_up  = wa-vornr_up
      plnkn     = wa-plnkn
      vornr     = wa-vornr
      knnrn     = wa-knnrn
      successor = wa-successor
      aobar     = conv_aobar( wa-aobar )
    ) ).
  ENDMETHOD.

  METHOD finalize_sheet8.
    DATA: lt_lines      TYPE TABLE OF tline,
          ls_sheet8_out LIKE LINE OF rt_sheet8_final,
          lv_counter    TYPE i.

    LOOP AT it_sheet8 ASSIGNING FIELD-SYMBOL(<fs_sheet8>).
      CLEAR: lt_lines, lv_counter.

      CALL FUNCTION 'READ_TEXT'
        EXPORTING
          client                  = sy-mandt
          id                      = 'PLPO'
          language                = 'E'
          name                    = <fs_sheet8>-tdname
          object                  = 'ROUTING'
        TABLES
          lines                   = lt_lines
        EXCEPTIONS
          id                      = 1
          language                = 2
          name                    = 3
          not_found               = 4
          object                  = 5
          reference               = 6
          wrong_access_to_archive = 7
          OTHERS                  = 8.

      IF sy-subrc = 0.
        LOOP AT lt_lines ASSIGNING FIELD-SYMBOL(<fs_line>).
          lv_counter = lv_counter + 1.
          ls_sheet8_out = <fs_sheet8>.
          ls_sheet8_out-zline    = lv_counter.
          ls_sheet8_out-tdformat = <fs_line>-tdformat.
          ls_sheet8_out-tdline   = <fs_line>-tdline.
          APPEND ls_sheet8_out TO rt_sheet8_final.
          CLEAR ls_sheet8_out.
        ENDLOOP.

      ELSE.
        ls_sheet8_out = <fs_sheet8>.
        APPEND ls_sheet8_out TO rt_sheet8_final.
        CLEAR ls_sheet8_out.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD execute_download.
    DATA: lv_filename    TYPE string,
          lv_path        TYPE string,
          lv_fullpath    TYPE string,
          lv_xstring     TYPE xstring,
          lv_length      TYPE i,
          lt_binary_data TYPE solix_tab.


    IF iv_format = 'XLSX'.
      cl_gui_frontend_services=>file_save_dialog(
        EXPORTING
          window_title      = 'Simpan Data Master Recipe ke XLSX'
          default_extension = 'xlsx'
          file_filter       = 'Excel Office Open XML (*.xlsx)|*.xlsx'
        CHANGING
          filename          = lv_filename
          path              = lv_path
          fullpath          = lv_fullpath
        EXCEPTIONS
          OTHERS            = 1 ).
    ELSE.
      cl_gui_frontend_services=>file_save_dialog(
        EXPORTING
          window_title      = 'Simpan Data Master Recipe ke XLS'
          default_extension = 'xls'
          file_filter       = 'Excel Worksheet (*.xls)|*.xls'
        CHANGING
          filename          = lv_filename
          path              = lv_path
          fullpath          = lv_fullpath
        EXCEPTIONS
          OTHERS            = 1 ).
    ENDIF.

    IF sy-subrc <> 0 OR lv_fullpath IS INITIAL.
      MESSAGE 'Proses download dibatalkan' TYPE 'S'.
      RETURN.
    ENDIF.

    DATA(lv_xml) = |<?xml version="1.0"?>\n| &&

                   |<?mso-application progid="Excel.Sheet"?>\n| &&
                   |<Workbook xmlns="urn:schemas-microsoft-com:office:spreadsheet"\n| &&
                   |xmlns:o="urn:schemas-microsoft-com:office:office"\n| &&
                   |xmlns:x="urn:schemas-microsoft-com:office:excel"\n| &&
                   |xmlns:ss="urn:schemas-microsoft-com:office:spreadsheet"\n| &&
                   |xmlns:html="http://w3.org">\n| &&
                   |<Styles>\n| &&
                   |  <Style ss:ID="Header"><Font ss:Bold="1"/><Interior ss:Color="#D3D3D3" ss:Pattern="Solid"/></Style>\n| &&
                   |</Styles>\n|.

    " SHEET 1: Recipe Group
    lv_xml = lv_xml && |<Worksheet ss:Name="Recipe Group"><Table>\n| &&
                       |<Row ss:StyleID="Header"><Cell><Data ss:Type="String">Recipe Group</Data></Cell></Row>\n|.

    lv_xml = lv_xml && REDUCE string( INIT s = ``
                                      FOR wa1 IN it_sheet1
                                      NEXT s = s && |<Row><Cell><Data ss:Type="String">{ wa1-plnnr }</Data></Cell></Row>\n| ) &&
                       |</Table></Worksheet>\n|.

    " SHEET 2: Recipe Header
    lv_xml = lv_xml && |<Worksheet ss:Name="Recipe Header"><Table>\n| &&
                       |<Row ss:StyleID="Header">\n| &&
                       |<Cell><Data ss:Type="String">Recipe Group</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Recipe Counter</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Recipe Description</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Plant</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Status</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Usage</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Profile</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Charge Quantity To</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Task List Unit (ISO Code)</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Key Date</Data></Cell>\n| &&
                       |</Row>\n|.

    lv_xml = lv_xml && REDUCE string( INIT s = `` FOR wa2 IN it_sheet2 NEXT s = s &&
                       |<Row>\n| &&
                       |<Cell><Data ss:Type="String">{ wa2-plnnr }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa2-plnal }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa2-ktext }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa2-werks }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa2-statu }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa2-verwe }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa2-profidnetz }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="Number">{ wa2-losbs }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa2-isocode }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa2-datuv }</Data></Cell>\n| &&
                       |</Row>\n| ) && |</Table></Worksheet>\n|.

    " SHEET 3: Material Assignment
    lv_xml = lv_xml && |<Worksheet ss:Name="Material Assignment"><Table>\n| &&
                       |<Row ss:StyleID="Header">\n| &&
                       |<Cell><Data ss:Type="String">Recipe Group</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Recipe Counter</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Material</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Plant</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Production Version</Data></Cell>\n| &&
                       |</Row>\n|.

    lv_xml = lv_xml && REDUCE string( INIT s = `` FOR wa3 IN it_sheet3 NEXT s = s &&
                       |<Row>\n| &&
                       |<Cell><Data ss:Type="String">{ wa3-plnnr }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa3-plnal }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa3-matnr }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa3-werks }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa3-verid }</Data></Cell>\n| &&
                       |</Row>\n| ) && |</Table></Worksheet>\n|.

    " SHEET 4: Operation
    lv_xml = lv_xml && |<Worksheet ss:Name="Operation"><Table>\n| &&
                       |<Row ss:StyleID="Header">\n| &&
                       |<Cell><Data ss:Type="String">Recipe Group</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Recipe Counter</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Operation Number</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Short Text</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Control Key</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Base Quantity</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">UoM (ISO Code)</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Charge Quantity</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Operation Quantity</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Resource</Data></Cell>\n| &&
                       |</Row>\n|.

    lv_xml = lv_xml && REDUCE string( INIT s = `` FOR wa4 IN it_sheet4 NEXT s = s &&
                       |<Row>\n| &&
                       |<Cell><Data ss:Type="String">{ wa4-plnnr }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa4-plnal }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa4-vornr }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa4-ltxa1 }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa4-steus }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="Number">{ wa4-bmsch }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa4-isocode }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="Number">{ wa4-umrez }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="Number">{ wa4-umren }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa4-arbpl }</Data></Cell>\n| &&
                       |</Row>\n| ) && |</Table></Worksheet>\n|.

    " SHEET 5: Phase
    lv_xml = lv_xml && |<Worksheet ss:Name="Phase"><Table>\n| &&
                       |<Row ss:StyleID="Header">\n| &&
                       |<Cell><Data ss:Type="String">Recipe Group</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Recipe Counter</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Operation Number</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Phase Number</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Short Text</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Control Key</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Control Recipe Destination</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Base Quantity</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">UoM (ISO Code)</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Charge Quantity</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Operation Quantity</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Standard Value 1</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">UoM 1</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Activity Type 1</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Standard Value 2</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">UoM 2</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Activity Type 2</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Standard Value 3</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">UoM 3</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Activity Type 3</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Standard Value 4</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">UoM 4</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Activity Type 4</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Field Key</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Text 1</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Text 2</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Text 3</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Text 4</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Staging Time</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Unit</Data></Cell>\n| &&
                       |</Row>\n|.

    lv_xml = lv_xml && REDUCE string( INIT s = `` FOR wa5 IN it_sheet5 NEXT s = s &&
                       |<Row>\n| &&
                       |<Cell><Data ss:Type="String">{ wa5-plnnr }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa5-plnal }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa5-vornr_up }</Data></Cell>\n| && " Operation Number dari vornr_up
                       |<Cell><Data ss:Type="String">{ wa5-vornr }</Data></Cell>\n| &&    " Phase Number
                       |<Cell><Data ss:Type="String">{ wa5-ltxa1 }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa5-steus }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa5-phseq }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="Number">{ wa5-bmsch }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa5-meinh_iso }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="Number">{ wa5-umrez }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="Number">{ wa5-umren }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="Number">{ wa5-vgw01 }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa5-vge01_iso }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa5-lar01 }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="Number">{ wa5-vgw02 }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa5-vge02_iso }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa5-lar02 }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="Number">{ wa5-vgw03 }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa5-vge03_iso }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa5-lar03 }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="Number">{ wa5-vgw04 }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa5-vge04_iso }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa5-lar04 }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa5-slwid }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa5-usr00 }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa5-usr01 }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa5-usr02 }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa5-usr03 }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="Number">{ wa5-usr04 }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa5-use04 }</Data></Cell>\n| &&
                       |</Row>\n| ) && |</Table></Worksheet>\n|.

    " SHEET 6: Phase Relationship
    lv_xml = lv_xml && |<Worksheet ss:Name="Phase Relationship"><Table>\n| &&
                       |<Row ss:StyleID="Header">\n| &&
                       |<Cell><Data ss:Type="String">Recipe Group</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Recipe Counter</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Operation Number</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Phase Number</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Successor Phase Number</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Type of Relationship</Data></Cell>\n| &&
                       |</Row>\n|.

    lv_xml = lv_xml && REDUCE string( INIT s = `` FOR wa6 IN it_sheet6 NEXT s = s &&
                       |<Row>\n| &&
                       |<Cell><Data ss:Type="String">{ wa6-plnnr }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa6-plnal }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa6-vornr_up }</Data></Cell>\n| && " Operation Number dari vornr_up
                       |<Cell><Data ss:Type="String">{ wa6-vornr }</Data></Cell>\n| &&    " Phase Number
                       |<Cell><Data ss:Type="String">{ wa6-successor }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa6-aobar }</Data></Cell>\n| &&
                       |</Row>\n| ) && |</Table></Worksheet>\n|.

    " SHEET 7: Phase Component Allocation
    lv_xml = lv_xml && |<Worksheet ss:Name="Component Allocation"><Table>\n| &&
                       |<Row ss:StyleID="Header">\n| &&
                       |<Cell><Data ss:Type="String">Recipe Group</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Recipe Counter</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Operation Number</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Phase Number</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Material (Root)</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Plant</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">BOM Usage</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Alternative BOM</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">Item ID</Data></Cell>\n| &&
                       |</Row>\n|.

    lv_xml = lv_xml && REDUCE string( INIT s = `` FOR wa7 IN it_sheet7 NEXT s = s &&
                       |<Row>\n| &&
                       |<Cell><Data ss:Type="String">{ wa7-plnnr }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa7-plnal }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa7-vornr_up }</Data></Cell>\n| && " Operation Number dari vornr_up
                       |<Cell><Data ss:Type="String">{ wa7-vornr }</Data></Cell>\n| &&    " Phase Number
                       |<Cell><Data ss:Type="String">{ wa7-matnr }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa7-werk_stl }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa7-stlan }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa7-stlal }</Data></Cell>\n| &&
*                       |<Cell><Data ss:Type="String">{ |{ wa7-stlkn ALPHA = OUT }| }</Data></Cell>\n| &&
                       |<Cell><Data ss:Type="String">{ wa7-stlkn }</Data></Cell>\n| &&
                       |</Row>\n| ) && |</Table></Worksheet>\n|.

    " SHEET 8: Long Text
    lv_xml = lv_xml && |<Worksheet ss:Name="Long Text"><Table>\n| &&
                       |<Row ss:StyleID="Header">\n| &&
                       |  <Cell><Data ss:Type="String">Recipe Group</Data></Cell>\n| &&
                       |  <Cell><Data ss:Type="String">Task list node</Data></Cell>\n| &&
                       |  <Cell><Data ss:Type="String">Counter</Data></Cell>\n| &&
                       |  <Cell><Data ss:Type="String">Line</Data></Cell>\n| &&
                       |  <Cell><Data ss:Type="String">TDFORMAT</Data></Cell>\n| &&
                       |  <Cell><Data ss:Type="String">TDLINE</Data></Cell>\n| &&
                       | </Row>\n|.

    lv_xml = lv_xml && REDUCE string( INIT s = `` FOR wa8 IN it_sheet8 NEXT s = s && |<Row>\n| &&
                                                    |  <Cell><Data ss:Type="String">{ wa8-plnnr }</Data></Cell>\n| &&
                                                    |  <Cell><Data ss:Type="String">{ wa8-plnty }</Data></Cell>\n| && "
                                                    |  <Cell><Data ss:Type="String">{ wa8-zaehl }</Data></Cell>\n| &&
                                                    |  <Cell><Data ss:Type="String">{ wa8-zline }</Data></Cell>\n| &&
                                                    |  <Cell><Data ss:Type="String">{ cl_abap_dyn_prg=>escape_quotes( wa8-tdformat ) }</Data></Cell>\n| && " BF
                                                    |  <Cell><Data ss:Type="String">{ cl_abap_dyn_prg=>escape_quotes( wa8-tdline ) }</Data></Cell>\n| &&   " BG
                                                    |</Row>\n| ) && |</Table></Worksheet>\n|.

    lv_xml = lv_xml && |</Workbook>|.

    IF iv_format = 'XLSX'.
      lv_xstring = cl_abap_codepage=>convert_to( source = lv_xml codepage = `UTF-8` ).

      " Menggunakan utility standard SAP untuk memformat binary data stream langsung ke tipe berkas (.xlsx)
*      cl_salv_bs_lex=>export_from_result_data_table(
*        EXPORTING
*          is_format            = if_salv_bs_lex_format=>mc_format_xlsx
*          ir_result_data_table = cl_salv_ex_util=>factory_result_data_table( r_data = REF #( lv_xstring ) )
*        IMPORTING
*          er_result_file       = lv_xstring ).

      " Hitung total byte ukuran file agar terunduh secara penuh
*      lv_length = xstring_len( lv_xstring ).

      " Konversi data ke tabel biner untuk siap diunduh PC
      cl_bcs_convert=>xstring_to_solix(
        EXPORTING iv_xstring = lv_xstring
        RECEIVING et_solix   = lt_binary_data ).

    ELSE.
      " Konversi string XML ke binary data
      lv_xstring = cl_abap_codepage=>convert_to( source = lv_xml codepage = `UTF-8` ).

      " Konversi data xstring ke bentuk solix_tab untuk GUI Download
      cl_bcs_convert=>xstring_to_solix(
        EXPORTING iv_xstring = lv_xstring
        RECEIVING et_solix   = lt_binary_data ).
*                  ev_size    = lv_length ).
    ENDIF.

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
      MESSAGE 'Data Master Recipe Berhasil diunduh!' TYPE 'S'.
    ELSE.
      MESSAGE |Gagal mengunduh file. Error Code: { sy-subrc }| TYPE 'E'.
    ENDIF.

  ENDMETHOD.

ENDCLASS.
