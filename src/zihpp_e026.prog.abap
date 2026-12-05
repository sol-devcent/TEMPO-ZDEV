*&---------------------------------------------------------------------*
*& Report ZTDNFI_E008
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zihpp_e026 NO STANDARD PAGE HEADING.

*------------------common TOP includes for the program----------------*
INCLUDE zihpp_e026_top.
INCLUDE zabp_alv_common.
INCLUDE zabp_header.

*&---------------------------------------------------------------------*
*& SELECTION-SCREEN -> SELECTION
*&---------------------------------------------------------------------*
SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-001.
SELECT-OPTIONS: s_matnr FOR mast-matnr OBLIGATORY,
                s_werks FOR mast-werks,
                s_stlan FOR mast-stlan,
                s_stlal FOR mast-stlal.
PARAMETERS    : p_datuv LIKE stko-datuv.
SELECTION-SCREEN END OF BLOCK b1.

SELECTION-SCREEN BEGIN OF BLOCK b2 WITH FRAME TITLE TEXT-002.
PARAMETERS: butt1 RADIOBUTTON GROUP grp1 USER-COMMAND us1,
            butt2 RADIOBUTTON GROUP grp1.
SELECTION-SCREEN END OF BLOCK b2.

*----------------------------------------------------------------------*
* INITIALIZATION.
*----------------------------------------------------------------------*
INITIALIZATION.
  p_datuv = sy-datum.
  s_werks = VALUE #( sign = 'I' option = 'EQ' low = '0101' ).
  APPEND s_werks.

*&---------------------------------------------------------------------*
*& selection-screen output
*&---------------------------------------------------------------------*
AT SELECTION-SCREEN OUTPUT.
  zcl_modify_screen_output=>modify_screen( iv_group = 'GRY'
                                           iv_input = '0' ).

*&---------------------------------------------------------------------*
*& SELECTION-SCREEN ON
*&---------------------------------------------------------------------*
*AT SELECTION-SCREEN ON p_bukrs.

*----------------------------------------------------------------------*
* START-OF-SELECTION.
*----------------------------------------------------------------------*
START-OF-SELECTION.
  PERFORM f_init_data.

  DATA(lv_has_data) = abap_false.
*  PERFORM f_get_data CHANGING lv_has_data.
  PERFORM f_get_data_with_fm CHANGING lv_has_data.

  IF lv_has_data = abap_true.
    CASE 'X'.
      WHEN butt1.
        PERFORM f_print_data.
      WHEN butt2.
        PERFORM f_posting.
      WHEN OTHERS.
    ENDCASE.
    PERFORM f_free_memory.
  ELSE.
    MESSAGE 'No Data' TYPE 'S' DISPLAY LIKE 'E'.
  ENDIF.

END-OF-SELECTION.

*------------------common Routine includes for the program----------------*
  INCLUDE zihpp_e026_f01.
