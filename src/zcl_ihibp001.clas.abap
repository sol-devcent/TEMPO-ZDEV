CLASS zcl_ihibp001 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    TYPES:
      BEGIN OF ty_text,
        mdt       TYPE c LENGTH 2,
        fieldname TYPE lvc_fname,
        text      TYPE scrtext_l,
      END OF ty_text,
      tt_text TYPE SORTED TABLE OF ty_text WITH UNIQUE KEY mdt fieldname.

    TYPES:
      BEGIN OF ty_mdloc.
        INCLUDE TYPE zihibps001.
    TYPES: celltab TYPE lvc_t_styl,
      END OF ty_mdloc,

      BEGIN OF ty_mdcust.
        INCLUDE TYPE zihibps002.
    TYPES: celltab TYPE lvc_t_styl,
      END OF ty_mdcust,

      BEGIN OF ty_mdcustsrc.
        INCLUDE TYPE zihibps003.
    TYPES: celltab TYPE lvc_t_styl,
      END OF ty_mdcustsrc,

      BEGIN OF ty_mdlocprod.
        INCLUDE TYPE zihibps004.
    TYPES: celltab TYPE lvc_t_styl,
      END OF ty_mdlocprod,

      BEGIN OF ty_mdlocsrc.
        INCLUDE TYPE zihibps005.
    TYPES: celltab TYPE lvc_t_styl,
      END OF ty_mdlocsrc,

      BEGIN OF ty_mdprodsrch.
        INCLUDE TYPE zihibps006.
    TYPES: celltab TYPE lvc_t_styl,
      END OF ty_mdprodsrch,



      tt_mdloc      TYPE STANDARD TABLE OF ty_mdloc WITH EMPTY KEY,
      tt_mdcust     TYPE STANDARD TABLE OF ty_mdcust WITH EMPTY KEY,
      tt_mdcustsrc  TYPE STANDARD TABLE OF ty_mdcustsrc WITH EMPTY KEY,
      tt_mdlocprod  TYPE STANDARD TABLE OF ty_mdlocprod WITH EMPTY KEY,
      tt_mdlocsrc   TYPE STANDARD TABLE OF ty_mdlocsrc WITH EMPTY KEY,
      tt_mdprodsrch TYPE STANDARD TABLE OF ty_mdprodsrch WITH EMPTY KEY.

    DATA:
      gv_mdt(2)         TYPE c,
      gr_alv            TYPE REF TO cl_gui_alv_grid,
      gr_cc             TYPE REF TO cl_gui_custom_container,
      gt_data           TYPE REF TO data,
      gv_mandt          TYPE mandt READ-ONLY,
      gt_mdtprod        TYPE STANDARD TABLE OF zihibpcds001,
      gt_mdtloc         TYPE STANDARD TABLE OF zihibps001,
      gt_mdtcust        TYPE STANDARD TABLE OF zihibps002,
      gt_mdtcustsrc     TYPE STANDARD TABLE OF zihibps003,
      gt_mdtlocprod     TYPE STANDARD TABLE OF zihibps004,
      gt_mdtlocsrc      TYPE STANDARD TABLE OF zihibps005,
      gt_mdtprodsrch    TYPE STANDARD TABLE OF zihibps006,


      gt_finmdtloc      TYPE tt_mdloc,
      gt_finmdtcust     TYPE tt_mdcust,
      gt_finmdtcustsrc  TYPE tt_mdcustsrc,
      gt_finmdtlocprod  TYPE tt_mdlocprod,
      gt_finmdtlocsrc   TYPE tt_mdlocsrc,
      gt_finmdtprodsrch TYPE tt_mdprodsrch.

    CONSTANTS:
      gc_stylefield(10)     TYPE c VALUE 'CELLTAB',
      gc_ccalv(10)          TYPE c VALUE 'CC_ALV',
      gc_loctype_mkt(5)     TYPE c VALUE 'MAKT',
      gc_loctype_dist(5)    TYPE c VALUE 'DIST',
      gc_loctype_fac(5)     TYPE c VALUE 'FAC',
      gc_tblmdtprod         TYPE tabname VALUE 'ZIHIBPCDS001',
      gc_tblviewmdtprod     TYPE tabname VALUE 'ZIHIBPCDS001V',
      gc_tblmdtloc          TYPE tabname VALUE 'ZIHIBPT001',
      gc_tblmdtcust         TYPE tabname VALUE 'ZIHIBPT003',
      gc_tblmdtcustsrc      TYPE tabname VALUE 'ZIHIBPT004',
      gc_tblmdtlocprod      TYPE tabname VALUE 'ZIHIBPT005',
      gc_tblmdtlocsrc       TYPE tabname VALUE 'ZIHIBPT006',
      gc_tblmdtprodsrch     TYPE tabname VALUE 'ZIHIBPCDS002',
      gc_tblviewmdtprodsrch TYPE tabname VALUE 'ZIHIBPCDS002V'.

    METHODS constructor
      IMPORTING
        !iv_mdt LIKE gv_mdt .
    METHODS mt_initalv .
    METHODS mt_savedata
      EXPORTING
        !et_status TYPE int8 .
  PROTECTED SECTION.

  PRIVATE SECTION.
    METHODS :
      mt_buildalv ,
      mt_buildlayout CHANGING  is_layout TYPE lvc_s_layo,
      mt_buildfieldcat CHANGING  it_fieldcat TYPE lvc_t_fcat,
      mt_set_row_styles
        IMPORTING it_fieldcat TYPE lvc_t_fcat
        CHANGING  ct_data     TYPE STANDARD TABLE,
      mt_getdata,
      mt_get_errmsg
        IMPORTING iv_err           TYPE string
        RETURNING VALUE(rt_errmsg) TYPE string.
