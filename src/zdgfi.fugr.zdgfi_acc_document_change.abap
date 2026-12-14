FUNCTION zdgfi_acc_document_change.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     REFERENCE(BELNR) TYPE  BELNR_D
*"     REFERENCE(BUKRS) TYPE  BUKRS
*"     REFERENCE(GJAHR) TYPE  GJAHR
*"     REFERENCE(MODE) TYPE  CHAR1 DEFAULT 'N'
*"     REFERENCE(XBLNR) TYPE  XBLNR1 OPTIONAL
*"     REFERENCE(TCODE) TYPE  SYTCODE
*"  TABLES
*"      RETURN STRUCTURE  BDCMSGCOLL
*"----------------------------------------------------------------------

* Build BDC table
  REFRESH gt_bdcdata.

* Default Mode
  CLEAR gv_mode.
  IF mode IS INITIAL.
    gv_mode = 'N'.
  ELSE.
    gv_mode = mode.
  ENDIF.

  CASE tcode.
    WHEN 'FB02'.

* Initial screen: Enter BELNR, BUKRS, GJAHR
      PERFORM f_bdc_dynpro      USING 'SAPMF05L'
                                      '0100'.
      PERFORM f_bdc_field       USING 'BDC_OKCODE'
                                      '/00'.
      PERFORM f_bdc_field       USING 'RF05L-BELNR'
                                      belnr.
      PERFORM f_bdc_field       USING 'RF05L-BUKRS'
                                      bukrs.
      PERFORM f_bdc_field       USING 'RF05L-GJAHR'
                                      gjahr.

      CASE bukrs.
        WHEN '8050' OR '8800' OR '8020' OR '8070' OR '8190'.
* Click Header
          PERFORM f_bdc_dynpro      USING 'SAPMF05L'
                                          '0700'.
          PERFORM f_bdc_field       USING 'BDC_OKCODE'
                                          '=VK'.

* Maintain Ref Doc
          PERFORM f_bdc_dynpro      USING 'SAPMF05L'
                                          '1710'.
          PERFORM f_bdc_field       USING 'BDC_OKCODE'
                                          '=ENTR'.
          PERFORM f_bdc_field       USING 'BKPF-XBLNR'
                                          xblnr.

* Maintain Ref Doc
          PERFORM f_bdc_dynpro      USING 'SAPMF05L'
                                          '0700'.
          PERFORM f_bdc_field       USING 'BDC_OKCODE'
                                          '=AE'.
        WHEN '8230' OR '8040'.
* Click Header
          PERFORM f_bdc_dynpro      USING 'SAPMF05A'
                                          '1200'.
          PERFORM f_bdc_field       USING 'BDC_OKCODE'
                                          '/EBV2'.

* Maintain Ref Doc
          PERFORM f_bdc_dynpro      USING 'SAPMF05A'
                                          '1200'.
          PERFORM f_bdc_field       USING 'BDC_OKCODE'
                                          '=BP'.
          PERFORM f_bdc_field       USING 'INVFO-XBLNR'
                                          xblnr.
      ENDCASE.

* Call transaction
      CALL TRANSACTION 'FB02' USING gt_bdcdata
                               MODE gv_mode
                             UPDATE 'S'
                      MESSAGES INTO gt_messtab.

    WHEN 'FB09'.

      IF bukrs = '8020' OR bukrs = '8070'.

* Initial screen: Enter BELNR, BUKRS, GJAHR
        PERFORM f_bdc_dynpro      USING 'SAPMF05L'     '0102'.
        PERFORM f_bdc_field       USING 'BDC_OKCODE'   '/00'.
        PERFORM f_bdc_field       USING 'RF05L-BELNR'  belnr.
        PERFORM f_bdc_field       USING 'RF05L-BUKRS'  bukrs.
        PERFORM f_bdc_field       USING 'RF05L-GJAHR'  gjahr.
        PERFORM f_bdc_field       USING 'RF05L-BUZEI'  '000'.
        PERFORM f_bdc_field       USING 'RF05L-XKDEB'  'X'.

* Maintain Ref Doc
        PERFORM f_bdc_dynpro      USING 'SAPMF05L'     '0301'.
        PERFORM f_bdc_field       USING 'BDC_OKCODE'   '=AE'.
        PERFORM f_bdc_field       USING 'BSEG-ZUONR'   xblnr.

* Call transaction
        CALL TRANSACTION 'FB09' USING gt_bdcdata
                                 MODE gv_mode
                               UPDATE 'S'
                        MESSAGES INTO gt_messtab.

      ENDIF.
  ENDCASE.

  CLEAR return[].
  return[] = gt_messtab[].

ENDFUNCTION.
