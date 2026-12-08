CLASS zcl_amdp_master_recipe DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_amdp_marker_hdb.

    TYPES: BEGIN OF ty_sheet1,
             plnnr TYPE mapl-plnnr,
           END OF ty_sheet1,
           tt_sheet1 TYPE STANDARD TABLE OF ty_sheet1 WITH DEFAULT KEY.

    TYPES: BEGIN OF ty_sheet2,
             plnnr      TYPE mapl-plnnr,
             plnal      TYPE mapl-plnal,
             ktext      TYPE plko-ktext,
             werks      TYPE plko-werks,
             statu      TYPE plko-statu,
             verwe      TYPE plko-verwe,
             profidnetz TYPE plko-profidnetz,
             losbs      TYPE plko-losbs,
             plnme      TYPE plko-plnme,
             datuv      TYPE plko-datuv,
             isocode    TYPE t006-isocode,
           END OF ty_sheet2,
           tt_sheet2 TYPE STANDARD TABLE OF ty_sheet2 WITH DEFAULT KEY.

    TYPES: BEGIN OF ty_sheet3,
             plnnr TYPE mapl-plnnr,
             plnal TYPE plko-plnal,
             matnr TYPE mapl-matnr,
             werks TYPE plko-werks,
             verid TYPE mkal-verid,
           END OF ty_sheet3,
           tt_sheet3 TYPE STANDARD TABLE OF ty_sheet3 WITH DEFAULT KEY.

    TYPES: BEGIN OF ty_sheet4,
             plnnr   TYPE mapl-plnnr,
             plnal   TYPE plko-plnal,
             vornr   TYPE plpo-vornr,
             ltxa1   TYPE plpo-ltxa1,
             steus   TYPE plpo-steus,
             bmsch   TYPE plpo-bmsch,
             meinh   TYPE plpo-meinh,
             umrez   TYPE plpo-umrez,
             umren   TYPE plpo-umren,
             arbpl   TYPE crhd-arbpl,
             isocode TYPE t006-isocode,
           END OF ty_sheet4,
           tt_sheet4 TYPE STANDARD TABLE OF ty_sheet4 WITH DEFAULT KEY.

    TYPES: BEGIN OF ty_sheet5,
             plnty     TYPE mapl-plnty,
             plnnr     TYPE mapl-plnnr,
             plnal     TYPE plko-plnal,
             plnkn     TYPE plpo-plnkn,
             zaehl     TYPE plpo-zaehl,
             vornr     TYPE plpo-vornr,
             ltxa1     TYPE plpo-ltxa1,
             steus     TYPE plpo-steus,
             phseq     TYPE plpo-phseq,
             bmsch     TYPE plpo-bmsch,
             meinh     TYPE plpo-meinh,
             umrez     TYPE plpo-umrez,
             umren     TYPE plpo-umren,
             vgw01     TYPE plpo-vgw01,
             vge01     TYPE plpo-vge01,
             lar01     TYPE plpo-lar01,
             vgw02     TYPE plpo-vgw02,
             vge02     TYPE plpo-vge02,
             lar02     TYPE plpo-lar02,
             vgw03     TYPE plpo-vgw03,
             vge03     TYPE plpo-vge03,
             lar03     TYPE plpo-lar03,
             vgw04     TYPE plpo-vgw04,
             vge04     TYPE plpo-vge04,
             lar04     TYPE plpo-lar04,
             slwid     TYPE plpo-slwid,
             usr00     TYPE plpo-usr00,
             usr01     TYPE plpo-usr01,
             usr02     TYPE plpo-usr02,
             usr03     TYPE plpo-usr03,
             usr04     TYPE plpo-usr04,
             use04     TYPE plpo-use04,
             txtsp     TYPE plpo-txtsp,
             plnkn_up  TYPE plpo-plnkn,    "Upline
             vornr_up  TYPE plpo-vornr,    "Upline
             tdname    TYPE stxh-tdname,
             knnrn     TYPE plab-knnrn,
             aobar     TYPE plab-aobar,
             meinh_iso TYPE t006-isocode,
             vge01_iso TYPE t006-isocode,
             vge02_iso TYPE t006-isocode,
             vge03_iso TYPE t006-isocode,
             vge04_iso TYPE t006-isocode,
           END OF ty_sheet5,
           tt_sheet5 TYPE STANDARD TABLE OF ty_sheet5 WITH DEFAULT KEY.

    TYPES: BEGIN OF ty_sheet6,
             plnty     TYPE mapl-plnty,
             plnnr     TYPE mapl-plnnr,
             plnal     TYPE plko-plnal,
             plnkn_up  TYPE plpo-plnkn,    "Upline
             vornr_up  TYPE plpo-vornr,    "Upline
             plnkn     TYPE plpo-plnkn,
             vornr     TYPE plpo-vornr,
             knnrn     TYPE plab-knnrn,
             aobar     TYPE plab-aobar,
             successor TYPE plpo-vornr,
           END OF ty_sheet6,
           tt_sheet6 TYPE STANDARD TABLE OF ty_sheet6 WITH DEFAULT KEY.

    TYPES: BEGIN OF ty_sheet7,
             plnnr    TYPE mapl-plnnr,
             plnal    TYPE plko-plnal,
