CLASS zcl_amdp_bom_explosion DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_amdp_marker_hdb.

    " Struktur Output HEADER
    TYPES: BEGIN OF ty_header,
             matnr  TYPE mast-matnr,
             werks  TYPE mast-werks,
             stlan  TYPE mast-stlan,
             stlnr  TYPE mast-stlnr,
             stlal  TYPE mast-stlal,
             datuv  TYPE stko-datuv,
             stlst  TYPE stko-stlst,
             bmeng  TYPE stko-bmeng,
             bmein  TYPE stko-bmein,
             stktx  TYPE stko-stktx,
             expand TYPE char1,
           END OF ty_header.
    TYPES: tt_header TYPE STANDARD TABLE OF ty_header WITH DEFAULT KEY.

    " Struktur Output DETAIL
    TYPES: BEGIN OF ty_detail,
             matnr   TYPE mast-matnr,  " 1
             werks   TYPE mast-werks,  " 2
             stlan   TYPE mast-stlan,
             stlnr   TYPE mast-stlnr,  " 3
             stlal   TYPE mast-stlal,  " 4
             stlkn   TYPE stpo-stlkn,  " 5 - Item ID (8 digit dengan leading zero)
             datuv   TYPE stko-datuv,  " 6
             stlst   TYPE stko-stlst,  " 7
             bmeng   TYPE stko-bmeng,  " 8
             bmein   TYPE stko-bmein,  " 9
             stktx   TYPE stko-stktx,  " 10
             posnr   TYPE stpo-posnr,  " 11
             postp   TYPE stpo-postp,  " 12
             idnrk   TYPE stpo-idnrk,  " 13
             menge   TYPE stpo-menge,  " 14
             meins   TYPE stpo-meins,  " 15
             alpgr   TYPE stpo-alpgr,  " 16
             alprf   TYPE stpo-alprf,  " 17
             alpst   TYPE stpo-alpst,  " 18
             ewahr   TYPE stpo-ewahr,  " 19
             sanka   TYPE stpo-sanka,  " 20
             lgort   TYPE stpo-lgort,  " 21
             sortf   TYPE stpo-sortf,
             stvkn   TYPE stpo-stvkn,
             isocode TYPE t006-isocode,  " 22
           END OF ty_detail.
    TYPES: tt_detail TYPE STANDARD TABLE OF ty_detail WITH DEFAULT KEY.


    CLASS-METHODS explode_bom
      IMPORTING
        VALUE(iv_where_clause) TYPE string
        VALUE(iv_datuv)        TYPE stko-datuv
      EXPORTING
        VALUE(et_headers)      TYPE tt_header
        VALUE(et_details)      TYPE tt_detail.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_amdp_bom_explosion IMPLEMENTATION.
  METHOD explode_bom BY DATABASE PROCEDURE FOR HDB
                     LANGUAGE SQLSCRIPT
                     OPTIONS READ-ONLY
                     USING mast stko stas stpo t006.

    DECLARE lv_mandt NVARCHAR(3) := SESSION_CONTEXT('CLIENT');

    -- Step A: Seleksi data dasar MAST yang sudah difilter dinamis oleh SELECT-OPTIONS
    lt_mast_filtered = SELECT mandt, matnr, werks, stlan, stlnr, stlal, andat
                       FROM mast
                       WHERE mandt = :lv_mandt;

    -- Menerapkan Dynamic WHERE Clause dari ABAP ke tabel temp MAST
    lt_mast = APPLY_FILTER(:lt_mast_filtered, :iv_where_clause);


    -- Step B: Query Mengisi Struktur HEADER berdasarkan MAST hasil filter
    et_headers = SELECT DISTINCT
                    m.matnr,
                    m.werks,
                    m.stlan,
                    m.stlnr,
                    m.stlal,
                    k.datuv,
                    k.stlst,
                    k.bmeng,
                    k.bmein,
                    k.stktx,
                    CAST(' ' AS CHAR(1)) AS expand
                 FROM :lt_mast AS m
                 INNER JOIN stko AS k ON k.mandt = m.mandt
                                     AND k.stlnr = m.stlnr
                                     AND k.stlal = m.stlal
                 WHERE k.datuv <= iv_datuv;


    -- Step C: Query Mengisi Struktur DETAIL
    et_details = SELECT
                    h.matnr,
                    h.werks,
                    h.stlan,
                    h.stlnr,
                    h.stlal,
                    LPAD(a.stlkn, 8, '0') AS stlkn,
                    k.datuv,
                    k.stlst,
                    k.bmeng,
                    k.bmein,
                    k.stktx,
                    p.posnr,
                    p.postp,
                    p.idnrk,
                    p.menge,
                    p.meins,
                    p.alpgr,
                    p.alprf,
                    p.alpst,
                    p.ewahr,
                    p.sanka,
                    p.lgort,
                    p.sortf,
                    p.stvkn,
                    t.isocode
                 FROM :et_headers AS h      --lt_mast AS m
                 INNER JOIN stko AS k ON    --k.mandt = m.mandt
                                         k.stlnr = h.stlnr
                                     AND k.stlal = h.stlal
                 INNER JOIN stas AS a ON a.mandt = k.mandt
                                     AND a.stlnr = k.stlnr
                                     AND a.stlal = k.stlal
                                     AND a.datuv = k.datuv
                                     AND a.lkenz = ''
                 INNER JOIN stpo AS p ON p.mandt = a.mandt
                                     AND p.stlnr = a.stlnr
                                     AND p.stlkn = a.stlkn
                                     AND p.lkenz = ''
                 LEFT OUTER JOIN t006 AS t ON t.mandt = p.mandt
                                          AND t.msehi = p.meins
                 WHERE k.datuv <= iv_datuv;

  ENDMETHOD.

ENDCLASS.
