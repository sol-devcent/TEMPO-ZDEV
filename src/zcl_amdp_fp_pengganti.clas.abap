CLASS zcl_amdp_fp_pengganti DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_amdp_marker_hdb.

    TYPES: BEGIN OF ty_final,
             cek               TYPE char1,
             vkorg             TYPE vbrk-vkorg,
             vkbur             TYPE vbrp-vkbur,
             vgbel_awal        TYPE vbrp-vgbel,
             vbeln_awal        TYPE vbrk-vbeln,
             fkdat_awal        TYPE vbrk-fkdat,
             matnr_awal        TYPE vbrp-matnr,
             arktx_awal        TYPE vbrp-arktx,
             vrkme             TYPE vbrp-vrkme,
             waerk             TYPE vbrk-waerk,
             fkimg_awal        TYPE vbrp-fkimg,
             harga_satuan_awal TYPE p LENGTH 16 DECIMALS 4,
             total_harga_awal  TYPE p LENGTH 13 DECIMALS 2,
             disc_awal         TYPE p LENGTH 13 DECIMALS 2,
             dpp_awal          TYPE vbrp-netwr,
             dpp_nilai_lain_aw TYPE vbrp-netwr,
             ppn_awal          TYPE vbrp-kzwi6,
             total_dn_awal     TYPE vbrp-kzwi5,
             " Data Akhir / Koreksi (R)
             vgbel_r           TYPE vbrp-vgbel,
             vbeln_r           TYPE vbrk-vbeln,
             fkdat_r           TYPE vbrk-fkdat,
             matnr_r           TYPE vbrp-matnr,
             arktx_r           TYPE vbrp-arktx,
             fkimg_r           TYPE vbrp-fkimg,
             harga_satuan_r    TYPE p LENGTH 16 DECIMALS 4,
             total_harga_r     TYPE p LENGTH 13 DECIMALS 2,
             disc_r            TYPE p LENGTH 13 DECIMALS 2,
             dpp_r             TYPE vbrp-netwr,
             dpp_nilai_lain_r  TYPE vbrp-netwr,
             ppn_r             TYPE vbrp-kzwi6,
             total_dn_r        TYPE vbrp-kzwi5,
           END OF ty_final.

    TYPES: BEGIN OF ty_vbeln,
             vbeln TYPE vbrk-vbeln,
           END OF ty_vbeln.

    TYPES: tt_vbeln TYPE STANDARD TABLE OF ty_vbeln WITH EMPTY KEY,
           tt_final TYPE STANDARD TABLE OF ty_final WITH EMPTY KEY.

    " Definisi Method AMDP dengan Parameter Input & Output
    CLASS-METHODS get_billing_data
      IMPORTING
        VALUE(it_vbeln1) TYPE tt_vbeln
        VALUE(it_vbeln2) TYPE tt_vbeln
      EXPORTING
        VALUE(et_final)  TYPE tt_final.


  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_amdp_fp_pengganti IMPLEMENTATION.
  METHOD get_billing_data BY DATABASE PROCEDURE FOR HDB LANGUAGE SQLSCRIPT
                          OPTIONS READ-ONLY USING vbrk vbrp.

    -- 1. Create Tabel Berdasarkan Urutan Baris (Index)
    lt_input1_idx = SELECT ROW_NUMBER() OVER() AS row_idx, vbeln AS vbeln_awal FROM :it_vbeln1;
    lt_input2_idx = SELECT ROW_NUMBER() OVER() AS row_idx, vbeln AS vbeln_pengganti FROM :it_vbeln2;

    -- Pasangkan nomor billing berdasarkan nomor baris
    lt_mapping_dokumen = SELECT a.vbeln_awal, b.vbeln_pengganti
                         FROM :lt_input1_idx AS a INNER JOIN :lt_input2_idx AS b ON a.row_idx = b.row_idx;

    -- 2. Get ITAB 1 (Billing Awal)
    lt_itab1 = SELECT h.vbeln, i.matnr, h.vkorg, h.waerk, i.vkbur, i.vrkme,
                 MAX(i.vgbel) AS vgbel,
                 MAX(h.fkdat) AS fkdat,
                 MAX(i.arktx) AS arktx,
                 SUM(i.fkimg) AS fkimg,
                 SUM(i.kzwi1) AS kzwi1,
                 SUM(i.kzwi5) AS kzwi5,
                 SUM(i.kzwi6) AS kzwi6,
                 SUM(i.netwr) AS netwr
               FROM vbrp AS i INNER JOIN vbrk AS h ON i.vbeln = h.vbeln
               WHERE h.vbeln IN ( SELECT vbeln FROM :it_vbeln1 )
               GROUP BY h.vbeln, i.matnr, h.vkorg, h.waerk, i.vkbur, i.vrkme;

    -- 3. Get ITAB 2 (Billing Pengganti)
    lt_itab2_pre = SELECT h.vbeln, i.matnr, h.vkorg, h.waerk, i.vkbur, i.vrkme,
                     MAX(i.vgbel) AS vgbel,
                     MAX(h.fkdat) AS fkdat,
                     MAX(i.arktx) AS arktx,
                     SUM(i.fkimg) AS fkimg,
                     SUM(i.kzwi1) AS kzwi1,
                     SUM(i.kzwi5) AS kzwi5,
                     SUM(i.kzwi6) AS kzwi6,
                     SUM(i.netwr) AS netwr
                   FROM vbrp AS i INNER JOIN vbrk AS h ON i.vbeln = h.vbeln
                   WHERE h.vbeln IN ( SELECT vbeln FROM :it_vbeln2 )
                   GROUP BY h.vbeln, i.matnr, h.vkorg, h.waerk, i.vkbur, i.vrkme;

    -- Mapping Billing Pengganti dengan Billing Awal
    lt_itab2 = SELECT dat.vbeln, dat.matnr, dat.vkorg, dat.waerk, dat.vkbur, dat.vrkme, dat.vgbel,
                      map.vbeln_awal AS vbeln_awal,
                      dat.fkdat, dat.arktx, dat.fkimg, dat.kzwi1, dat.kzwi5, dat.kzwi6, dat.netwr
               FROM :lt_itab2_pre AS dat
               INNER JOIN :lt_mapping_dokumen AS map ON dat.vbeln = map.vbeln_pengganti;

    -- 4. ITAB Final
    et_final = SELECT
                 -- Cek Flag dinamis
                 CASE WHEN a.fkimg <> IFNULL(b.fkimg, 0) OR
                           a.kzwi5 <> IFNULL(b.kzwi5, 0) OR
                           (TRIM(IFNULL(a.vbeln, '')) = '' AND TRIM(IFNULL(b.vbeln, '')) <> '')
                      THEN 'X' ELSE '' END AS cek,

                 -- Billing Awal
