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
*& REVISION LOG                                                        *
*&                                                                     *
*& CRNO#    DATE         AUTHOR         DESCRIPTION                    *
*& ----     ----         ------         -----------                    *
*&                                                                     *
*&---------------------------------------------------------------------*
REPORT zpp_r005 NO STANDARD PAGE HEADING
                        LINE-SIZE 255.
*              ZFU.                 "Message class for Finish Unit
*              ZSP.                 "Spare Parts
*              ZPE.                 "Production and Engineering
*              ZFA.                 "Finance
*              ZAB.                 "ABAP and Tools

*------------------standard common includes----------------------------*
* Authorization checking macros
INCLUDE zabp_atz.

* Upload and download flat file macors
INCLUDE zabp_udf.

* common report header and other functions
INCLUDE zabp_header.

* other common functions
INCLUDE zabp_frm.

* ALV common functions
INCLUDE zabp_alv_common.

* BDC Include
INCLUDE zabp_bdc.
*------------------standard common includes---ends---------------------*


*------------------common TOP includes for the program----------------*
INCLUDE zpp_r005top.

*------------------common TOP includes for the program----------------*

*&---------------------------------------------------------------------*
*& selection-screen -> Selection
*&---------------------------------------------------------------------*
SELECTION-SCREEN BEGIN OF BLOCK data WITH FRAME TITLE TEXT-001.
SELECT-OPTIONS: s_werks FOR mard-werks NO INTERVALS NO-EXTENSION OBLIGATORY,
                s_matnr FOR mard-matnr,
                s_charg FOR mchb-charg.
SELECTION-SCREEN SKIP 1.
PARAMETERS p_usgrp TYPE zpp_dt001-usrgrp.
PARAMETERS p_email TYPE zurl200 OBLIGATORY DEFAULT 'email@thetempogroup.com'.
PARAMETERS p_days  TYPE i OBLIGATORY DEFAULT 14.
SELECTION-SCREEN SKIP 1.

PARAMETERS p_path_s LIKE rlgrap-filename MODIF ID fl1. "DEFAULT '/outbound/test/'.
SELECTION-SCREEN END OF BLOCK data.

SELECTION-SCREEN BEGIN OF BLOCK variant WITH FRAME TITLE TEXT-003.
PARAMETERS: pa_vari  LIKE disvariant-variant.
SELECTION-SCREEN SKIP 1.
PARAMETERS: p_check AS CHECKBOX.
PARAMETERS: p_back AS CHECKBOX.
SELECTION-SCREEN END OF BLOCK variant.

*----------------------------------------------------------------------*
* INITIALIZATION.
*----------------------------------------------------------------------*
INITIALIZATION.

*---------------------------------------------------------------------*
*AT SELECTION-SCREEN ON (parameters)
*---------------------------------------------------------------------*
*AT SELECTION-SCREEN ON p_werks.

*&---------------------------------------------------------------------*
*& selection-screen output
*&---------------------------------------------------------------------*
AT SELECTION-SCREEN OUTPUT.

*&---------------------------------------------------------------------*
*& selection-screen.
*&---------------------------------------------------------------------*
AT SELECTION-SCREEN.
  IF s_werks[] IS NOT INITIAL.
    DATA(lv_werks) = s_werks-low.
    CASE lv_werks.
      WHEN '0101' OR '0102'.
        p_path_s = '/outbound/tsp/'.
      WHEN '3600'.
        p_path_s = '/outbound/kmm/'.
      WHEN OTHERS.
        CLEAR p_path_s.
        MESSAGE 'For 0101/0102/3600 Plant only' TYPE 'S' DISPLAY LIKE 'E'.
    ENDCASE.
  ELSE.
    CLEAR p_path_s.
  ENDIF.

*------------------------------------------------------
* AT SELECTION SCREEN ON VALUE REQUEST
*------------------------------------------------------
AT SELECTION-SCREEN ON VALUE-REQUEST FOR pa_vari.
  PERFORM f_f4_for_variant_alv CHANGING pa_vari.

*----------------------------------------------------------------------*
* START-OF-SELECTION.
*----------------------------------------------------------------------*
START-OF-SELECTION.

  IF p_path_s IS INITIAL.
    STOP.
  ENDIF.

  PERFORM f_init_data.
  PERFORM f_get_data.
  DELETE i_result[] WHERE aufnr IS INITIAL.
  DELETE i_result[] WHERE est_release IS INITIAL.
  DELETE i_result[] WHERE overdue < p_days.
  IF i_result[] IS NOT INITIAL.
    IF p_back NE 'X'.
      PERFORM f_print_data.
    ENDIF.
    PERFORM f_print_data1.
  ELSE.
    WRITE: / 'No Data'.
  ENDIF.
  PERFORM f_free_memory.

*----------------------------------------------------------------------*
* END-OF-SELECTION.
*----------------------------------------------------------------------*
END-OF-SELECTION.

*--------------common FORM INCLUDE for the program---------------------*
  INCLUDE zpp_r005f01.
*  INCLUDE zmm_r001f01.