ENDCLASS.



CLASS zcl_ihibp001 IMPLEMENTATION.


  METHOD constructor.
    gv_mdt = iv_mdt.
    gv_mandt = sy-mandt.
  ENDMETHOD.

  METHOD mt_initalv.

    me->mt_getdata( ).
    me->mt_buildalv( ).

  ENDMETHOD.

  METHOD mt_buildalv.

    FIELD-SYMBOLS:
      <lt_source> TYPE STANDARD TABLE,
      <lt_outtab> TYPE STANDARD TABLE.

    DATA:
      lt_fieldcat TYPE lvc_t_fcat,
      ls_fieldcat TYPE lvc_s_fcat,
      ls_layout   TYPE lvc_s_layo,
      lv_mdt(2)   TYPE c.

    lv_mdt = gv_mdt.

    CASE lv_mdt.
      WHEN '01'.
        ASSIGN gt_mdtprod TO <lt_outtab>.
      WHEN '02'.
        ASSIGN gt_finmdtloc TO <lt_outtab>.
      WHEN '03'.
        ASSIGN gt_finmdtcust TO <lt_outtab>.
      WHEN '04'.
        ASSIGN gt_finmdtcustsrc TO <lt_outtab>.
      WHEN '05'.
        ASSIGN gt_finmdtlocprod TO <lt_outtab>.
      WHEN '06'.
        ASSIGN gt_finmdtlocsrc TO <lt_outtab>.
      WHEN '07'.
        ASSIGN gt_mdtprodsrch TO <lt_outtab>.
      WHEN OTHERS.
        RETURN.
    ENDCASE.

    me->mt_buildfieldcat( CHANGING it_fieldcat = lt_fieldcat ).

    me->mt_set_row_styles( EXPORTING it_fieldcat = lt_fieldcat
                           CHANGING  ct_data     = <lt_outtab> ).

    IF gr_alv IS NOT BOUND.

      CREATE OBJECT gr_cc
        EXPORTING
          container_name = gc_ccalv.

      CREATE OBJECT gr_alv
        EXPORTING
          i_parent = gr_cc.

      me->mt_buildlayout( CHANGING
                                is_layout = ls_layout ).

      ls_layout-stylefname = gc_stylefield.

      gr_alv->set_table_for_first_display(
        EXPORTING
          is_layout       = ls_layout
        CHANGING
          it_outtab       = <lt_outtab>
          it_fieldcatalog = lt_fieldcat ).

    ELSE.                            " already exists: refresh only

      DATA(ls_stable) = VALUE lvc_s_stbl( row = abap_true col = abap_true ).

      gr_alv->refresh_table_display(
        EXPORTING
          is_stable = ls_stable
        EXCEPTIONS
          finished  = 1
          OTHERS    = 2 ).

    ENDIF.
  ENDMETHOD.

  METHOD mt_buildfieldcat.

    CLEAR it_fieldcat.

*    Create Structure - Need to be changed
    DATA(lv_structure) = SWITCH tabname( gv_mdt
                         WHEN '01' THEN gc_tblviewmdtprod
                         WHEN '02' THEN gc_tblmdtloc
                         WHEN '03' THEN gc_tblmdtcust
                         WHEN '04' THEN gc_tblmdtcustsrc
                         WHEN '05' THEN gc_tblmdtlocprod
                         WHEN '06' THEN gc_tblmdtlocsrc
                         WHEN '07' THEN gc_tblviewmdtprodsrch ).

    IF lv_structure IS INITIAL.
      RETURN. "unknown mdt
    ENDIF.


