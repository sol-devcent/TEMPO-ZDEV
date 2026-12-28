*----------------------------------------------------------------------*
*   INCLUDE ZIBMFMMATDOCPRINTTEMPTOP                                   *
*----------------------------------------------------------------------*
  TABLES: *nast,
          nast,
          tnapr,
          mkpf,
          mseg,
          lfa1,
          ekko,
          t001w,
          mara,
          usr21,
          adrp,
          mbew,
          rkpf,
          makt,
          caufv.

**modified by budihs 03-02-2005
  TYPES: BEGIN OF ta_itab.
          INCLUDE STRUCTURE zgdppst0010.
  TYPES:  bedid  LIKE caufv-bedid,
          objnr  LIKE jest-objnr,
          stat   LIKE jest-stat,
          meins  TYPE resb-meins,
          posnr  TYPE resb-posnr,
          stlty  TYPE resb-stlty,
          stlnr  TYPE resb-stlnr,
          stlkn  TYPE resb-stlkn.
  TYPES: END OF ta_itab.

  TYPES: BEGIN OF ta_itabf.
          INCLUDE STRUCTURE zgdppst0010.
  TYPES: END OF ta_itabf.

  TYPES: BEGIN OF t_out.
          INCLUDE STRUCTURE zgdppst0011.
  TYPES: END OF t_out.

  TYPES: BEGIN OF ta_tj02t,
          istat LIKE tj02t-istat,
          txt04 LIKE tj02t-txt04,
         END OF ta_tj02t.

  TYPES: BEGIN OF ta_lock,
          aufnr LIKE caufv-aufnr,
          msg(60),
         END OF ta_lock.

*  TYPES: BEGIN OF ta_itab_sum,
*            aufnr  LIKE CAUFV-AUFNR,
*            matnr  LIKE MARA-MATNR,
*            splrv  LIKE RESB-SPLRV,
*            ERFMg  LIKE RESB-ERFMg,
*         END OF ta_itab_sum.


**modified by budihs 03-02-2005
  DATA: wa_hd TYPE ta_itab,
        wa_dt1 TYPE ta_itab,
        wa_dt2 TYPE ta_itab,
        wa_dt  TYPE ta_itabf,
        i_dt1 TYPE ta_itab OCCURS 0,
        i_dt2 TYPE ta_itab OCCURS 0,
        i_dt TYPE ta_itabf OCCURS 0,
        i_tj02t  TYPE ta_tj02t OCCURS 0,
        wa_tj02t TYPE ta_tj02t,
        i_objnr  TYPE ta_itab OCCURS 0,
        wa_objnr TYPE ta_itab,
        i_lock  TYPE ta_lock OCCURS 0,
        wa_lock TYPE ta_lock.


*  DATA: i_dttemp2_sum TYPE ta_itab_sum OCCURS 0,
*        wa_dttemp2_sum TYPE ta_itab_sum.

  DATA: i_out   TYPE t_out OCCURS 0,
        wa_out  TYPE t_out,
        i_excel TYPE t_out OCCURS 0.

**modified by budihs 03-02-2005
  DATA: BEGIN OF t_nast_key,
          werks  LIKE caufv-werks,
          auart  LIKE caufv-auart,
          aufnr  LIKE caufv-aufnr,
          gltrp  LIKE caufv-gltrp,
          matnr  LIKE makt-matnr,
        END OF t_nast_key.


  RANGES: r_istat  FOR tj02t-istat,
          r_istat1 FOR tj02t-istat.


**  DATA: BEGIN OF t_nast_key,
**          mblnr LIKE mkpf-mblnr,
**          mjahr LIKE mkpf-mjahr,
**          zeile LIKE mseg-zeile,
**        END OF t_nast_key.

  DATA  BEGIN OF t_mkpf OCCURS 1.
          INCLUDE STRUCTURE mkpf.
  DATA  END   OF t_mkpf.

  DATA: BEGIN OF t_ekpo OCCURS 0.
          INCLUDE STRUCTURE ekpo.
  DATA: END OF t_ekpo.

  DATA  BEGIN OF t_mseg OCCURS 1.
          INCLUDE STRUCTURE mseg.
  DATA  END   OF t_mseg.

  DATA  d_retcode LIKE sy-subrc.
  TABLES  komp.
  TABLES: komk    ,
          komvd   ,
          vbco3   ,
          vbdkr   ,
          vbdpr   ,
          vbdre   .

  DATA: BEGIN OF tkomv OCCURS 50.
          INCLUDE STRUCTURE komv.
  DATA: END OF tkomv.

  DATA: BEGIN OF t_konv OCCURS 50.
          INCLUDE STRUCTURE konv.
  DATA: END OF t_konv.

  DATA: BEGIN OF tvbdpr OCCURS 100.      "Internal table for items
          INCLUDE STRUCTURE vbdpr.
  DATA: END OF tvbdpr.

  DATA: BEGIN OF tkomvd OCCURS 50.
          INCLUDE STRUCTURE komvd.
  DATA: END OF tkomvd.

  DATA: BEGIN OF *tkomvd OCCURS 50.
          INCLUDE STRUCTURE komvd.
  DATA: END OF *tkomvd.

  DATA: BEGIN OF hkomv OCCURS 50.
          INCLUDE STRUCTURE komv.
  DATA: END OF hkomv.

  DATA: BEGIN OF hkomvd OCCURS 50.
          INCLUDE STRUCTURE komvd.
  DATA: END OF hkomvd.

  DATA: BEGIN OF tkomcon OCCURS 50.
          INCLUDE STRUCTURE conf_out.
  DATA: END   OF tkomcon.

  DATA: xscreen(1) TYPE c.

  DATA : l_iref_spreadsheet TYPE REF TO i_oi_spreadsheet,
         l_iref_error       TYPE REF TO i_oi_error.
