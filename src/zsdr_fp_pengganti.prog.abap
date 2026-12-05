*&---------------------------------------------------------------------*
*& Report zsdr_fp_pengganti
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zsdr_fp_pengganti.

TABLES: sscrfields.

SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-001.
*PARAMETERS: p_vbeln1 TYPE vbeln_vf OBLIGATORY, " No Billing Awal
*            p_vbeln2 TYPE vbeln_vf OBLIGATORY. " No Billing Koreksi
PARAMETERS: p_fname TYPE localfile MODIF ID fln.
SELECTION-SCREEN END OF BLOCK b1.

SELECTION-SCREEN BEGIN OF BLOCK b2 WITH FRAME TITLE TEXT-002.
PARAMETERS: but1 RADIOBUTTON GROUP grp1 DEFAULT 'X' USER-COMMAND us1,
            but2 RADIOBUTTON GROUP grp1.
SELECTION-SCREEN END OF BLOCK b2.

*&---------------------------------------------------------------------*
*& SELECTION-SCREEN OUTPUT
*&---------------------------------------------------------------------*
AT SELECTION-SCREEN OUTPUT.
  CASE 'X'.
    WHEN but2.
      zcl_modify_screen_output=>modify_screen( iv_group  = 'FLN'
                                               iv_active = '0' ).
    WHEN OTHERS.
  ENDCASE.

*&---------------------------------------------------------------------*
*& SELECTION-SCREEN.
*&---------------------------------------------------------------------*
AT SELECTION-SCREEN.
  CASE sscrfields-ucomm.
    WHEN 'ONLI' OR space.
      IF but1 = 'X' AND p_fname IS INITIAL.
        zcl_modify_screen_output=>modify_screen( iv_group  = 'FLN'
                                                 iv_input  = '1' ).
        MESSAGE 'File name must be entry' TYPE 'E'.
      ENDIF.
    WHEN OTHERS.
  ENDCASE.

*&---------------------------------------------------------------------*
*& SELECTION-SCREEN ON VALUE-REQUEST FOR
*&---------------------------------------------------------------------*
AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_fname.
  zcl_get_excel_file=>f4_filename( CHANGING cv_fname = p_fname ).

*&---------------------------------------------------------------------*
*& START-OF-SELECTION
*&---------------------------------------------------------------------*
START-OF-SELECTION.

  CASE 'X'.
    WHEN but1.
      PERFORM f_display_report.
    WHEN but2.
      PERFORM f_download_template.
  ENDCASE.

  INCLUDE zsdr_fp_pengganti_f01.
