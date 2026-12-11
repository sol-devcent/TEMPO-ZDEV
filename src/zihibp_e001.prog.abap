*&---------------------------------------------------------------------*
*& Report ZIHIBP_E001T
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zihibp_e001.

SELECTION-SCREEN BEGIN OF BLOCK part2 WITH FRAME TITLE gv_title.
  SELECTION-SCREEN BEGIN OF LINE.
    PARAMETERS r1 RADIOBUTTON GROUP rad DEFAULT 'X'.
    SELECTION-SCREEN COMMENT 3(15) r1_txt FOR FIELD r1.
  SELECTION-SCREEN END OF LINE.

  SELECTION-SCREEN BEGIN OF LINE.
    PARAMETERS r2 RADIOBUTTON GROUP rad.
    SELECTION-SCREEN COMMENT 3(15) r2_txt FOR FIELD r2.
  SELECTION-SCREEN END OF LINE.

  SELECTION-SCREEN BEGIN OF LINE.
    PARAMETERS r3 RADIOBUTTON GROUP rad.
    SELECTION-SCREEN COMMENT 3(15) r3_txt FOR FIELD r3.
  SELECTION-SCREEN END OF LINE.

  SELECTION-SCREEN BEGIN OF LINE.
    PARAMETERS r4 RADIOBUTTON GROUP rad.
    SELECTION-SCREEN COMMENT 3(40) r4_txt FOR FIELD r4.
  SELECTION-SCREEN END OF LINE.

  SELECTION-SCREEN BEGIN OF LINE.
    PARAMETERS r5 RADIOBUTTON GROUP rad.
    SELECTION-SCREEN COMMENT 3(40) r5_txt FOR FIELD r5.
  SELECTION-SCREEN END OF LINE.

  SELECTION-SCREEN BEGIN OF LINE.
    PARAMETERS r6 RADIOBUTTON GROUP rad.
    SELECTION-SCREEN COMMENT 3(40) r6_txt FOR FIELD r6.
  SELECTION-SCREEN END OF LINE.

  SELECTION-SCREEN BEGIN OF LINE.
    PARAMETERS r7 RADIOBUTTON GROUP rad.
    SELECTION-SCREEN COMMENT 3(40) r7_txt FOR FIELD r7.
  SELECTION-SCREEN END OF LINE.

SELECTION-SCREEN END OF BLOCK part2.

DATA : gv_params(2)    TYPE c,
       gcl_zclihibp001 TYPE REF TO zcl_ihibp001.

INITIALIZATION.
  gv_title = 'Process Selection'.
  r1_txt = 'MDT Product'.
  r2_txt = 'MDT Location'.
  r3_txt = 'MDT Customer'.
  r4_txt = 'MDT Customer Source'.
  r5_txt = 'MDT Location Product'.
  r6_txt = 'MDT Location Source'.
  r7_txt = 'MDT Production Source Header'.

AT SELECTION-SCREEN.
  LOOP AT SCREEN.
    CLEAR : gv_params.
    IF r1 = 'X'.
      gv_params = '01'.
    ELSEIF r2 = 'X'.
      gv_params = '02'.
    ELSEIF r3 = 'X'.
      gv_params = '03'.
    ELSEIF r4 = 'X'.
      gv_params = '04'.
    ELSEIF r5 = 'X'.
      gv_params = '05'.
    ELSEIF r6 = 'X'.
      gv_params = '06'.
    ELSE.
      gv_params = '07'.
    ENDIF.
  ENDLOOP.

START-OF-SELECTION.
  gcl_zclihibp001 = NEW zcl_ihibp001( iv_mdt = gv_params ).
  CALL SCREEN 9100.


*&---------------------------------------------------------------------*
*& Module STATUS_9100 OUTPUT
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
MODULE status_9100 OUTPUT.
  SET PF-STATUS 'ST9100'.
  DATA : lv_titlebar(30) TYPE c.
  CLEAR : lv_titlebar.

  IF gv_params = '01'.
    lv_titlebar = 'Product'.
  ELSEIF gv_params = '02'.
    lv_titlebar = 'Location'.
  ELSEIF gv_params = '03'.
    lv_titlebar = 'Customer'.
  ELSEIF gv_params = '04'.
    lv_titlebar = 'Customer Source'.
  ELSEIF gv_params = '05'.
    lv_titlebar = 'Location Product'.
  ELSEIF gv_params = '06'.
    lv_titlebar = 'Location Source'.
  ELSE.
    lv_titlebar = 'Production Source Header'.
  ENDIF.
  SET TITLEBAR 'TT9100' WITH lv_titlebar.
  gcl_zclihibp001->mt_initalv( ).

ENDMODULE.
*&---------------------------------------------------------------------*
*&      Module  USER_COMMAND_9100  INPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE user_command_9100 INPUT.
  CASE sy-ucomm.
    WHEN 'SAVE'.
      gcl_zclihibp001->mt_savedata( ).

    WHEN 'BACK' OR 'EXIT' OR 'CANC'.
      LEAVE TO SCREEN 0.
  ENDCASE.
ENDMODULE.
