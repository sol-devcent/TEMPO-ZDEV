CLASS zcl_ihibp_amdp_001 DEFINITION
  PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_amdp_marker_hdb.
    TYPES :
      ty_tablename(30) TYPE c,
      BEGIN OF ty_pkeytodel,
        prdid  TYPE matnr,
        locid  TYPE zihibpt001-locid,
        custid TYPE zihibpt003-custid,
        locfr  TYPE zihibpt006-locfr,
      END OF ty_pkeytodel,

      tt_pkeystodel        TYPE STANDARD TABLE OF ty_pkeytodel WITH EMPTY KEY,
      tt_result_mdloc      TYPE STANDARD TABLE OF zihibps001,
      tt_result_mdcust     TYPE STANDARD TABLE OF zihibps002,
      tt_result_mdccustsrc TYPE STANDARD TABLE OF zihibps003,
      tt_result_mdlocprod  TYPE STANDARD TABLE OF zihibps004,
      tt_result_mdlocsrc   TYPE STANDARD TABLE OF zihibps005.

    CLASS-METHODS:
      mt_generate_loc
        IMPORTING
          VALUE(iv_client) TYPE mandt
        EXPORTING
          VALUE(et_loc)    TYPE tt_result_mdloc
        RAISING
          cx_amdp_error,
      mt_savedata_loc
        IMPORTING
          VALUE(it_payload) TYPE tt_result_mdloc
        EXPORTING
          VALUE(ev_status)  TYPE int8
        RAISING
          cx_amdp_error,

      mt_generate_cust
        IMPORTING
          VALUE(iv_client) TYPE mandt
        EXPORTING
          VALUE(et_cust)   TYPE tt_result_mdcust
        RAISING
          cx_amdp_error,
      mt_savedata_cust
        IMPORTING
          VALUE(it_payload) TYPE tt_result_mdcust
        EXPORTING
          VALUE(ev_status)  TYPE int8
        RAISING
          cx_amdp_error,

      mt_generate_custsrc
        IMPORTING
          VALUE(iv_client)  TYPE mandt
        EXPORTING
          VALUE(et_custsrc) TYPE tt_result_mdccustsrc
        RAISING
          cx_amdp_error,
      mt_savedata_custsrc
        IMPORTING
          VALUE(it_payload) TYPE tt_result_mdccustsrc
        EXPORTING
          VALUE(ev_status)  TYPE int8
        RAISING
          cx_amdp_error,

      mt_generate_locprod
        IMPORTING
          VALUE(iv_client)  TYPE mandt
        EXPORTING
          VALUE(et_locprod) TYPE tt_result_mdlocprod
        RAISING
          cx_amdp_error,
      mt_savedata_locprod
        IMPORTING
          VALUE(it_payload) TYPE tt_result_mdlocprod
        EXPORTING
          VALUE(ev_status)  TYPE int8
        RAISING
          cx_amdp_error,

      mt_generate_locsrc
        IMPORTING
          VALUE(iv_client) TYPE mandt
        EXPORTING
          VALUE(et_locsrc) TYPE tt_result_mdlocsrc
        RAISING
          cx_amdp_error,
      mt_savedata_locsrc
        IMPORTING
          VALUE(it_payload) TYPE tt_result_mdlocsrc
        EXPORTING
          VALUE(ev_status)  TYPE int8
        RAISING
          cx_amdp_error,


      mt_deletedata
        IMPORTING
                  VALUE(iv_mandt)     TYPE mandt
                  VALUE(iv_cols)      TYPE char200
                  VALUE(it_keys)      TYPE tt_pkeystodel
                  VALUE(iv_tablename) TYPE ty_tablename
        EXPORTING VALUE(ev_status)    TYPE i,
      mt_preinsert_vldtn
        IMPORTING
          VALUE(iv_field)          TYPE string
          VALUE(iv_duplicatecount) TYPE i
          VALUE(iv_blankcount)     TYPE i.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.