*    Create Field Catalog
    CALL FUNCTION 'LVC_FIELDCATALOG_MERGE'
      EXPORTING
        i_structure_name = lv_structure
      CHANGING
        ct_fieldcat      = it_fieldcat
      EXCEPTIONS
        OTHERS           = 1.
    IF sy-subrc <> 0.
      MESSAGE 'Building Fieldcatalog is failed. Either the structure or the t_fcat is invalid' TYPE 'E'.
    ENDIF.


    DATA(lt_text) = VALUE tt_text(
  ( mdt = '01' fieldname = 'UOMID'     text = 'UoM' )
  ( mdt = '01' fieldname = 'UOMDESC'   text = 'UoM Desc' )
  ( mdt = '01' fieldname = 'BRANDID'   text = 'Brand ID' )
  ( mdt = '01' fieldname = 'CATEGORY'  text = 'Category' )
  ( mdt = '01' fieldname = 'KONVBUTIR' text = 'Konv.Butir' )
  ( mdt = '01' fieldname = 'DIVISION'  text = 'Division' )
  ( mdt = '01' fieldname = 'PRINCIPLE' text = 'Principle' )
  ( mdt = '01' fieldname = 'GROUPIBP'  text = 'Group' )
  ( mdt = '01' fieldname = 'PRDGROUP'  text = 'Prd Group' )

  ( mdt = '07' fieldname = 'PRDID'     text = 'PrdID' )
  ( mdt = '07' fieldname = 'LOCID'     text = 'LocID' )
  ( mdt = '07' fieldname = 'SOURCEID'   text = 'Source ID' )
  ( mdt = '07' fieldname = 'YIELD'  text = 'Yield' )
  ( mdt = '07' fieldname = 'PRATIO' text = 'Production Ratio' )
  ( mdt = '07' fieldname = 'OUTCOEFF'  text = 'Output Product Coefficient' )
  ( mdt = '07' fieldname = 'PLEADTIME' text = 'Production Lead Time' )
  ( mdt = '07' fieldname = 'PROUNDVAL'  text = 'Production Rounding Value' )
  ( mdt = '07' fieldname = 'PSOURCETYPE'  text = 'Prod. Source Type' ) ).

    LOOP AT it_fieldcat ASSIGNING FIELD-SYMBOL(<fc>).

      " 1. header texts
      READ TABLE lt_text ASSIGNING FIELD-SYMBOL(<t>)
           WITH TABLE KEY mdt = gv_mdt fieldname = <fc>-fieldname.
      IF sy-subrc = 0.
        <fc>-coltext   = <t>-text.
        <fc>-scrtext_s = <t>-text.
        <fc>-scrtext_m = <t>-text.
        <fc>-scrtext_l = <t>-text.
        <fc>-reptext   = <t>-text.
      ENDIF.

      " 2. hidden / editable columns
      CASE <fc>-fieldname.
        WHEN 'MANDT' OR 'GENVALUE'.
          <fc>-no_out = abap_true.
        WHEN 'LOCATION'.
          <fc>-outputlen = 20.
          <fc>-edit      = abap_true.
        WHEN 'CUSTGROUP' OR 'CUSTDESC' .
          <fc>-outputlen = 40.
          <fc>-edit      = abap_true.
        WHEN 'PRDID'.
          <fc>-outputlen = 30.
          <fc>-edit      = abap_true.
        WHEN OTHERS.
          <fc>-edit = abap_true.
      ENDCASE.

      IF gv_mdt = '01' OR gv_mdt = '07' .
        <fc>-edit = abap_false.
      ENDIF.

    ENDLOOP.


  ENDMETHOD.

  METHOD mt_buildlayout.
