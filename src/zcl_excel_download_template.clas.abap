CLASS zcl_excel_download_template DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    CLASS-METHODS fill_cell
      IMPORTING
        !iv_excel TYPE ole2_object " Menerima objek Excel utama dari program
        !iv_row   TYPE i
        !iv_col   TYPE i
        !iv_value TYPE string
        !iv_bold  TYPE i DEFAULT 0. " Default tidak tebal jika tidak diisi

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_excel_download_template IMPLEMENTATION.
  METHOD fill_cell.
    DATA: lv_cell TYPE ole2_object,
          lv_font TYPE ole2_object.

    " 1. Pilih koordinat sel berdasarkan baris (Row) dan kolom (Col)
    CALL METHOD OF iv_excel 'Cells' = lv_cell
      EXPORTING
        #1 = iv_row
        #2 = iv_col.

    " 2. Masukkan nilai ke dalam sel tersebut
    SET PROPERTY OF lv_cell 'Value' = iv_value.

    " 3. Atur format huruf tebal (Bold) jika parameternya bernilai 1
    IF iv_bold = 1.
      GET PROPERTY OF lv_cell 'Font' = lv_font.
      SET PROPERTY OF lv_font 'Bold' = iv_bold.
      FREE OBJECT lv_font. " Bebaskan memori font segera setelah dipakai
    ENDIF.

    " 4. Bersihkan objek sel dari memori RAM komputer client
    FREE OBJECT lv_cell.
  ENDMETHOD.
ENDCLASS.