CLASS zcl_ihibp_amdp_001 IMPLEMENTATION.

  METHOD mt_generate_loc
      BY DATABASE PROCEDURE
      FOR HDB
      LANGUAGE SQLSCRIPT
      USING t001w adrc zihibpt001.

    lt_plantmaster =
    SELECT DISTINCT plant.werks, addr.floor
    FROM t001w AS plant
    join ADRC as addr
                   on addr.addrnumber = plant.adrnr
                   and addr.client = plant.mandt
        WHERE plant.mandt = :iv_client
              and addr.floor <> '' ;

    DELETE FROM zihibpt001
    WHERE mandt = :iv_client
          and genvalue = 'X';

    lt_loc_temp =
    SELECT
    :iv_client as mandt,
    plantmaster.floor as locid,
    CASE SUBSTRING( plantmaster.floor , LOCATE( plantmaster.floor, '-' ) + 1, 10 )
     WHEN 'MKT' THEN CONCAT('02-',plantmaster.floor)
     WHEN 'FAC' THEN CONCAT('01-',plantmaster.floor)
     WHEN 'DIST' THEN CONCAT('01-',plantmaster.floor)
    END as location,
    plantmaster.werks as lociddisplay,
    CASE SUBSTRING( plantmaster.floor , LOCATE( plantmaster.floor, '-' ) + 1, 10 )
     WHEN 'MKT' THEN 'MAKT'
     WHEN 'FAC' THEN 'FAC'
     WHEN 'DIST' THEN 'DIST'
    END as locattype,
    'X' as genvalue
    FROM :lt_plantmaster as plantmaster;

