*&---------------------------------------------------------------------*
*& Report  ZTTACPP_E003
*&
*&---------------------------------------------------------------------*
*&
*&
*&---------------------------------------------------------------------*

REPORT  zttacpp_e003 NO STANDARD PAGE HEADING.

INCLUDE zttacpp_e003top.

PARAMETERS pa_werks       TYPE t001w-werks OBLIGATORY.
SELECT-OPTIONS so_docno   FOR s501-docno.
SELECT-OPTIONS so_sptag   FOR s501-sptag DEFAULT sy-datum.
PARAMETERS pa_desti       TYPE sy-index MODIF ID pde OBLIGATORY.

START-OF-SELECTION.
  PERFORM f_init_data.
  IF gv_subrc = 0.
    PERFORM f_get_data USING 'DO' ''.
    IF gv_subrc = 0.
      PERFORM f_ttac_login.
      PERFORM f_kirim_produk.
    ENDIF.
  ENDIF.

  CASE gv_subrc.
    WHEN 1.
      WRITE : / 'User & Email not yet maintain'.
    WHEN 2.
      WRITE : / 'User Token mismatch'.
  ENDCASE.

  INCLUDE zttacpp_e003f01.