*
    CLEAR : is_layout.
    is_layout-cwidth_opt  = 'X'.
    is_layout-zebra       = 'X'.

    CASE gv_mdt.
      WHEN '01'.
      WHEN '02'.
      WHEN '03'.
      WHEN OTHERS.
    ENDCASE.
  ENDMETHOD.

  METHOD mt_getdata.

    CLEAR : gt_mdtprod,gt_mdtcust,gt_mdtloc,gt_mdtcustsrc.

    CASE gv_mdt.
      WHEN '01'.
        SELECT * FROM (gc_tblmdtprod)
            INTO TABLE @gt_mdtprod.

      WHEN '02'.
        zcl_ihibp_amdp_001=>mt_generate_loc( EXPORTING
                                                iv_client = gv_mandt
                                             IMPORTING
                                                et_loc = gt_mdtloc ).
        MOVE-CORRESPONDING gt_mdtloc TO gt_finmdtloc.

      WHEN '03'.
        zcl_ihibp_amdp_001=>mt_generate_cust( EXPORTING
                                                  iv_client = gv_mandt
                                               IMPORTING
                                                  et_cust = gt_mdtcust ).
        MOVE-CORRESPONDING gt_mdtcust TO gt_finmdtcust.

      WHEN '04'.
        zcl_ihibp_amdp_001=>mt_generate_custsrc( EXPORTING
                                                     iv_client = gv_mandt
                                                  IMPORTING
                                                     et_custsrc = gt_mdtcustsrc ).
        MOVE-CORRESPONDING gt_mdtcustsrc TO gt_finmdtcustsrc.

      WHEN '05'.
        zcl_ihibp_amdp_001=>mt_generate_locprod( EXPORTING
                                                     iv_client = gv_mandt
                                                  IMPORTING
                                                     et_locprod = gt_mdtlocprod ).
        MOVE-CORRESPONDING gt_mdtlocprod TO gt_finmdtlocprod.


      WHEN '06'.
        zcl_ihibp_amdp_001=>mt_generate_locsrc( EXPORTING
                                                       iv_client = gv_mandt
                                                    IMPORTING
                                                       et_locsrc = gt_mdtlocsrc ).
        MOVE-CORRESPONDING gt_mdtlocsrc TO gt_finmdtlocsrc.

      WHEN '07'.
        SELECT
            mandt,
            prdid,
            locid,
            sourceid,
            yield,
            pratio,
            outcoeff,
            pleadtime,
            proundval,
            psourcetype
       FROM (gc_tblmdtprodsrch)
       INTO CORRESPONDING FIELDS OF TABLE @gt_mdtprodsrch.

      WHEN OTHERS.

    ENDCASE.

  ENDMETHOD.

  METHOD mt_get_errmsg.
    DATA lv_msg TYPE string.

    DATA(testerr) = iv_err.

    FIND PCRE '\[MSG\](.*)' IN iv_err
      SUBMATCHES lv_msg.

    IF sy-subrc <> 0.
      lv_msg = iv_err.   " pattern not found, show the original text
    ENDIF.

    rt_errmsg = lv_msg.

  ENDMETHOD.

  METHOD mt_savedata.
    DATA : ls_payload_loc     TYPE zihibps001,
           lt_payload_loc     TYPE STANDARD TABLE OF zihibps001,
           ls_payload_cust    TYPE zihibps002,
           lt_payload_cust    TYPE STANDARD TABLE OF zihibps002,
           ls_payload_custsrc TYPE zihibps003,
           lt_payload_custsrc TYPE STANDARD TABLE OF zihibps003,
           ls_payload_locprd  TYPE zihibps004,
           lt_payload_locprd  TYPE STANDARD TABLE OF zihibps004,
           lt_payload_locsrc  TYPE STANDARD TABLE OF zihibps005,

           lv_addstatus       TYPE int8,
           ls_listpk          TYPE zcl_ihibp_amdp_001=>ty_pkeytodel,
           lt_listpk          TYPE zcl_ihibp_amdp_001=>tt_pkeystodel,
           lv_delstatus       TYPE i,
           lv_message         TYPE string,
           lv_message2        TYPE string,
           lv_message3        TYPE string,
           lv_invalid         TYPE i.


    CLEAR : lv_addstatus.

    gr_alv->check_changed_data( ).

    TRY.
        CASE gv_mdt.
          WHEN '02'.
            LOOP AT gt_finmdtloc INTO DATA(ls_finmdtloc) WHERE genvalue <> 'X'.
              IF NOT line_exists( gt_mdtloc[ locid        = ls_finmdtloc-locid
                               location     = ls_finmdtloc-location
                               lociddisplay = ls_finmdtloc-lociddisplay
                               loctype      = ls_finmdtloc-loctype ] ).

                IF ( ls_finmdtloc-location = '' OR ls_finmdtloc-loctype = '' ).
                  lv_message2 = |LOCID : { ls_finmdtloc-locid }|.

                  MESSAGE i003(zih_001) WITH lv_message2 'Location or Loctype is not empty allowed'.
                  RETURN.
                ENDIF.

                DATA(lv_locidtype) = substring_after( val = ls_finmdtloc-locid sub = '-' ).
                DATA(lv_sequenceloc) = substring( val = ls_finmdtloc-location off = 0 len = 2 ).

                IF lv_locidtype = gc_loctype_dist.
                  lv_invalid = COND integer( WHEN lv_sequenceloc NE '01' THEN 1
                                             WHEN ( ls_finmdtloc-loctype = gc_loctype_mkt
                                                   OR ls_finmdtloc-loctype = gc_loctype_fac )
                                                   THEN 1 ).
                  lv_message2 = |Invalid setup for LOCID { ls_finmdtloc-locid } (contain '-DIST').|.
                  lv_message3 = |Use Location "01-{ ls_finmdtloc-locid }" & LOCTYPE "DIST".|.
                ELSEIF lv_locidtype = 'MKT'.
                  lv_invalid = COND integer( WHEN lv_sequenceloc NE '02' THEN 1
                                                 WHEN ( ls_finmdtloc-loctype = gc_loctype_dist
                                                       OR ls_finmdtloc-loctype = gc_loctype_fac )
                                                       THEN 1 ).
                  lv_message2 = |Invalid setup for LOCID { ls_finmdtloc-locid } (contain -'MKT').|.
                  lv_message3 = |Use Location "02-{ ls_finmdtloc-locid }" & LOCTYPE "MAKT".|.
                ELSEIF lv_locidtype = gc_loctype_fac.
                  lv_invalid = COND integer( WHEN lv_sequenceloc NE '03' THEN 1
                                                   WHEN ( ls_finmdtloc-loctype = gc_loctype_dist
                                                         OR ls_finmdtloc-loctype = gc_loctype_mkt )
                                                         THEN 1 ).
                  lv_message2 = |Invalid setup for LOCID { ls_finmdtloc-locid } (contain '-FAC').|.
                  lv_message3 = |Use Location "03-{ ls_finmdtloc-locid }" & LOCTYPE "FAC".|.
                ENDIF.

                IF lv_invalid <> 0.
                  MESSAGE i003(zih_001) WITH lv_message2 lv_message3.
                  RETURN.
                ENDIF.

                APPEND VALUE #( mandt        = gv_mandt
                                locid        = ls_finmdtloc-locid
                                location     = ls_finmdtloc-location
                                lociddisplay = ls_finmdtloc-lociddisplay
                                loctype      = ls_finmdtloc-loctype ) TO lt_payload_loc.
              ENDIF.
            ENDLOOP.

            SORT gt_mdtloc BY locid.
            SORT gt_finmdtloc BY locid.