*             plnkn_up TYPE plpo-plnkn,    "Upline
             vornr_up TYPE plpo-vornr,    "Upline
*             plnkn    TYPE plpo-plnkn,
             vornr    TYPE plpo-vornr,
             stlty    TYPE plmz-stlty,
             stlnr    TYPE plmz-stlnr,
             stlal    TYPE plmz-stlal,
             stlkn    TYPE char8,         "plmz-stlkn,
             werk_stl TYPE plmz-werk_stl,
*             aennr    TYPE stas-aennr,
*             lkenz    TYPE stas-lkenz,
             matnr    TYPE mast-matnr,
             stlan    TYPE mast-stlan,
           END OF ty_sheet7,
           tt_sheet7 TYPE STANDARD TABLE OF ty_sheet7 WITH DEFAULT KEY.

    TYPES: BEGIN OF ty_sheet8,
             plnty    TYPE plpo-plnty,
             plnnr    TYPE plpo-plnnr,
             plnkn    TYPE plpo-plnkn,
             zaehl    TYPE plpo-zaehl,
             tdname   TYPE stxh-tdname,
             zline    TYPE numc4,
             tdformat TYPE tdformat,
             tdline   TYPE tdline,
           END OF ty_sheet8,
           tt_sheet8 TYPE STANDARD TABLE OF ty_sheet8 WITH DEFAULT KEY.

    CLASS-METHODS get_data
      IMPORTING
        VALUE(iv_where_clause) TYPE string
        VALUE(iv_datuv)        TYPE stko-datuv
      EXPORTING
        VALUE(et_sheet1)       TYPE tt_sheet1
        VALUE(et_sheet2)       TYPE tt_sheet2
        VALUE(et_sheet3)       TYPE tt_sheet3
        VALUE(et_sheet4)       TYPE tt_sheet4
        VALUE(et_sheet5)       TYPE tt_sheet5
        VALUE(et_sheet6)       TYPE tt_sheet6
        VALUE(et_sheet7)       TYPE tt_sheet7
        VALUE(et_sheet8)       TYPE tt_sheet8.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_amdp_master_recipe IMPLEMENTATION.
  METHOD get_data BY DATABASE PROCEDURE FOR HDB
                     LANGUAGE SQLSCRIPT
                     OPTIONS READ-ONLY
                     USING mapl plko mapl mkal plas plpo plab plmz stas crhd t006 mast stpo.

    DECLARE lv_mandt NVARCHAR(3) := SESSION_CONTEXT('CLIENT');

    lt_hdr = SELECT a.matnr, a.werks, a.plnty, a.plnnr, a.plnal, a.zkriz,
                    a.zaehl, a.datuv, b.verwe, b.statu, b.plnme, b.losbs,
                    b.ktext, b.profidnetz
                    FROM mapl AS a
                    INNER JOIN plko AS b ON  b.mandt = a.mandt
                                         AND b.plnty = a.plnty
                                         AND b.plnnr = a.plnnr
                                         AND b.plnal = a.plnal