*                 a.vkorg, a.vkbur, a.vrkme, a.waerk,
                 IFNULL(a.vkorg, IFNULL(b.vkorg, '')) AS vkorg,
                 IFNULL(a.vkbur, IFNULL(b.vkbur, '')) AS vkbur,

                 a.vgbel AS vgbel_awal,
                 a.vbeln AS vbeln_awal,
                 a.fkdat AS fkdat_awal,
                 a.matnr AS matnr_awal,
                 a.arktx AS arktx_awal,
                 IFNULL(a.vrkme, IFNULL(b.vrkme, '')) AS vrkme,
                 IFNULL(a.waerk, IFNULL(b.waerk, '')) AS waerk,
                 a.fkimg AS fkimg_awal,

                 CASE WHEN a.fkimg > 0 THEN (a.kzwi1 * 100 / a.fkimg) * 100 / 111 ELSE 0 END AS harga_satuan_awal,

                 a.kzwi1 * 100 / 111 AS total_harga_awal,
                 (a.kzwi1 - a.kzwi5) * 100 / 111 AS disc_awal,
                 a.netwr AS dpp_awal,
                 a.netwr * 11 / 12 AS dpp_nilai_lain_aw,
                 a.kzwi6 * -1 AS ppn_awal,
                 a.kzwi5 AS total_dn_awal,


                 -- Billing Pengganti (R)
                 b.vgbel AS vgbel_r,
                 b.vbeln AS vbeln_r,
                 b.fkdat AS fkdat_r,
                 b.matnr AS matnr_r,
                 b.arktx AS arktx_r,
                 IFNULL(b.fkimg, 0) AS fkimg_r,

                 CASE WHEN IFNULL(b.fkimg, 0) > 0 THEN (b.kzwi1 * 100 / b.fkimg) * 100 / 111 ELSE 0 END AS harga_satuan_r,

                 IFNULL(b.kzwi1, 0) * 100 / 111 AS total_harga_r,
                 (IFNULL(b.kzwi1, 0) - IFNULL(b.kzwi5, 0)) * 100 / 111 AS disc_r,
                 IFNULL(b.netwr, 0) AS dpp_r,
                 IFNULL(b.netwr, 0) * 11 / 12 AS dpp_nilai_lain_r,
                 IFNULL(b.kzwi6, 0) * -1 AS ppn_r,
                 IFNULL(b.kzwi5, 0) AS total_dn_r
               FROM :lt_itab1 AS a FULL OUTER JOIN :lt_itab2 AS b ON a.vbeln = b.vbeln_awal AND
                                                                     a.matnr = b.matnr;

  ENDMETHOD.
ENDCLASS.