*   Generate value for LOC ztable
    INSERT INTO zihibpt001
      (
          mandt,
          locid,
          location,
          lociddisplay,
          loctype,
          genvalue
      )
      SELECT mandt, locid, location, lociddisplay, locattype, genvalue
      FROM :lt_loc_temp;



    et_loc =
    SELECT *
    FROM zihibpt001 AS ibploc
    WHERE ibploc.mandt = :iv_client
    ORDER BY ibploc.genvalue DESC;


  ENDMETHOD.

  METHOD mt_savedata_loc
      BY DATABASE PROCEDURE
      FOR HDB
      LANGUAGE SQLSCRIPT
      USING zihibpt001
          zcl_ihibp_amdp_001=>mt_preinsert_vldtn
          .

    DECLARE lv_blank INTEGER;
    DECLARE lv_dup   INTEGER;
    DECLARE lv_successfield INTEGER;
    DECLARE lv_rowcount INTEGER;

  SELECT COUNT(*) INTO lv_blank
    FROM :it_payload
   WHERE locid IS NULL
      OR TRIM(locid) = ''
      OR TRIM(location) = ''
      OR TRIM(loctype) = '';

   SELECT COUNT(*) INTO lv_rowcount
    FROM :it_payload;

    IF lv_rowcount <= 0 THEN
        RETURN;
    END IF;


    CALL "ZCL_IHIBP_AMDP_001=>MT_PREINSERT_VLDTN"(
        iv_field => 'LOCID',
        iv_duplicatecount => lv_blank,
        iv_blankcount => lv_blank
    );

     MERGE INTO zihibpt001 AS t
      USING :it_payload AS s
         ON t.mandt = s.mandt
        AND t.locid = s.locid
      WHEN MATCHED THEN UPDATE SET
           t.location     = s.location,
           t.lociddisplay = s.lociddisplay,
           t.loctype      = s.loctype
      WHEN NOT MATCHED THEN INSERT
           ( mandt, locid, location, lociddisplay, loctype, genvalue )
           VALUES
           ( s.mandt, s.locid, s.location, s.lociddisplay, s.loctype, s.genvalue );

    lv_successfield = ::rowcount;

    IF lv_successfield = 0 THEN
        signal sql_error_code 10003
         SET message_text = '[MSG]Insert Failed, Please Check again';
    ELSE
        ev_status = 200;
    END if;

  ENDMETHOD.


  METHOD mt_generate_cust
      BY DATABASE PROCEDURE
      FOR HDB
      LANGUAGE SQLSCRIPT
      USING zihibpt003.

    et_cust =
        SELECT *
        FROM zihibpt003 AS ibpcust
        WHERE ibpcust.mandt = :iv_client
        ORDER BY ibpcust.genvalue DESC;

  ENDMETHOD.

  METHOD mt_savedata_cust
      BY DATABASE PROCEDURE
      FOR HDB
      LANGUAGE SQLSCRIPT
      USING zihibpt003
          zcl_ihibp_amdp_001=>mt_preinsert_vldtn
          .
    DECLARE lv_blank INTEGER;
    DECLARE lv_dup   INTEGER;
    DECLARE lv_successfield INTEGER;
    DECLARE lv_rowcount INTEGER;

    SELECT COUNT(*) INTO lv_blank
    FROM :it_payload
   WHERE custid IS NULL
      OR TRIM(custid) = ''
      OR TRIM(chnl) = ''
      OR TRIM(subchnl) = ''
      OR TRIM(custgroup) = '';

   SELECT COUNT(*) INTO lv_rowcount
    FROM :it_payload;

    IF lv_rowcount <= 0 THEN
        RETURN;
    END IF;

    CALL "ZCL_IHIBP_AMDP_001=>MT_PREINSERT_VLDTN"(
        iv_field => 'CUSTID',
        iv_duplicatecount => lv_blank,
        iv_blankcount => lv_blank
    );

     MERGE INTO zihibpt003 AS t
      USING :it_payload AS s
         ON t.mandt = s.mandt
        AND t.custid = s.custid
      WHEN MATCHED THEN UPDATE SET
           t.chnl = s.chnl,
           t.custgroup = s.custgroup,
           t.CUSTDESC = s.CUSTDESC,
           t.CUSTREGION = s.CUSTREGION,
           t.SUBCHNL = s.SUBCHNL,
           t.SALEOFF = s.SALEOFF
      WHEN NOT MATCHED THEN INSERT
           ( mandt, custid , chnl, custdesc, custgroup, custregion, subchnl, saleoff )
           VALUES
           ( s.mandt, s.custid, s.chnl, s.custdesc, s.custgroup, s.custregion,s.subchnl, s.saleoff );

    lv_successfield = ::rowcount;

    IF lv_successfield = 0 THEN
        signal sql_error_code 10003
         SET message_text = '[MSG]Insert Failed, Please Check again';
    ELSE
        ev_status = 200;
    END if;


  ENDMETHOD.


  METHOD mt_generate_custsrc
  BY DATABASE PROCEDURE
  FOR HDB
  LANGUAGE SQLSCRIPT
   USING zihibpt004 marc t001w adrc zihibpt003.

    lt_prodloc =
     SELECT
      matplant.matnr,
      matplant.werks,
      addr.floor as locid
     FROM marc as matplant
     left outer join t001w as plant
        on plant.werks = matplant.werks
     left outer join adrc as addr
        on addr.addrnumber = plant.adrnr
     WHERE addr.floor <> '';


    lt_custsrc =
     SELECT
     :iv_client as mandt,
     cust.custid as custid,
     prdloc.locid as locid,
     prdloc.matnr as prdid,
     1 as cratio,
     0 as cleadtime,
     'X' as genvalue
     FROM :lt_prodloc as prdloc
     inner join zihibpt003 as cust on cust.custid = prdloc.werks;

     DELETE FROM ZIHIBPT004
     WHERE mandt = :iv_client
            and genvalue = 'X';


     INSERT INTO ZIHIBPT004
     (mandt,
     custid,
     locid,
     prdid,
     cratio,
     cleadtime,
     genvalue)
     SELECT mandt, custid, locid, prdid, cratio, cleadtime, genvalue
     FROM :lt_custsrc;

     et_custsrc =
     SELECT
     *
     FROM zihibpt004 as custsrc
     WHERE mandt = :iv_client
     ORDER BY custsrc.genvalue DESC;


  ENDMETHOD.

  METHOD mt_savedata_custsrc
      BY DATABASE PROCEDURE
      FOR HDB
      LANGUAGE SQLSCRIPT
      USING
      zihibpt004
      zcl_ihibp_amdp_001=>mt_preinsert_vldtn .

    DECLARE lv_blank INTEGER;
    DECLARE lv_dup   INTEGER;
    DECLARE lv_successfield INTEGER;
    DECLARE lv_rowcount INTEGER;

    SELECT COUNT(*) INTO lv_blank
    FROM :it_payload
   WHERE custid IS NULL
         OR locid IS NULL
         OR prdid IS NULL
         OR TRIM(custid) = ''
         OR TRIM(locid) = ''
         OR TRIM(prdid) = '';

   SELECT COUNT(*) INTO lv_rowcount
    FROM :it_payload;

    IF lv_rowcount <= 0 THEN
        RETURN;
    END IF;

    CALL "ZCL_IHIBP_AMDP_001=>MT_PREINSERT_VLDTN"(
        iv_field => 'CUSTID,LOCID,PRDID',
        iv_duplicatecount => lv_blank,
        iv_blankcount => lv_blank
    );

     MERGE INTO zihibpt004 AS t
      USING :it_payload AS s
         ON t.mandt = s.mandt
        AND t.custid = s.custid
        AND t.prdid = s.prdid
        AND t.locid = s.locid
      WHEN MATCHED THEN UPDATE SET
           t.CRATIO = s.CRATIO,
           t.CLEADTIME = s.CLEADTIME
      WHEN NOT MATCHED THEN INSERT
           ( mandt, custid , locid, prdid, cratio, cleadtime )
           VALUES
           ( s.mandt, s.custid, s.locid, s.prdid, s.cratio, s.cleadtime );

    lv_successfield = ::rowcount;

    IF lv_successfield = 0 THEN
        signal sql_error_code 10003
         SET message_text = '[MSG]Insert Failed, Please Check again';
    ELSE
        ev_status = 200;
    END if;



  ENDMETHOD.


  METHOD mt_generate_locprod
      BY DATABASE PROCEDURE
      FOR HDB
      LANGUAGE SQLSCRIPT
      USING marc adrc t001w marm mara zdgppedt006 zihibpt005.

    lt_locprodkey =
        SELECT
            mat.matnr,
            matplant.werks,
            addr.floor,
            matplant.beskz,
            matplant.bstfe
        FROM mara as mat
        JOIN marc as matplant
                    on matplant.matnr = mat.matnr
                    and matplant.mandt = :iv_client
        JOIN t001w as plant
                    on plant.werks = matplant.werks
                    and plant.mandt = :iv_client
        JOIN adrc as addr
                  on addr.addrnumber = plant.adrnr
                  and addr.floor <> ''
                  and addr.client = :iv_client
        WHERE mat.mstae = ''
               and mat.mtart = 'ZPHA'
               and mat.mandt = :iv_client;

   lt_genroundvalue =
   SELECT
        locprdkey.matnr,
        locprdkey.werks,
        locprdkey.floor,
        locprdkey.beskz,
        locprdkey.bstfe,
        marm.umrez
   FROM :lt_locprodkey as locprdkey
   JOIN marm
    ON marm.matnr = locprdkey.matnr
    AND marm.mandt = :iv_client
   WHERE marm.meinh ='CAR';


   lt_konvbutir =
   SELECT
        locprdkey.matnr,
        locprdkey.werks,
        locprdkey.floor,
        locprdkey.beskz,
        locprdkey.bstfe,
        marm.umrez
   FROM :lt_locprodkey as locprdkey
   JOIN marm
    ON marm.matnr = locprdkey.matnr
    AND marm.mandt = :iv_client
   WHERE marm.meinh ='TAB';

   lt_yield =
   SELECT
    locprdkey.matnr,
    locprdkey.werks,
    locprdkey.floor,
    locprdkey.beskz,
    locprdkey.bstfe,
    (tyield.yield / 100) as yield
   FROM :lt_locprodkey as locprdkey
   JOIN zdgppedt006 as tyield
        ON tyield.matnr = locprdkey.matnr
        AND tyield.werks = locprdkey.werks
        AND tyield.mandt = :iv_client;


    lt_locprod =
    SELECT
        :iv_client as mandt,
        mainlocprdkey.floor AS locid,
        mainlocprdkey.matnr AS prdid,

        COALESCE(
            CASE exlocprdkey.beskz
                WHEN 'E' THEN exlocprdkey.bstfe
                ELSE genrouval.umrez
            END, 0) as genrouval,

        COALESCE(
            CASE exlocprdkey.beskz
                WHEN 'E' THEN konvbutir.umrez
                ELSE 0
            END, 0) as konvbutir,

        CASE exlocprdkey.beskz WHEN 'E' THEN 1  ELSE 0 END as lotsize,

        'TSP' as subnetworkid,

        CASE exlocprdkey.beskz WHEN 'E' THEN 7  ELSE 0 END as tstockratio,
        CASE exlocprdkey.beskz WHEN 'E' THEN 30 ELSE 0 END as numofperiod,

        COALESCE(exlocprdkey.yield, 0) as yield,

        CASE mainlocprdkey.beskz
            WHEN 'X' THEN ' '
            ELSE COALESCE(mainlocprdkey.beskz, ' ')
        END as beskz,

        'X' as genvalue
    FROM :lt_locprodkey as mainlocprdkey
    LEFT OUTER JOIN :lt_yield as exlocprdkey
        on exlocprdkey.matnr = mainlocprdkey.matnr
        and exlocprdkey.werks = mainlocprdkey.werks
    LEFT OUTER JOIN :lt_genroundvalue as genrouval
        on genrouval.matnr = mainlocprdkey.matnr
        and genrouval.werks = mainlocprdkey.werks
    LEFT OUTER JOIN :lt_konvbutir as konvbutir
        on konvbutir.matnr = mainlocprdkey.matnr
        and konvbutir.werks = mainlocprdkey.werks;

     DELETE FROM zihibpt005
     WHERE genvalue = 'X';


     INSERT INTO zihibpt005
     (
     mandt,
     locid,
     prdid,
     genrouval,
     konvbutir,
     lotsize,
     subnetworkid,
     tstockratio,
     numofperiod,
     yield,
     beskz,
     genvalue
     )
     SELECT
     mandt,
     locid,
     prdid,
     genrouval,
     konvbutir,
     lotsize,
     subnetworkid,
     tstockratio,
     numofperiod,
     yield,
     beskz,
     genvalue FROM :lt_locprod;


     et_locprod =
     SELECT *
     FROM zihibpt005
     WHERE mandt = :iv_client
     ORDER BY genvalue DESC;


  ENDMETHOD.

  METHOD mt_savedata_locprod
  BY DATABASE PROCEDURE
  FOR HDB
  LANGUAGE SQLSCRIPT
  USING zcl_ihibp_amdp_001=>mt_preinsert_vldtn zihibpt005.

    DECLARE lv_blank INTEGER;
    DECLARE lv_dup   INTEGER;
    DECLARE lv_successfield INTEGER;
    DECLARE lv_rowcount INTEGER;

    SELECT COUNT(*) INTO lv_blank
    FROM :it_payload
   WHERE TRIM(locid) = ''
      OR TRIM(prdid) = '';

   SELECT COUNT(*) INTO lv_rowcount
    FROM :it_payload;

    IF lv_rowcount <= 0 THEN
        RETURN;
    END IF;

    CALL "ZCL_IHIBP_AMDP_001=>MT_PREINSERT_VLDTN"(
        iv_field => 'LOCID,PRDID',
        iv_duplicatecount => lv_blank,
        iv_blankcount => lv_blank
    );

     MERGE INTO zihibpt005 AS t
      USING :it_payload AS s
         ON t.mandt = s.mandt
        AND t.locid = s.locid
        AND t.prdid = s.prdid
      WHEN MATCHED THEN UPDATE SET
           t.genrouval = s.genrouval,
           t.konvbutir =  s.konvbutir,
           t.lotsize = s.lotsize,
           t.subnetworkid = s.subnetworkid,
           t.tstockratio = s.tstockratio,
           t.numofperiod = s.numofperiod,
           t.yield = s.yield,
           t.beskz = s.beskz
      WHEN NOT MATCHED THEN INSERT
           ( mandt, locid, prdid, genrouval, konvbutir, lotsize, subnetworkid, tstockratio, numofperiod, yield, beskz )
           VALUES
           ( s.mandt, s.locid, s.prdid, s.genrouval, s.konvbutir, s.lotsize, s.subnetworkid, s.tstockratio, s.numofperiod, s.yield, s.beskz );

    lv_successfield = ::rowcount;

    IF lv_successfield = 0 THEN
        signal sql_error_code 10003
         SET message_text = '[MSG]Insert Failed, Please Check again';
    ELSE
        ev_status = 200;
    END if;

  ENDMETHOD.


  METHOD mt_generate_locsrc
  BY DATABASE PROCEDURE
  FOR HDB
  LANGUAGE SQLSCRIPT
  USING zihibpt006 zihibpt007 mara marc t001w adrc eord marm.

    lt_locprodkey =
    SELECT
        mat.matnr,
        matplant.werks,
        addr.floor,
        matplant.beskz,
        matplant.bstfe
    FROM mara as mat
    JOIN marc as matplant
                on matplant.matnr = mat.matnr
                and matplant.mandt = :iv_client
    JOIN t001w as plant
                on plant.werks = matplant.werks
                and plant.mandt = :iv_client
    JOIN adrc as addr
              on addr.addrnumber = plant.adrnr
              and addr.floor <> ''
              and addr.client = :iv_client
    WHERE mat.mstae = ''
           and mat.mtart = 'ZPHA'
           and mat.mandt = :iv_client;


   lt_troundvalue =
   SELECT
        locprdkey.matnr,
        locprdkey.werks,
        locprdkey.floor,
        CASE locprdkey.beskz
            WHEN 'E' THEN locprdkey.bstfe
            ELSE marm.umrez
        END AS troundvalue
   FROM :lt_locprodkey as locprdkey
   JOIN marm
    ON marm.matnr = locprdkey.matnr
    AND marm.mandt = :iv_client
   WHERE marm.meinh ='CAR';


    lt_locmstr =
    SELECT
    sl.matnr,
    sl.werks,
    lpkey.floor,
    sl.reswk,
    sl.lifnr
    FROM eord as sl
    LEFT OUTER JOIN :lt_locprodkey as lpkey
        on lpkey.matnr = sl.matnr
        and lpkey.werks = sl.werks
        and sl.mandt = :iv_client;


    lt_locsrc =
    SELECT
    :iv_client as mandt,
    sl.floor as locid,
    sl.matnr as prdid,
    CASE sl.reswk
        WHEN '' THEN locsrc.locid
        ELSE sl.reswk
    END AS locfr,
    1 as tratio,
    0 as tleadtime,
    ltrouval.troundvalue as trounding,
    'X' as genvalue
    FROM :lt_locmstr AS sl
    LEFT OUTER JOIN :lt_troundvalue as ltrouval
        on ltrouval.matnr = sl.matnr
        and ltrouval.floor = sl.floor
    LEFT OUTER JOIN zihibpt007 as locsrc on locsrc.supplier = sl.lifnr;



    DELETE FROM ZIHIBPT006
    WHERE mandt = :iv_client
    AND genvalue = 'X';

    INSERT INTO zihibpt006
    (
    mandt,
    locid,
    prdid,
    locfr,
    tratio,
    tleadtime,
    genvalue
    )
    SELECT
    mandt,
    locid,
    prdid,
    locfr,
    tratio,
    tleadtime,
    genvalue
    FROM :lt_locsrc;

    et_locsrc =
    SELECT
    *
    FROM ZIHIBPT006;

  ENDMETHOD.

  METHOD mt_savedata_locsrc
  BY DATABASE PROCEDURE
  FOR HDB
  LANGUAGE SQLSCRIPT
  USING zcl_ihibp_amdp_001=>mt_preinsert_vldtn zihibpt006.

    declare lv_blank integer;
    declare lv_dup   integer;
    declare lv_successfield integer;
    declare lv_rowcount integer;

    select count(*) into lv_blank
    from :it_payload
   where trim(locid) = ''
      or trim(prdid) = '';

   select count(*) into lv_rowcount
    from :it_payload;

    if lv_rowcount <= 0 then
        return;
    end if;

    call "ZCL_IHIBP_AMDP_001=>MT_PREINSERT_VLDTN"(
        iv_field => 'LOCID,PRDID,LOCFR',
        iv_duplicatecount => lv_blank,
        iv_blankcount => lv_blank
    );

     merge INTO zihibpt006 AS t
      USING :it_payload AS s
         ON t.mandt = s.mandt
    and t.locid = s.locid
    and t.prdid = s.prdid
    and t.locfr = s.locfr
    when matched then update set
        t.tratio = s.tratio,
        t.tleadtime = s.tleadtime,
        t.trounding = s.trounding,
        t.ratiots = s.ratiots
    when not matched then insert
    ( mandt, locid, prdid, locfr, tratio, tleadtime, trounding, ratiots)
    values
    ( s.mandt, s.locid, s.prdid, s.locfr, s.tratio, s.tleadtime, s.trounding, s.ratiots );

    lv_successfield = ::rowcount;

    IF lv_successfield = 0 THEN
    signal sql_error_code 10003
    SET message_text = '[MSG]Insert Failed, Please Check again';
    ELSE
    ev_status = 200;
    END if;

  ENDMETHOD.

  METHOD mt_deletedata
   BY DATABASE PROCEDURE
   FOR HDB
   LANGUAGE SQLSCRIPT.

    declare lv_sql nvarchar(1000);
    declare lv_cols nvarchar(1000);



    if record_count(:it_keys) > 0 THEN

    lv_cols := replace(:iv_cols, '|', ', ');

      lv_sql := 'DELETE FROM "' || escape_double_quotes(:iv_tablename) || '"'
             || ' WHERE mandt = :iv_mandt'
             || ' AND (' || lv_cols || ')'
             || ' IN ( SELECT ' || lv_cols || ' FROM :it_keys )';

      EXEC :lv_sql USING :iv_mandt, :it_keys;

      ev_status = 200;
    end if;

  ENDMETHOD.

  METHOD mt_preinsert_vldtn
      BY DATABASE PROCEDURE FOR HDB LANGUAGE SQLSCRIPT.

    IF iv_blankcount > 0 THEN
        signal sql_error_code 10002
         SET message_text = '[MSG]There is Field or row that empty, Please check again.';
    ELSEIF iv_duplicatecount > 0 THEN
        signal sql_error_code 10002
         SET message_text = '[MSG]Key is already exists, Please Check again';
    END if;

  ENDMETHOD.


ENDCLASS.