*                                         AND b.zaehl = a.zaehl
                                         AND b.loekz = a.loekz
                    WHERE a.mandt  = :lv_mandt
                      AND a.loekz  = ''
                      AND a.datuv <= :iv_datuv;

    lt_hdr_filter = APPLY_FILTER(:lt_hdr, :iv_where_clause);

    -- Sheet 1
    et_sheet1 = SELECT DISTINCT plnnr
                       FROM :lt_hdr_filter
                       ORDER BY plnnr;

    -- Sheet 2
    et_sheet2 = SELECT a.plnnr, a.plnal, a.ktext, a.werks, a.statu, a.verwe,
                       a.profidnetz, a.losbs, a.plnme, a.datuv, t.isocode
                       FROM :lt_hdr_filter AS a
                       LEFT OUTER JOIN t006 AS t ON  t.mandt = :lv_mandt
                                                 AND t.msehi = a.plnme
                       ORDER BY a.plnnr, a.plnal, a.ktext, a.werks;

    -- Sheet 3
    et_sheet3 = SELECT a.plnnr, a.plnal, a.matnr, a.werks, b.verid
                       FROM :lt_hdr_filter AS a
                       LEFT OUTER JOIN mkal AS b ON  b.mandt = :lv_mandt
                                                 AND b.matnr = a.matnr
                                                 AND b.werks = a.werks
                                                 AND b.plnty = a.plnty
                                                 AND b.plnnr = a.plnnr
                                                 AND b.alnal = a.plnal
                       ORDER BY a.plnnr, a.plnal, a.matnr, a.werks, b.verid;

    -- Sheet 4
    et_sheet4 = SELECT a.plnnr, a.plnal, b.vornr, b.ltxa1, b.steus,
                       b.bmsch, b.meinh, b.umrez, b.umren,
                       c.arbpl, --t.isocode
                       COALESCE(t.isocode, b.meinh) AS isocode
                       FROM :lt_hdr_filter AS a
                       INNER JOIN plas AS s ON  s.mandt = :lv_mandt
                                            AND s.plnty = a.plnty
                                            AND s.plnnr = a.plnnr
                                            AND s.plnal = a.plnal
                                            AND s.loekz = ''
                       INNER JOIN plpo AS b ON  b.mandt = s.mandt
                                            AND b.plnty = s.plnty
                                            AND b.plnnr = s.plnnr
                                            AND b.plnkn = s.plnkn
*                                            AND b.zaehl = s.zaehl
                                            AND b.loekz = ''
                       INNER JOIN crhd AS c ON  c.mandt = b.mandt
                                            AND c.objid = b.arbid
                       LEFT OUTER JOIN t006 AS t ON  t.mandt = b.mandt
                                                 AND t.msehi = b.meinh
                       ORDER BY a.plnnr, a.plnal, b.vornr, b.ltxa1, b.steus;

    -- Sheet 5
    et_sheet5 = SELECT a.plnty, a.plnnr, a.plnal, b.plnkn, b.zaehl,
                       b.vornr, b.ltxa1, b.steus, b.phseq, b.bmsch, b.meinh, b.umrez, b.umren,
                       b.vgw01, b.vge01, b.lar01, b.vgw02, b.vge02, b.lar02, b.vgw03,
                       b.vge03, b.lar03, b.vgw04, b.vge04, b.lar04, b.slwid, b.usr00,
                       b.usr01, b.usr02, b.usr03, b.usr04, b.use04, b.txtsp,
                       b_up.plnkn AS plnkn_up, b_up.vornr AS vornr_up,
                       CASE WHEN b.txtsp = 'E'
                            THEN :lv_mandt || a.plnty || a.plnnr || b.plnkn || b.zaehl
                            ELSE ''
                       END AS tdname,
                       c.knnrn, c.aobar,
                       t1.isocode AS meinh_iso,
                       t2.isocode AS vge01_iso,
                       t3.isocode AS vge02_iso,
                       t4.isocode AS vge03_iso,
                       t5.isocode AS vge04_iso
                       FROM :lt_hdr_filter AS a
                       INNER JOIN plas AS s ON  s.mandt = :lv_mandt
                                            AND s.plnty = a.plnty
                                            AND s.plnnr = a.plnnr
                                            AND s.plnal = a.plnal
                                            AND s.loekz = ''
                       INNER JOIN plpo AS b ON  b.mandt = s.mandt
                                            AND b.plnty = s.plnty
                                            AND b.plnnr = s.plnnr
                                            AND b.plnkn = s.plnkn
*                                            AND b.zaehl = s.zaehl
                                            AND b.phflg = 'X'
                                            AND b.loekz = ''
                       LEFT OUTER JOIN ( SELECT mandt, plnty, plnnr, plnal, plnkn, loekz, max(zaehl) as zaehl
                                           FROM plab
                                           GROUP BY mandt, plnty, plnnr, plnal, plnkn, loekz
                                       ) AS c_max ON  c_max.mandt = b.mandt
                                                  AND c_max.plnty = b.plnty
                                                  AND c_max.plnnr = b.plnnr
                                                  AND c_max.plnal = a.plnal
                                                  AND c_max.plnkn = b.plnkn
                                                  AND c_max.loekz = ''
                       LEFT OUTER JOIN plab AS c ON  c.mandt = c_max.mandt
                                                 AND c.plnty = c_max.plnty
                                                 AND c.plnnr = c_max.plnnr
                                                 AND c.plnal = c_max.plnal
                                                 AND c.plnkn = c_max.plnkn