*           Get delta row against main table
            LOOP AT gt_mdtloc INTO DATA(ls_mdloc).
              READ TABLE gt_finmdtloc INTO DATA(ls_findmdloc)
                  WITH KEY
                  locid = ls_mdloc-locid
                  BINARY SEARCH.
              IF sy-subrc <> 0.
                ls_listpk-locid = ls_mdloc-locid.
                APPEND ls_listpk TO lt_listpk.
              ENDIF.
              CLEAR : ls_listpk.
            ENDLOOP.

*           IF payload not initial (for new data) AND listpk (for change) not exists
            IF lt_payload_loc IS INITIAL AND lt_listpk IS INITIAL.
              MESSAGE 'No changes to save' TYPE 'S'.
              RETURN.
            ENDIF.

*           Delete Operation
            IF lt_listpk IS NOT INITIAL.
              zcl_ihibp_amdp_001=>mt_deletedata(
                EXPORTING iv_mandt     = gv_mandt
                          iv_cols      = 'LOCID'
                          it_keys      = lt_listpk
                          iv_tablename = gc_tblmdtloc
                IMPORTING ev_status    = lv_delstatus ).
            ENDIF.

*           Save Operation
            IF lt_payload_loc IS NOT INITIAL.
              zcl_ihibp_amdp_001=>mt_savedata_loc(
              EXPORTING it_payload = lt_payload_loc
              IMPORTING ev_status = lv_addstatus ).
            ENDIF.


          WHEN '03'.

            LOOP AT gt_finmdtcust INTO DATA(ls_finmdtcust) WHERE genvalue <> 'X'.
              IF NOT line_exists( gt_mdtcust[ custid        = ls_finmdtcust-custid
                               chnl     = ls_finmdtcust-chnl
                               subchnl = ls_finmdtcust-subchnl
                               custgroup      = ls_finmdtcust-custgroup
                               custdesc = ls_finmdtcust-custdesc
                               custregion = ls_finmdtcust-custregion
                               saleoff = ls_finmdtcust-saleoff ] ).


                IF ( ls_finmdtcust-custid = ''
                     OR ls_finmdtcust-chnl = ''
                     OR ls_finmdtcust-subchnl = ''
                     OR ls_finmdtcust-custgroup = ''
                     OR ls_finmdtcust-custdesc = ''
                     OR ls_finmdtcust-saleoff = ''
                     OR ls_finmdtcust-custregion = ''
                     ).
                  lv_message2 = |CUSTID : { ls_finmdtcust-custid }|.

                  MESSAGE i003(zih_001) WITH lv_message2 'Please check your fields' 'Because all fields is not empty allowed'.
                  RETURN.
                ENDIF.


                APPEND VALUE #( mandt        = gv_mandt
                                custid        = ls_finmdtcust-custid
                                chnl = ls_finmdtcust-chnl
                                custdesc = ls_finmdtcust-custdesc
                                custgroup = ls_finmdtcust-custgroup
                                custregion = ls_finmdtcust-custregion
                                subchnl = ls_finmdtcust-subchnl
                                saleoff = ls_finmdtcust-saleoff ) TO lt_payload_cust.
              ENDIF.
            ENDLOOP.

            SORT gt_mdtcust BY custid.
            SORT gt_finmdtcust BY custid.

