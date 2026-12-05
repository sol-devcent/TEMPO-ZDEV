CLASS zcl_alv_event_handler DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_double_click_config,
             column_name  TYPE lvc_fname,   " Menggunakan tipe LVC untuk Grid
             parameter_id TYPE memory_id,
             tcode        TYPE sytcode,
           END OF ty_double_click_config,
           tt_double_click_config TYPE STANDARD TABLE OF ty_double_click_config WITH EMPTY KEY.

    METHODS constructor
      IMPORTING
        io_grid           TYPE REF TO cl_gui_alv_grid
        ir_report_data    TYPE REF TO data
        it_click_configs  TYPE tt_double_click_config OPTIONAL.

    METHODS handle_toolbar
      FOR EVENT toolbar OF cl_gui_alv_grid
      IMPORTING e_object e_interactive.

    METHODS handle_user_command
      FOR EVENT user_command OF cl_gui_alv_grid
      IMPORTING e_ucomm.

    " Diubah menggunakan Event resmi dari CL_GUI_ALV_GRID
    METHODS handle_double_click
      FOR EVENT double_click OF cl_gui_alv_grid
      IMPORTING e_row e_column.

  PROTECTED SECTION.

  PRIVATE SECTION.
    DATA: mo_grid         TYPE REF TO cl_gui_alv_grid,
          mr_data_ref     TYPE REF TO data,
          mt_click_config TYPE tt_double_click_config.
ENDCLASS.

CLASS zcl_alv_event_handler IMPLEMENTATION.

  METHOD constructor.
    mo_grid         = io_grid.
    mr_data_ref     = ir_report_data.
    mt_click_config = it_click_configs.
  ENDMETHOD.

  METHOD handle_toolbar.
    DATA: ls_button TYPE stb_button.
    ls_button-function  = 'DELETE_SELECTED_ROWS'.
    ls_button-icon      = icon_delete.
    ls_button-text      = 'Hapus Baris'.
    ls_button-quickinfo = 'Hapus Semua Baris Terpilih'.
    APPEND ls_button TO e_object->mt_toolbar.
  ENDMETHOD.

  METHOD handle_user_command.
    FIELD-SYMBOLS: <lt_table> TYPE STANDARD TABLE.
    ASSIGN mr_data_ref->* TO <lt_table>.

    CASE e_ucomm.
      WHEN 'DELETE_SELECTED_ROWS'.
        DATA: lt_selected_rows TYPE lvc_t_row.

        " Mengambil baris terpilih versi CL_GUI_ALV_GRID
        mo_grid->get_selected_rows( IMPORTING et_index_rows = lt_selected_rows ).

        IF lt_selected_rows IS NOT INITIAL.
          SORT lt_selected_rows BY index DESCENDING.

          LOOP AT lt_selected_rows INTO DATA(ls_row).
            DELETE <lt_table> INDEX ls_row-index.
          ENDLOOP.

          " Refresh Tampilan versi CL_GUI_ALV_GRID
          mo_grid->refresh_table_display( ).
          MESSAGE 'Baris berhasil dihapus dari tampilan.' TYPE 'S'.
        ELSE.
          MESSAGE 'Silakan pilih baris yang ingin dihapus terlebih dahulu.' TYPE 'I'.
        ENDIF.
    ENDCASE.
  ENDMETHOD.

  METHOD handle_double_click.
    FIELD-SYMBOLS: <lt_table> TYPE STANDARD TABLE.
    ASSIGN mr_data_ref->* TO <lt_table>.

    READ TABLE mt_click_config INTO DATA(ls_cfg) WITH KEY column_name = e_column-fieldname.
    IF sy-subrc = 0.

      READ TABLE <lt_table> ASSIGNING FIELD-SYMBOL(<ls_row>) INDEX e_row-index.
      IF sy-subrc = 0.

        ASSIGN COMPONENT e_column-fieldname OF STRUCTURE <ls_row> TO FIELD-SYMBOL(<lv_doc_number>).

        IF <lv_doc_number> IS ASSIGNED AND <lv_doc_number> IS NOT INITIAL.
          SET PARAMETER ID ls_cfg-parameter_id FIELD <lv_doc_number>.
          CALL TRANSACTION ls_cfg-tcode AND SKIP FIRST SCREEN.
        ENDif.

      ENDIF.
    ELSE.
      MESSAGE |Anda melakukan double-click pada Baris: { e_row-index }, Kolom: { e_column-fieldname }| TYPE 'I'.
    ENDIF.
  ENDMETHOD.

ENDCLASS.

