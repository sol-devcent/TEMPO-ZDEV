*&---------------------------------------------------------------------*
*& Report zihpp_e028
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT zihpp_e028.

DATA: so_matnr  TYPE mapl-matnr,
      so_plnnr  TYPE mapl-plnnr,
      so_plnal  TYPE mapl-plnal.

*----------------------------------------------------------------------*
* Selection Screen Definition
*----------------------------------------------------------------------*
SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-001.
PARAMETERS: p_werks TYPE mapl-werks OBLIGATORY,
            p_plnty TYPE mapl-plnty OBLIGATORY DEFAULT '2',
            p_datuv TYPE mapl-datuv OBLIGATORY DEFAULT sy-datum.

SELECT-OPTIONS: s_matnr FOR so_matnr,
                s_plnnr FOR so_plnnr,
                s_plnal FOR so_plnal.
SELECTION-SCREEN END OF BLOCK b1.

SELECTION-SCREEN BEGIN OF BLOCK b2 WITH FRAME TITLE TEXT-002.
PARAMETERS: r_disp RADIOBUTTON GROUP g1 DEFAULT 'X',
            r_down RADIOBUTTON GROUP g1.
*            r_xlsx RADIOBUTTON GROUP g1 MODIF ID nds.
SELECTION-SCREEN END OF BLOCK b2.

*----------------------------------------------------------------------*
* START-OF-SELECTION
*----------------------------------------------------------------------*
START-OF-SELECTION.
  zihpp_c028=>run( is_sel = VALUE #( werks  = p_werks
                                     plnty  = p_plnty
                                     datuv  = p_datuv
                                     r_disp = r_disp
                                     r_down = r_down )
                   it_s_matnr = s_matnr[]
                   it_s_plnnr = s_plnnr[]
                   it_s_plnal = s_plnal[]
                 ).
