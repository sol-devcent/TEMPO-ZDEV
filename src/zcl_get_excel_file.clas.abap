CLASS zcl_get_excel_file DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    CLASS-METHODS f4_filename
      CHANGING
        !cv_fname TYPE localfile.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_get_excel_file IMPLEMENTATION.
  METHOD f4_filename.
    DATA: lv_directory TYPE string,
          lt_filetable TYPE filetable,
          ls_line      TYPE file_table, " Menggunakan tipe standar SAP untuk baris filetable
          lv_rc        TYPE i.

    " 1. Ambil direktori temporary user
    cl_gui_frontend_services=>get_temp_directory(
      CHANGING
        temp_dir = lv_directory
    ).

    " 2. Tampilkan dialog untuk memilih file Excel
    cl_gui_frontend_services=>file_open_dialog(
      EXPORTING
        window_title      = 'SELECT THE FILE'
        initial_directory = lv_directory
        file_filter       = '*.xlsx;*.xls' " Dibatasi langsung ke format Excel agar user tidak salah pilih
        multiselection    = abap_false
      CHANGING
        file_table        = lt_filetable
        rc                = lv_rc
    ).

    " 3. Jika user berhasil memilih file (rc >= 1 menunjukkan jumlah file yang dipilih)
    IF lv_rc >= 1.
      READ TABLE lt_filetable INDEX 1 INTO ls_line.
      IF sy-subrc = 0.
        cv_fname = ls_line-filename.
      ENDIF.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