*                                                 AND c.zaehl = c_max.zaehl
*                       LEFT OUTER JOIN plab AS c ON  c.mandt = b.mandt
*                                                 AND c.plnty = b.plnty
*                                                 AND c.plnnr = b.plnnr
*                                                 AND c.plnal = a.plnal
*                                                 AND c.plnkn = b.plnkn
                       LEFT OUTER JOIN plpo AS b_up ON  b_up.mandt = b.mandt
                                                    AND b_up.plnty = b.plnty
                                                    AND b_up.plnnr = b.plnnr
                                                    AND b_up.plnkn = b.pvzkn
                                                    AND b_up.loekz = ''
                       LEFT OUTER JOIN t006 AS t1 ON  t1.mandt = b.mandt
                                                 AND t1.msehi = b.meinh
                       LEFT OUTER JOIN t006 AS t2 ON  t2.mandt = b.mandt
                                                 AND t2.msehi = b.vge01
                       LEFT OUTER JOIN t006 AS t3 ON  t3.mandt = b.mandt
                                                 AND t3.msehi = b.vge02
                       LEFT OUTER JOIN t006 AS t4 ON  t4.mandt = b.mandt
                                                 AND t4.msehi = b.vge03
                       LEFT OUTER JOIN t006 AS t5 ON  t5.mandt = b.mandt
                                                 AND t5.msehi = b.vge04
                       ORDER BY a.plnnr, a.plnal, b.vornr, b.ltxa1, b.steus;

    -- Sheet 6
    et_sheet6 = SELECT DISTINCT a.plnty, a.plnnr, a.plnal, a.plnkn_up, a.vornr_up, a.plnkn, a.vornr,
                                a.knnrn, a.aobar, b.vornr AS successor
                       FROM :et_sheet5 AS a
                       LEFT OUTER JOIN :et_sheet5 AS b ON  b.plnty = a.plnty
                                                       AND b.plnnr = a.plnnr
                                                       AND b.plnal = a.plnal
                                                       AND b.plnkn = a.knnrn
                                                       AND a.knnrn <> '00000000'
                       ORDER BY a.plnty, a.plnnr, a.plnal, a.plnkn_up, a.vornr_up, a.plnkn, a.vornr;

    -- Sheet 7
    lt_sheet6_distinct = SELECT DISTINCT a.plnty, a.plnnr, a.plnal, a.plnkn_up, a.vornr_up, a.plnkn, a.vornr
                                FROM :et_sheet6 AS a
                                INNER JOIN :lt_hdr_filter AS b ON  b.plnty = a.plnty
                                                               AND b.plnnr = a.plnnr
                                                               AND b.plnal = a.plnal
                                                               AND b.statu = '4';

*    lt_sheet6_plmz = SELECT a.plnty, a.plnnr, a.plnal, a.plnkn_up, a.vornr_up, a.plnkn, a.vornr,
    lt_sheet6_plmz = SELECT DISTINCT a.plnty, a.plnnr, a.plnal, a.vornr_up, a.vornr,
                                      b.stlty, b.stlnr, b.stlal, b.stlkn, b.werk_stl
                            FROM :lt_sheet6_distinct AS a
                            INNER jOIN plmz AS b ON  b.mandt = lv_mandt
                                                 AND b.plnty = a.plnty
                                                 AND b.plnnr = a.plnnr
                                                 AND b.plnal = a.plnal
                                                 AND b.plnkn = a.plnkn
                                                 AND b.loekz = '';

**    lt_sheet6_stas_all = SELECT a.plnty, a.plnnr, a.plnal, a.plnkn_up, a.vornr_up, a.plnkn, a.vornr,
*    lt_sheet6_stas_all = SELECT a.plnty, a.plnnr, a.plnal, a.vornr_up, a.vornr,
*                                a.stlty, a.stlnr, a.stlal, a.stlkn, a.werk_stl,
*                                b.stvkn, b.aennr, b.lkenz
*                                FROM :lt_sheet6_plmz AS a
*                                INNER JOIN stas AS b ON  b.mandt = lv_mandt
*                                                     AND b.stlty = a.stlty
*                                                     AND b.stlnr = a.stlnr
*                                                     AND b.stlal = a.stlal
*                                                     AND b.stvkn = a.stlkn;
*
*    lt_sheet6_stas_delete = SELECT *
*                                   FROM :lt_sheet6_stas_all
*                                   WHERE lkenz = 'X';
*
*    lt_sheet6_stas_filter = SELECT *
*                                   FROM :lt_sheet6_stas_all AS main
*                                   WHERE NOT EXISTS ( SELECT 1
*                                                             FROM :lt_sheet6_stas_delete AS del
*                                                             WHERE del.stlty = main.stlty
*                                                               AND del.stlnr = main.stlnr
*                                                               AND del.stlal = main.stlal
*                                                               AND del.stlkn = main.stlkn );

    -- Optimize performance
