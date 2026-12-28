*&---------------------------------------------------------------------*
*& Program Name     : ZGDPP_F0001                                      *
*& Module Name      : PP                                               *
*& Author           : xxxxxx xxx , xxxxx xxxxx                         *
*& Functional       :                                                  *
*& Create Date      : dd/mm/yyyy                                       *
*& Program Type     : Forms                                            *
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
REPORT zgdpp_f0001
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

* common report header and other functions
"INCLUDE zabp_header.

* other common functions
INCLUDE zabp_frm.

* BDC Include
"INCLUDE zabp_bdc.

* Smartforms
INCLUDE zabp_pparameter.
INCLUDE zabp_smartform.

*------------------standard common includes---ends---------------------*


*------------------common TOP includes for the program----------------*
INCLUDE zgdppf0001top.
*include zibmformtemptop.
*------------------common TOP includes for the program----------------*

*&---------------------------------------------------------------------*
*& selection-screen -> Selection
*&---------------------------------------------------------------------*
SELECTION-SCREEN BEGIN OF BLOCK data WITH FRAME TITLE TEXT-dat.
* coding here for your selection data
** modified by budihs 050307
PARAMETERS: p_werks LIKE t001w-werks OBLIGATORY,
            p_auart LIKE caufv-auart OBLIGATORY.
SELECT-OPTIONS: so_aufnr FOR caufv-aufnr.
PARAMETERS: p_mtart LIKE mara-mtart OBLIGATORY.
SELECT-OPTIONS: so_matnr FOR makt-matnr.
SELECTION-SCREEN SKIP 1.
PARAMETERS pa_excel   TYPE rlgrap-filename.
SELECTION-SCREEN END OF BLOCK data.


*----------------------------------------------------------------------*
* INITIALIZATION.
*----------------------------------------------------------------------*
INITIALIZATION.
  p_tdform = 'ZGDPPF0001_01'.
  PERFORM f_get_printer_def USING sy-uname
                            CHANGING p_dest.

*---------------------------------------------------------------------*
*AT SELECTION-SCREEN ON (parameters)
*---------------------------------------------------------------------*
AT SELECTION-SCREEN ON p_werks.
  SELECT SINGLE * FROM t001w WHERE werks = p_werks.
  IF sy-subrc <> 0.
    MESSAGE e000(zab) WITH 'Invalid plant'.
  ENDIF.

*-Authorization
  AUTHORITY-CHECK OBJECT 'M_MATE_WRK'
           ID 'WERKS' FIELD p_werks
           ID 'ACTVT' FIELD '03'.
  IF sy-subrc NE 0.
    MESSAGE ID 'ZAB' TYPE 'E' NUMBER 000 WITH
       'You are not authorized to'
       'DISPLAY data for Plant' p_werks .
  ENDIF.

  "  macro_atz_single_werks p_werks c_atz_display.


*&---------------------------------------------------------------------*
*& selection-screen output
*&---------------------------------------------------------------------*
AT SELECTION-SCREEN OUTPUT.

*&---------------------------------------------------------------------*
*& selection-screen.
*&---------------------------------------------------------------------*
AT SELECTION-SCREEN.

*------------------------------------------------------
* AT SELECTION SCREEN ON VALUE REQUEST
*------------------------------------------------------
AT SELECTION-SCREEN ON VALUE-REQUEST FOR pa_excel.
  PERFORM f_filename_f4 USING 'Dispensing Ticket'
                        CHANGING pa_excel.

* for alv variant
*----------------------------------------------------------------------*
* START-OF-SELECTION.
*----------------------------------------------------------------------*
START-OF-SELECTION.

  xscreen = p_disp.   "kalau disp - counter enggak naik
  t_nast_key-werks = p_werks.
  t_nast_key-auart = p_auart.
**  t_nast_key-AUFNR = p_AUFNR.
**  t_nast_key-MATNR = p_MATNR.
  tnapr-fonam      = p_tdform.

  PERFORM f_process_report.



*$*$--------------------------------------------------------------------
*    Form          : ENTRY
*    Parameter     : RETURN_CODE
*                    US_SCREEN
*$*$
*$*$ Description   : Entry subroutine for output type determination.
*$*$                 Fill P_{key} from NAST-OBJKY.
*$*$                 <Generated code>
*$*$--------------------------------------------------------------------
FORM entry USING return_code us_screen.
  t_nast_key = nast-objky.
  p_tdform   = tnapr-fonam.
  CLEAR: return_code, d_frm_subrc.
  p_disp = xscreen = us_screen.
  p_dest = nast-ldest.
  PERFORM f_process_report.
  return_code = d_frm_subrc.
ENDFORM.                    "entry


*----------------------------------------------------------------------*
* END-OF-SELECTION.
*----------------------------------------------------------------------*
END-OF-SELECTION.

*--------------common FORM INCLUDE for the program---------------------*
  INCLUDE zgdppf0001f01.
*  include zibmformtempf01.
*------------------common includes for the program---------------------*
