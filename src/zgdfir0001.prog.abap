*&---------------------------------------------------------------------*
*& Program Name     : xxxxxxxxxxx                                      *
*& Module Name      : FI,CO,MM,SD,PM,QM,PP                             *
*& Author           : xxxxxx xxx , xxxxx xxxxx                         *
*& Functional       :                                                  *
*& Create Date      : dd/mm/yyyy                                       *
*& Program Type     : Report/Enhancement                               *
*& Transaction      :                                                  *
*& SAP Release      : 4.6C                                             *
*& Description      : xxxxxxxxxx xx xxxxxx xxxxxxx xxxx xxxx xxxxx     *
*&                    xxxx xx xxxxxxx xxxx xx xx xx xxxxxxxxx          *
*&---------------------------------------------------------------------*
*&                                                                     *
*& REVISION LOG                                                            *
*&                                                                     *
*& CRNO#    DATE         AUTHOR         DESCRIPTION                    *
*& ----     ----         ------         -----------                    *
*&                                                                      *
*&---------------------------------------------------------------------*
REPORT ztds_report_temp
               NO STANDARD PAGE HEADING
               LINE-SIZE 255.
*              ZFU.                 "Message class for Finish Unit
*              ZSP.                 "Spare Parts
*              ZPE.                 "Production and Engineering
*              ZFA.                 "Finance
*              ZAB.                 "ABAP and Tools

*------------------standard common includes----------------------------*
* Authorization checking macros
"INCLUDE zabp_atz.

* Upload and download flat file macors
"INCLUDE zabp_udf.

* common report header and other functions
INCLUDE zabp_header.

* other common functions
"INCLUDE zabp_frm.

* ALV common functions
INCLUDE zabp_alv_common.

* BDC Include
"INCLUDE zabp_bdc.
*------------------standard common includes---ends---------------------*


*------------------common TOP includes for the program----------------*
INCLUDE zgdfir0001top.

*------------------common TOP includes for the program----------------*

*&---------------------------------------------------------------------*
*& selection-screen -> Selection
*&---------------------------------------------------------------------*
SELECTION-SCREEN BEGIN OF BLOCK data WITH FRAME TITLE text-001.
SELECT-OPTIONS:
  so_bukrs FOR s911-bukrs,
  so_budat FOR s911-budat OBLIGATORY.
PARAMETERS:
  pa_versc LIKE zffeerpt-versc,
  pa_versr LIKE zffeerange-versr MODIF ID ver.
SELECTION-SCREEN END OF BLOCK data.

SELECTION-SCREEN BEGIN OF BLOCK data1 WITH FRAME TITLE text-002.
SELECTION-SCREEN BEGIN OF LINE.
PARAMETERS :
  radio1 RADIOBUTTON GROUP grp1 DEFAULT 'X' USER-COMMAND grp1.
SELECTION-SCREEN : COMMENT (40) text-003 FOR FIELD radio1.
SELECTION-SCREEN END OF LINE.
SELECTION-SCREEN BEGIN OF LINE.
PARAMETERS :
  radio2 RADIOBUTTON GROUP grp1.
SELECTION-SCREEN : COMMENT (40) text-004 FOR FIELD radio2.
SELECTION-SCREEN END OF LINE.
SELECTION-SCREEN BEGIN OF LINE.
PARAMETERS :
  radio3 RADIOBUTTON GROUP grp1.
SELECTION-SCREEN : COMMENT (40) text-005 FOR FIELD radio3.
SELECTION-SCREEN END OF LINE.
SELECTION-SCREEN BEGIN OF LINE.
PARAMETERS :
  radio4 RADIOBUTTON GROUP grp1.
SELECTION-SCREEN : COMMENT (40) text-006 FOR FIELD radio4.
SELECTION-SCREEN END OF LINE.
SELECTION-SCREEN BEGIN OF LINE.
PARAMETERS :
  radio5 RADIOBUTTON GROUP grp1.
SELECTION-SCREEN : COMMENT (40) text-007 FOR FIELD radio5.
SELECTION-SCREEN END OF LINE.
SELECTION-SCREEN SKIP 1.
SELECTION-SCREEN BEGIN OF LINE.
PARAMETERS :
  radio6 RADIOBUTTON GROUP grp1.
SELECTION-SCREEN : COMMENT (40) text-008 FOR FIELD radio6.
SELECTION-SCREEN END OF LINE.
SELECTION-SCREEN END OF BLOCK data1.

*PARAMETERS: p_vari  LIKE disvariant-variant. " ALV Variant

*----------------------------------------------------------------------*
* INITIALIZATION.
*----------------------------------------------------------------------*
INITIALIZATION.
  so_budat-low    = '20060601'.
  so_budat-high   = '20060630'.
  so_budat-sign   = 'I'.
  so_budat-option = 'BT'.
  APPEND so_budat.

*---------------------------------------------------------------------*
*AT SELECTION-SCREEN ON (parameters)
*---------------------------------------------------------------------*

*&---------------------------------------------------------------------*
*& selection-screen output
*&---------------------------------------------------------------------*
AT SELECTION-SCREEN OUTPUT.
  PERFORM f_modify_screen.

*&---------------------------------------------------------------------*
*& selection-screen.
*&---------------------------------------------------------------------*
AT SELECTION-SCREEN.
  CASE 'X'.
    WHEN radio4.
      IF so_budat-low(4) NE so_budat-high(4).
        MESSAGE e000(zab) WITH 'Period error'.
      ENDIF.
  ENDCASE.

*------------------------------------------------------
* AT SELECTION SCREEN ON VALUE REQUEST
*------------------------------------------------------
* for alv variant
*AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_vari.
*  PERFORM f_f4_for_variant_alv USING p_vari.

*----------------------------------------------------------------------*
* START-OF-SELECTION.
*----------------------------------------------------------------------*
START-OF-SELECTION.

  PERFORM f_init_data.
  PERFORM f_get_data.
  PERFORM f_validate_data.
  PERFORM f_print_data.
  PERFORM f_free_memory.

*----------------------------------------------------------------------*
* END-OF-SELECTION.
*----------------------------------------------------------------------*
END-OF-SELECTION.

*--------------common FORM INCLUDE for the program---------------------*
  INCLUDE zgdfir0001f01.

*------------------common includes for the program---------------------*
