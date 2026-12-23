*----------------------------------------------------------------------*
*   INCLUDE ZTDS_REPORT_TEMPTOP                                        *
*----------------------------------------------------------------------*

*----------------------------------------------------------*
* Tables
*----------------------------------------------------------*
TABLES: mard, mara, makt, marc, mch1, mchb, zpp_dt001 .

*----------------------------------------------------------*
* Global Data
*----------------------------------------------------------*

TYPES: BEGIN OF t_result,
         aufnr       LIKE aufm-aufnr,
         werks       LIKE mchb-werks,
         lgort       LIKE mchb-lgort,
         mtart       LIKE mara-mtart,
         matnr       LIKE mara-matnr,
         charg       LIKE mchb-charg,
         maktx       LIKE makt-maktx,
         meins       LIKE zmdtpico-meins,
         gewei       LIKE mara-gewei,
         brgew       LIKE mara-brgew,
         voleh       LIKE mara-voleh,
         volum       LIKE mara-volum,
         "         webaz       LIKE marc-webaz,
         clabs       LIKE mchb-clabs,
         cinsm       LIKE mchb-cinsm,
         ceinm       LIKE mchb-ceinm,
         qty_prd     LIKE caufv-gamng,
         prueflos    TYPE qals-prueflos,
         "         lmenge01    TYPE qals-lmenge01,
         "         pastrterm   TYPE qals-pastrterm,


         gstri       LIKE caufv-gstri,
         est_release LIKE sy-datum,
         tot_qty     LIKE caufv-gamng,
         qty_in_kar  LIKE caufv-gamng,
         qty_in_pal  LIKE caufv-gamng,
         uom_kar     LIKE mara-meins,
         uom_pal     LIKE mara-meins,
         weight      TYPE meng15,
         volom       TYPE meng15,
         tot_weight  TYPE meng15,
         tot_vol     TYPE meng15,
         uom_kg      LIKE mara-gewei,
         uom_m3      LIKE mara-voleh,
         budat       TYPE mkpf-budat,
         line_ci     TYPE i,
         line_ce     TYPE i,
         overdue     TYPE i,

       END OF t_result.


**DATA: BEGIN OF gt_caufv OCCURS 0.
**        INCLUDE STRUCTURE caufv.
**        DATA: charg LIKE afpo-charg,
**        lgort LIKE afpo-lgort,
**        wemng like afpo-wemng,
**      END OF gt_caufv.
**DATA: gt_marm_car TYPE STANDARD TABLE OF marm.
**DATA: gt_marm_pal TYPE STANDARD TABLE OF marm.

DATA: i_result TYPE STANDARD TABLE OF t_result.
*--- Tambahkan variabel penampung Spool & PDF untuk SAP 4.6C
DATA: gv_spool_id    TYPE tsp01-rqident,
      "gt_pdf_data TYPE soli_tab,
      gv_pdf_xstring TYPE xstring,
      gt_pdf_data    TYPE STANDARD TABLE OF tline WITH HEADER LINE.
**      BEGIN OF gt_pdf_data  OCCURS 0,
**        line(100), " TYPE text1024, "(1500),
**      END OF  gt_pdf_data,

DATA: gv_filename TYPE string,
      gv_pdf_size TYPE i.

*--- Struktur parameter cetak ALV
DATA: gs_print TYPE slis_print_alv.
*--- Tambahkan variabel untuk kebutuhan Auto Send Email (SAP 4.6C)
DATA: gd_doc_data     LIKE sodocchgi1,
      gt_object_txt   LIKE solisti1 OCCURS 0 WITH HEADER LINE, " Isi Badan Email
      gt_object_pak   LIKE solisti1 OCCURS 0 WITH HEADER LINE, " Wadah Lampiran PDF
      gt_receivers    LIKE somlreci1 OCCURS 0 WITH HEADER LINE, " Daftar Penerima
      gt_packing_list LIKE sopcklsti1 OCCURS 0 WITH HEADER LINE. " Aturan Bungkus Dokumen

DATA: gv_pdf_lines TYPE i,
      gv_tab_lines TYPE i.
