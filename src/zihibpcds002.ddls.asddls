@AbapCatalog.sqlViewName: 'ZIHIBPCDS002V'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS View IBP Production Source Header'
@Metadata.ignorePropagatedAnnotations: true
define view ZIHIBPCDS002
  as select from    mara        as mat
    join            marc        as matplant  on matplant.matnr = mat.matnr
    left outer join t001w       as plantmstr on plantmstr.werks = matplant.werks
    left outer join adrc        as addr      on addr.addrnumber = plantmstr.adrnr
    left outer join zdgppedt006 as yieldt    on  yieldt.matnr = matplant.matnr
                                             and yieldt.werks = matplant.werks
{
  key $session.client                                       as mandt,
      cast( mat.matnr as abap.char(40) )                    as prdid,
      cast( addr.floor as abap.char(20) )                   as locid,
      cast( concat(concat(mat.matnr,'_'),addr.floor)
            as abap.char(66) )                              as sourceid,
      cast( division(yieldt.yield,100,2) as abap.dec(5,2) ) as yield,
      cast( 1 as abap.dec(18,6) )                           as pratio,
      cast( 1 as abap.dec(18,6) )                           as outcoeff,
      cast( 0 as abap.dec(18,6) )                           as pleadtime,
      case matplant.beskz
        when 'E' then cast( matplant.bstfe * division(yieldt.yield,100,2) as abap.dec(18,6) )
        else cast( 0 as abap.dec(18,6) )
      end                                                   as proundval,
      cast( 'P' as abap.char(1) )                           as psourcetype
}
where
      mat.mstae      = ''
  and mat.mtart      = 'ZPHA'
  and matplant.beskz = 'E'