*           Get delta row against main table
            LOOP AT gt_mdtcust INTO DATA(ls_mdcust).
              READ TABLE gt_finmdtcust INTO DATA(ls_findmdcust) WITH KEY custid = ls_mdcust-custid
                                                               BINARY SEARCH.
              IF sy-subrc <> 0.
                ls_listpk-custid = ls_mdcust-custid.
                APPEND ls_listpk TO lt_listpk.
              ENDIF.
              CLEAR : ls_listpk.
            ENDLOOP.

*           IF payload not initial (for new data) AND listpk (for change) not exists
            IF lt_payload_cust IS INITIAL AND lt_listpk IS INITIAL.
              MESSAGE 'No changes to save' TYPE 'S'.
              RETURN.
            ENDIF.

*           Delete Operation
            IF lt_listpk IS NOT INITIAL.
              zcl_ihibp_amdp_001=>mt_deletedata(
                EXPORTING iv_mandt     = gv_mandt
                          iv_cols      = 'CUSTID'
                          it_keys      = lt_listpk
                          iv_tablename = gc_tblmdtcust
                IMPORTING ev_status    = lv_delstatus ).
            ENDIF.

*           Save Operation
            IF lt_payload_cust IS NOT INITIAL.
              zcl_ihibp_amdp_001=>mt_savedata_cust(
              EXPORTING it_payload = lt_payload_cust
              IMPORTING ev_status = lv_addstatus ).
            ENDIF.

          WHEN '04'.
            LOOP AT gt_finmdtcustsrc INTO DATA(ls_finmdtcustsrc) WHERE genvalue <> 'X'.
              IF NOT line_exists( gt_mdtcustsrc[
                               custid       = ls_finmdtcustsrc-custid
                               locid        = ls_finmdtcustsrc-locid
                               prdid        = ls_finmdtcustsrc-prdid
                               cratio       = ls_finmdtcustsrc-cratio
                               cleadtime    = ls_finmdtcustsrc-cleadtime ] ).


                IF ( ls_finmdtcustsrc-custid = ''
                     OR ls_finmdtcustsrc-locid = ''
                     OR ls_finmdtcustsrc-prdid = ''
                     ).
                  lv_message2 = |CUSTID : { ls_finmdtcustsrc-custid } LOCID : { ls_finmdtcustsrc-locid } PRDID : { ls_finmdtcustsrc-prdid } |.

                  MESSAGE i003(zih_001) WITH lv_message2 'Please check your fields' 'Because all fields is not empty allowed'.
                  RETURN.
                ENDIF.


                APPEND VALUE #( mandt       = gv_mandt
                                custid      = ls_finmdtcustsrc-custid
                                locid       = ls_finmdtcustsrc-locid
                               prdid        = ls_finmdtcustsrc-prdid
                               cratio       = ls_finmdtcustsrc-cratio
                               cleadtime    = ls_finmdtcustsrc-cleadtime
                                ) TO lt_payload_custsrc.
              ENDIF.
            ENDLOOP.

            SORT gt_mdtcustsrc BY custid locid prdid.
            SORT gt_finmdtcustsrc BY custid locid prdid.

*           Get delta row against main table
            LOOP AT gt_mdtcustsrc INTO DATA(ls_mdcustsrc).
              READ TABLE gt_finmdtcustsrc INTO DATA(ls_findmdcustsrc)
                    WITH KEY
                        custid = ls_mdcustsrc-custid
                        locid = ls_mdcustsrc-locid
                        prdid = ls_mdcustsrc-prdid
                        BINARY SEARCH.

              IF sy-subrc <> 0.
                ls_listpk-custid = ls_mdcustsrc-custid.
                ls_listpk-locid = ls_mdcustsrc-locid.
                ls_listpk-prdid = ls_mdcustsrc-prdid.
                APPEND ls_listpk TO lt_listpk.
              ENDIF.
              CLEAR : ls_listpk.
            ENDLOOP.

*           IF payload not initial (for new data) AND listpk (for change) not exists
            IF lt_payload_custsrc IS INITIAL AND lt_listpk IS INITIAL.
              MESSAGE 'No changes to save' TYPE 'S'.
              RETURN.
            ENDIF.

*           Delete Operation
            IF lt_listpk IS NOT INITIAL.
              zcl_ihibp_amdp_001=>mt_deletedata(
                EXPORTING iv_mandt     = gv_mandt
                          iv_cols      = 'CUSTID,LOCID,PRDID'
                          it_keys      = lt_listpk
                          iv_tablename = gc_tblmdtcustsrc
                IMPORTING ev_status    = lv_delstatus ).
            ENDIF.