**    lt_sheet6_stas_filter = SELECT a.plnty, a.plnnr, a.plnal, a.plnkn_up, a.vornr_up, a.plnkn, a.vornr,
*    lt_sheet6_stas_filter = SELECT a.plnty, a.plnnr, a.plnal, a.vornr_up, a.vornr,
*                                   a.stlty, a.stlnr, a.stlal, a.stlkn, a.werk_stl
*                                   FROM :lt_sheet6_plmz AS a
*                                   INNER JOIN stas AS b ON  b.mandt = lv_mandt
*                                                        AND b.stlty = a.stlty
*                                                        AND b.stlnr = a.stlnr
*                                                        AND b.stlal = a.stlal
*                                                        AND b.stvkn = a.stlkn
*                                   WHERE b.lkenz <> 'X'
*                                     AND NOT EXISTS ( SELECT 1
**                                    WHERE NOT EXISTS ( SELECT 1
*                                                             FROM stas AS del
*                                                             WHERE del.mandt = lv_mandt
*                                                               AND del.stlty = a.stlty
*                                                               AND del.stlnr = a.stlnr
*                                                               AND del.stlal = a.stlal
**                                                               AND del.stvkn = a.stlkn
*                                                               AND del.stlkn = a.stlkn
*                                                               AND del.lkenz = 'X' );
    lt_sheet6_plmz_filter = SELECT a.plnty, a.plnnr, a.plnal, a.vornr_up, a.vornr,
                                   a.stlty, a.stlnr, a.stlal, a.stlkn, a.werk_stl
                              FROM :lt_sheet6_plmz AS a
                              WHERE EXISTS ( SELECT 1
                                               FROM stas AS b
                                               INNER JOIN stpo AS c ON  c.mandt = b.mandt
                                                                    AND c.stlty = b.stlty
                                                                    AND c.stlnr = b.stlnr
                                                                    AND c.stlkn = b.stlkn
                                               WHERE b.mandt = lv_mandt
                                                 AND b.stlty = a.stlty
                                                 AND b.stlnr = a.stlnr
                                                 AND b.stlal = a.stlal
                                                 AND b.stvkn = a.stlkn
                                                 AND b.lkenz <> 'X'
                                                 AND NOT EXISTS ( SELECT 1
                                                                    FROM stas AS del
                                                                    WHERE del.mandt = b.mandt
                                                                    AND del.stlty = b.stlty
                                                                    AND del.stlnr = b.stlnr
                                                                    AND del.stlal = b.stlal
                                                                    AND del.stlkn = b.stlkn
                                                                    AND del.lkenz = 'X' ) );

*    et_sheet7 = SELECT a.plnnr, a.plnal, a.plnkn_up, a.vornr_up, a.plnkn, a.vornr,
    et_sheet7 = SELECT a.plnnr, a.plnal, a.vornr_up, a.vornr,
                       a.stlty, a.stlnr, a.stlal,
                       CAST( LPAD( a.stlkn, 8, '0' ) AS NVARCHAR(8) ) AS stlkn,
*                       a.werk_stl, a.aennr, a.lkenz, b.matnr, b.stlan
                       a.werk_stl, b.matnr, b.stlan
*                       FROM :lt_sheet6_stas_filter AS a
                       FROM :lt_sheet6_plmz_filter AS a
                       INNER JOIN mast AS b ON  b.mandt = lv_mandt
                                            AND b.werks = a.werk_stl
                                            AND b.stlnr = a.stlnr
                                            AND b.stlal = a.stlal
                       ORDER BY a.plnnr, a.plnal, a.vornr_up, a.vornr,
                                a.stlty, a.stlnr, a.stlal, a.stlkn;

    et_sheet8 = SELECT DISTINCT plnty, plnnr, plnkn, zaehl, tdname,
                                CAST('0000' AS NVARCHAR(4)) AS zline,
                                CAST('' AS NVARCHAR(2))     AS tdformat,
                                CAST('' AS NVARCHAR(132))   AS tdline
                       FROM :et_sheet5
                       WHERE txtsp = 'E';

  ENDMETHOD.
ENDCLASS.
