CLASS zcl_alv_factory_label DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_label,
             name   TYPE string,
             short  TYPE scrtext_s,
             medium TYPE scrtext_m,
             long   TYPE scrtext_l,
           END OF ty_label,
           tt_label TYPE STANDARD TABLE OF ty_label WITH EMPTY KEY.

    TYPES: BEGIN OF ty_field,
             fieldname TYPE string,
           END OF ty_field,
           tt_fields TYPE STANDARD TABLE OF ty_field WITH EMPTY KEY.

    TYPES: BEGIN OF ty_decimal,
             fieldname TYPE string,
             length    TYPE lvc_outlen,
             decimals  TYPE lvc_decmls,
           END OF ty_decimal,
           tt_decimal TYPE STANDARD TABLE OF ty_decimal WITH EMPTY KEY.

    CLASS-METHODS format_columns
      IMPORTING
        io_columns  TYPE REF TO cl_salv_columns_table
        it_labels   TYPE tt_label
        it_keys     TYPE tt_fields OPTIONAL
        iv_q_col    TYPE string OPTIONAL
        it_q_fields TYPE tt_fields OPTIONAL
        iv_c_col    TYPE string OPTIONAL
        it_c_fields TYPE tt_fields OPTIONAL
        it_decimals TYPE tt_decimal OPTIONAL.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_alv_factory_label IMPLEMENTATION.

  METHOD format_columns.
    " 1. Set Key Fields jika ada
    LOOP AT it_keys INTO DATA(ls_key).
      TRY.
          DATA(lv_col_name) = CONV lvc_fname( ls_key-fieldname ).
          CAST cl_salv_column_table( io_columns->get_column( lv_col_name ) )->set_key( abap_true ).
        CATCH cx_salv_not_found.
      ENDTRY.
    ENDLOOP.

    " 2. Set Referensi Quantity Column jika ada
    IF iv_q_col IS NOT INITIAL.
      DATA(lv_q_ref) = CONV lvc_fname( iv_q_col ).
      LOOP AT it_q_fields INTO DATA(ls_q_field).
        TRY.
            DATA(lv_q_col_name) = CONV lvc_fname( ls_q_field-fieldname ).
            CAST cl_salv_column_table( io_columns->get_column( lv_q_col_name ) )->set_quantity_column( lv_q_ref ).
          CATCH cx_salv_not_found cx_salv_data_error.
        ENDTRY.
      ENDLOOP..
    ENDIF.

    " 3. Set Referensi Currency Column jika ada
    IF iv_c_col IS NOT INITIAL.
      DATA(lv_c_ref) = CONV lvc_fname( iv_c_col ).
      LOOP AT it_c_fields INTO DATA(ls_c_field).
        TRY.
            DATA(lv_c_col_name) = CONV lvc_fname( ls_c_field-fieldname ).
            CAST cl_salv_column_table( io_columns->get_column( lv_c_col_name ) )->set_currency_column( lv_c_ref ).
          CATCH cx_salv_not_found cx_salv_data_error.
        ENDTRY.
      ENDLOOP.
    ENDIF.

    " 4. Change Text Label Header Kolom Report
    LOOP AT it_labels INTO DATA(ls_label).
      TRY.
          DATA(lv_lbl_col_name) = CONV lvc_fname( ls_label-name ).
          DATA(lo_col) = CAST cl_salv_column_table( io_columns->get_column( lv_lbl_col_name ) ).
          lo_col->set_short_text( ls_label-short ).
          lo_col->set_medium_text( ls_label-medium ).
          lo_col->set_long_text( ls_label-long ).
        CATCH cx_salv_not_found.
      ENDTRY.
    ENDLOOP.

    " 5. Set Format Lebar Kolom dan Desimal
    LOOP AT it_decimals INTO DATA(ls_decimals).
      TRY.
          DATA(lv_fieldname) = CONV lvc_fname( ls_decimals-fieldname ).
          DATA(lo_column) = CAST cl_salv_column_table( io_columns->get_column( lv_fieldname ) ).

          IF ls_decimals-decimals IS NOT INITIAL.
            lo_column->set_decimals( ls_decimals-decimals ).
          ENDIF.

          IF ls_decimals-length IS NOT INITIAL AND ls_decimals-length > 0.
            lo_column->set_output_length( ls_decimals-length ).
          ENDIF.
        CATCH cx_salv_not_found.
      ENDTRY.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