*           Save Operation
            IF lt_payload_custsrc IS NOT INITIAL.
              zcl_ihibp_amdp_001=>mt_savedata_custsrc(
              EXPORTING it_payload = lt_payload_custsrc
              IMPORTING ev_status = lv_addstatus ).
            ENDIF.

          WHEN '05'.

            LOOP AT gt_finmdtlocprod INTO DATA(ls_finmdtlocprod) WHERE genvalue <> 'X'.
              IF NOT line_exists( gt_mdtlocprod[
                               locid        = ls_finmdtlocprod-locid
                               prdid        = ls_finmdtlocprod-prdid
                               genrouval = ls_finmdtlocprod-genrouval
                               konvbutir = ls_finmdtlocprod-konvbutir
                               lotsize = ls_finmdtlocprod-lotsize
                               subnetworkid = ls_finmdtlocprod-subnetworkid
                               tstockratio = ls_finmdtlocprod-tstockratio
                               numofperiod = ls_finmdtlocprod-numofperiod
                               yield = ls_finmdtlocprod-yield
                               beskz = ls_finmdtlocprod-beskz ] ).

                IF ( ls_finmdtlocprod-locid = ''
                     OR ls_finmdtlocprod-prdid = ''
                     ).
                  lv_message2 = |LOCID : { ls_finmdtlocprod-locid } PRDID : { ls_finmdtlocprod-prdid } |.

                  MESSAGE i003(zih_001) WITH lv_message2 'Please check your fields' 'Because all fields is not empty allowed'.
                  RETURN.
                ENDIF.


                APPEND VALUE #( mandt           = gv_mandt
                                locid           = ls_finmdtlocprod-locid
                                prdid           = ls_finmdtlocprod-prdid
                                genrouval       = ls_finmdtlocprod-genrouval
                                konvbutir       = ls_finmdtlocprod-konvbutir
                                lotsize         = ls_finmdtlocprod-lotsize
                                subnetworkid    = ls_finmdtlocprod-subnetworkid
                               tstockratio      = ls_finmdtlocprod-tstockratio
                               numofperiod      = ls_finmdtlocprod-numofperiod
                               yield            = ls_finmdtlocprod-yield
                               beskz            = ls_finmdtlocprod-beskz
                                ) TO lt_payload_locprd.
              ENDIF.
            ENDLOOP.

            SORT gt_mdtlocprod BY locid prdid.
            SORT gt_finmdtlocprod BY locid prdid.

*           Get delta row against main table
            LOOP AT gt_mdtlocprod INTO DATA(ls_mdtlocprod).
              READ TABLE gt_finmdtlocprod INTO DATA(ls_findmdtlocprod)
                    WITH KEY
                        locid = ls_mdtlocprod-locid
                        prdid = ls_mdtlocprod-prdid
                        BINARY SEARCH.

              IF sy-subrc <> 0.
                ls_listpk-locid = ls_mdtlocprod-locid.
                ls_listpk-prdid = ls_mdtlocprod-prdid.
                APPEND ls_listpk TO lt_listpk.
              ENDIF.
              CLEAR : ls_listpk.
            ENDLOOP.

*           IF payload not initial (for new data) AND listpk (for change) not exists
            IF lt_payload_locprd IS INITIAL AND lt_listpk IS INITIAL.
              MESSAGE 'No changes to save' TYPE 'S'.
              RETURN.
            ENDIF.

*           Delete Operation
            IF lt_listpk IS NOT INITIAL.
              zcl_ihibp_amdp_001=>mt_deletedata(
                EXPORTING iv_mandt     = gv_mandt
                          iv_cols      = 'LOCID,PRDID'
                          it_keys      = lt_listpk
                          iv_tablename = gc_tblmdtlocprod
                IMPORTING ev_status    = lv_delstatus ).
            ENDIF.

*           Save Operation
            IF lt_payload_locprd IS NOT INITIAL.
              zcl_ihibp_amdp_001=>mt_savedata_locprod(
              EXPORTING it_payload = lt_payload_locprd
              IMPORTING ev_status = lv_addstatus ).
            ENDIF.

          WHEN '06'.
            LOOP AT gt_finmdtlocsrc INTO DATA(ls_finmdtlocsrc) WHERE genvalue <> 'X'.
              IF NOT line_exists( gt_mdtlocsrc[
                               locid        = ls_finmdtlocsrc-locid
                               prdid        = ls_finmdtlocsrc-prdid
                               locfr = ls_finmdtlocsrc-locfr
                               tratio = ls_finmdtlocsrc-tratio
                               tleadtime = ls_finmdtlocsrc-tleadtime
                               trounding = ls_finmdtlocsrc-trounding
                               ratiots = ls_finmdtlocsrc-ratiots ] ).

                IF ( ls_finmdtlocsrc-locid = ''
                     OR ls_finmdtlocsrc-prdid = ''
                     OR ls_finmdtlocsrc-locfr = ''
                     ).
                  lv_message2 = |LOCID : { ls_finmdtlocsrc-locid } PRDID : { ls_finmdtlocsrc-prdid } LOCFR : { ls_finmdtlocsrc-locfr }  |.

                  MESSAGE i003(zih_001) WITH lv_message2 'Please check your fields' 'Because all fields is not empty allowed'.
                  RETURN.
                ENDIF.


                APPEND VALUE #( mandt           = gv_mandt
                                locid        = ls_finmdtlocsrc-locid
                               prdid        = ls_finmdtlocsrc-prdid
                               locfr = ls_finmdtlocsrc-locfr
                               tratio = ls_finmdtlocsrc-tratio
                               tleadtime = ls_finmdtlocsrc-tleadtime
                               trounding = ls_finmdtlocsrc-trounding
                               ratiots = ls_finmdtlocsrc-ratiots
                                ) TO lt_payload_locsrc.
              ENDIF.
            ENDLOOP.

            SORT gt_mdtlocsrc BY locid prdid locfr.
            SORT gt_finmdtlocsrc BY locid prdid locfr.

