*----------------------------------------------------------------------*
*   INCLUDE ZGDFIR0001TOP                                              *
*----------------------------------------------------------------------*

*----------------------------------------------------------*
* Tables
*----------------------------------------------------------*
TABLES: s911.

*----------------------------------------------------------*
* Global Data
*----------------------------------------------------------*
DATA: va_month(20),
      va_ktxlow(8),
      va_ktxhigh(8),
      va_zrow1 LIKE zffeerange-zrow1.

RANGES: ra_hkont FOR bseg-hkont,
        ra_kunnr FOR knb1-kunnr.

*----------------------------------------------------------*
* Internal Table
*----------------------------------------------------------*
DATA: BEGIN OF t_s911 OCCURS 0.
        INCLUDE STRUCTURE s911.
DATA: END OF t_s911.
DATA: BEGIN OF t_zgdtxdt0003 OCCURS 0.
        INCLUDE STRUCTURE zgdtxdt0003.
DATA: END OF t_zgdtxdt0003.
DATA: BEGIN OF t_name1 OCCURS 0,
        bukrs LIKE s911-bukrs,
        name1 LIKE adrc-name1,
        sort2 LIKE adrc-sort2.
DATA: END OF t_name1.
DATA: BEGIN OF t_xblnr OCCURS 0,
        belnr LIKE s911-belnr,
        budat LIKE s911-budat,
        stjah LIKE s911-stjah.
DATA: END OF t_xblnr.
DATA: BEGIN OF t_knb1 OCCURS 0.
        INCLUDE STRUCTURE knb1.
DATA: END OF t_knb1.

DATA: BEGIN OF t_bkpf OCCURS 0.
        INCLUDE STRUCTURE bkpf.
DATA: END OF t_bkpf.
DATA: BEGIN OF t_bkpf1 OCCURS 0.
        INCLUDE STRUCTURE bkpf.
DATA: END OF t_bkpf1.

DATA: BEGIN OF t_bseg OCCURS 0,
        bukrs LIKE bseg-bukrs,
        belnr LIKE bseg-belnr,
        gjahr LIKE bseg-gjahr,
        kunnr LIKE bseg-kunnr,
        buzei LIKE bseg-buzei,
        dmbtr LIKE bseg-dmbtr,
        hkont LIKE bseg-hkont.
DATA: END OF t_bseg.
DATA: BEGIN OF t_bseg_v OCCURS 0.
        INCLUDE STRUCTURE t_bseg.
DATA: END OF t_bseg_v.
DATA: BEGIN OF t_bseg_s OCCURS 0.
        INCLUDE STRUCTURE t_bseg.
DATA: END OF t_bseg_s.
DATA: BEGIN OF t_bseg_p OCCURS 0.
        INCLUDE STRUCTURE t_bseg.
DATA: END OF t_bseg_p.
DATA: BEGIN OF t_bseg_c OCCURS 0.
        INCLUDE STRUCTURE t_bseg.
DATA: END OF t_bseg_c.
DATA: BEGIN OF t_bseg_h OCCURS 0.
        INCLUDE STRUCTURE t_bseg.
DATA: END OF t_bseg_h.

DATA: BEGIN OF t_zffeerpt OCCURS 0.
        INCLUDE STRUCTURE zffeerpt.
DATA: END OF t_zffeerpt.
DATA: BEGIN OF t_column OCCURS 0.
        INCLUDE STRUCTURE zffeerpt.
DATA: END OF t_column.

DATA: BEGIN OF t_zgdfidt0001 OCCURS 0.
        INCLUDE STRUCTURE zgdfidt0001.
DATA: END OF t_zgdfidt0001.

DATA: BEGIN OF t_zffeerange OCCURS 0.
        INCLUDE STRUCTURE zffeerange.
DATA: END OF t_zffeerange.

DATA: BEGIN OF t_main OCCURS 0,
        vrsio LIKE s911-vrsio,
        kbetr(11),
        zrow1 LIKE zffeerange-zrow1,
        colmn LIKE zffeerpt-colmn,
        bukrs LIKE s911-bukrs,
        name1 LIKE adrc-name1,
        kunnr LIKE knb1-kunnr,
        belnr LIKE s911-belnr,
        xblnr LIKE bkpf-xblnr,
        fakturno(20),
        ebeln LIKE s911-ebeln,
        stjah LIKE s911-stjah,
        bldat LIKE bkpf-bldat,
        budat LIKE bkpf-budat,
        hwaer LIKE s911-hwaer,
        kzwi1 LIKE s911-kzwi1,
        dmbt1 LIKE bseg-dmbtr,
        dmbt2 LIKE bseg-dmbtr,
        dmbt3 LIKE bseg-dmbtr,
        duedt LIKE s911-bldat,
        netwr LIKE s911-netwr.