*           Get delta row against main table
            LOOP AT gt_mdtlocsrc INTO DATA(ls_mdtlocsrc).
              READ TABLE gt_finmdtlocsrc INTO DATA(ls_findmdtlocsrc)
                    WITH KEY
                        locid = ls_mdtlocsrc-locid
                        prdid = ls_mdtlocsrc-prdid
                        locfr = ls_mdtlocsrc-locfr
                        BINARY SEARCH.

              IF sy-subrc <> 0.
                ls_listpk-locid = ls_mdtlocsrc-locid.
                ls_listpk-prdid = ls_mdtlocsrc-prdid.
                ls_listpk-locfr = ls_mdtlocsrc-locfr.
                APPEND ls_listpk TO lt_listpk.
              ENDIF.
              CLEAR : ls_listpk.
            ENDLOOP.

*           IF payload not initial (for new data) AND listpk (for change) not exists
            IF lt_payload_locsrc IS INITIAL AND lt_listpk IS INITIAL.
              MESSAGE 'No changes to save' TYPE 'S'.
              RETURN.
            ENDIF.

*           Delete Operation
            IF lt_listpk IS NOT INITIAL.
              zcl_ihibp_amdp_001=>mt_deletedata(
                EXPORTING iv_mandt     = gv_mandt
                          iv_cols      = 'LOCID,PRDID,LOCFR'
                          it_keys      = lt_listpk
                          iv_tablename = gc_tblmdtlocsrc
                IMPORTING ev_status    = lv_delstatus ).
            ENDIF.

*           Save Operation
            IF lt_payload_locsrc IS NOT INITIAL.
              zcl_ihibp_amdp_001=>mt_savedata_locsrc(
              EXPORTING it_payload = lt_payload_locsrc
              IMPORTING ev_status = lv_addstatus ).
            ENDIF.

          WHEN OTHERS.
            RETURN.
        ENDCASE.


        IF lv_addstatus = 200.
          lv_message = 'Rows successfully Inserted'.
        ELSEIF lv_delstatus = 200.
          lv_message = 'Rows successfully deleted'.
        ENDIF.

        IF lv_addstatus = 200 OR lv_delstatus = 200.
          COMMIT WORK AND WAIT.
          me->mt_getdata(  ).
          DATA(ls_stable) = VALUE lvc_s_stbl( row = abap_false col = abap_false ).

          gr_alv->refresh_table_display(
            EXPORTING
              is_stable = ls_stable
            EXCEPTIONS
              finished  = 1
              OTHERS    = 2 ).

          MESSAGE lv_message TYPE 'S'.
        ENDIF.

      CATCH cx_amdp_execution_failed INTO DATA(lx_amdp).
        ROLLBACK WORK.
        DATA(lv_error) = me->mt_get_errmsg( iv_err = lx_amdp->sql_message ).
        MESSAGE lv_message TYPE 'S' DISPLAY LIKE 'E'.
    ENDTRY.

  ENDMETHOD.

  METHOD mt_set_row_styles.
    FIELD-SYMBOLS: <gen>   TYPE any,
                   <style> TYPE lvc_t_styl.

    IF gv_mdt = '01'.
      RETURN.
    ENDIF.

    LOOP AT ct_data ASSIGNING FIELD-SYMBOL(<row>).

      ASSIGN COMPONENT 'GENVALUE' OF STRUCTURE <row> TO <gen>.
      IF sy-subrc <> 0. CONTINUE. ENDIF.
      ASSIGN COMPONENT gc_stylefield OF STRUCTURE <row> TO <style>.
      IF sy-subrc <> 0. CONTINUE. ENDIF.

      CLEAR <style>.
      IF <gen> = 'X'.
        <style> = VALUE lvc_t_styl(
          FOR fc IN it_fieldcat WHERE ( edit = abap_true )
          ( fieldname = fc-fieldname
            style     = cl_gui_alv_grid=>mc_style_disabled ) ).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