DATA: END OF t_main.

DATA: BEGIN OF t_result OCCURS 0.
        INCLUDE STRUCTURE t_main.
DATA:   count1      TYPE i,
        count2      TYPE i,
        count3      TYPE i,
        count4      TYPE i,
        count5      TYPE i,
        count6      TYPE i,
        count7      TYPE i,
        count8      TYPE i,
        count9      TYPE i,
        count10     TYPE i,
        count11     TYPE i,
        count12     TYPE i,
        count13     TYPE i,
        count14     TYPE i,
        count15     TYPE i,
        count16     TYPE i,
        count17     TYPE i,

        value1      TYPE wertv9,
        value2      TYPE wertv9,
        value3      TYPE wertv9,
        value4      TYPE wertv9,
        value5      TYPE wertv9,
        value6      TYPE wertv9,
        value7      TYPE wertv9,
        value8      TYPE wertv9,
        value9      TYPE wertv9,
        value10     TYPE wertv9,
        value11     TYPE wertv9,
        value12     TYPE wertv9,
        value13     TYPE wertv9,
        value14     TYPE wertv9,
        value15     TYPE wertv9,
        value16     TYPE wertv9,
        value17     TYPE wertv9,

        fee1        LIKE s911-kzwi1,
        fee2        LIKE s911-kzwi1,
        fee3        LIKE s911-kzwi1,
        fee4        LIKE s911-kzwi1,
        fee5        LIKE s911-kzwi1,
        fee6        LIKE s911-kzwi1,
        fee7        LIKE s911-kzwi1,
        fee8        LIKE s911-kzwi1,
        fee9        LIKE s911-kzwi1,
        fee10       LIKE s911-kzwi1,
        fee11       LIKE s911-kzwi1,
        fee12       LIKE s911-kzwi1,
        fee13       LIKE s911-kzwi1,
        fee14       LIKE s911-kzwi1,
        fee15       LIKE s911-kzwi1,
        fee16       LIKE s911-kzwi1,
        fee17       LIKE s911-kzwi1,

        total_count TYPE i,
        total_value TYPE wertv9,
        total_fee   TYPE wertv9,
        total2      LIKE s911-kzwi1.
DATA: END OF t_result.

DATA: BEGIN OF t_result1 OCCURS 0.
        INCLUDE STRUCTURE t_result.
DATA: END OF t_result1.

DATA: BEGIN OF t_result2 OCCURS 0.
        INCLUDE STRUCTURE t_result.
DATA: END OF t_result2.
DATA: BEGIN OF t_result21 OCCURS 0.
        INCLUDE STRUCTURE t_result.
DATA: END OF t_result21.

DATA: BEGIN OF t_result3 OCCURS 0.
        INCLUDE STRUCTURE t_result.
DATA: END OF t_result3.
DATA: BEGIN OF t_result31 OCCURS 0.
        INCLUDE STRUCTURE t_result.
DATA: END OF t_result31.
DATA: BEGIN OF t_result32 OCCURS 0.
        INCLUDE STRUCTURE t_result.
DATA: END OF t_result32.

DATA: BEGIN OF t_period OCCURS 0.
        INCLUDE STRUCTURE t247.
DATA: END OF t_period.

DATA: BEGIN OF t_result4 OCCURS 0.
        INCLUDE STRUCTURE t_main.
DATA:   fee1        LIKE s911-kzwi1,
        fee2        LIKE s911-kzwi1,
        fee3        LIKE s911-kzwi1,
        fee4        LIKE s911-kzwi1,
        fee5        LIKE s911-kzwi1,
        fee6        LIKE s911-kzwi1,
        fee7        LIKE s911-kzwi1,
        fee8        LIKE s911-kzwi1,
        fee9        LIKE s911-kzwi1,
        fee10       LIKE s911-kzwi1,
        fee11       LIKE s911-kzwi1,
        fee12       LIKE s911-kzwi1,
        fee13       LIKE s911-kzwi1,

        total_fee   TYPE wertv9,
        persen      TYPE zdec_fi.
DATA: END OF t_result4.
DATA: BEGIN OF t_result41 OCCURS 0.
        INCLUDE STRUCTURE t_result4.
DATA: END OF t_result41.
DATA: BEGIN OF t_result5 OCCURS 0.
        INCLUDE STRUCTURE t_result4.
DATA:   txt1 LIKE zffeerpt-txt1.
DATA: END OF t_result5.

DATA: gt_ekpo TYPE TABLE OF ekpo WITH HEADER LINE.
DATA: gt_bseg TYPE TABLE OF bseg WITH HEADER LINE.
DATA: gt_zgdtxdt0003 TYPE TABLE OF zgdtxdt0003 WITH HEADER LINE.
