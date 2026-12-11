@AbapCatalog.sqlViewName: 'ZIHIBPCDS001V'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Test - CDS View IBP PRD MDT'
@Metadata.ignorePropagatedAnnotations: true
define view ZIHIBPCDS001
  as select distinct from marc as matplant
    left outer join       mara as mat      on mat.matnr = matplant.matnr
    left outer join       marm as uombutir on uombutir.matnr   = matplant.matnr
                                           and(
                                             uombutir.meinh    = 'KAP'
                                             or uombutir.meinh = 'TAB'
                                           )
    inner join            makt as matdesc  on  matplant.matnr = matdesc.matnr
                                           and matdesc.spras  = 'E'
{
  key matplant.matnr               as prdid,
      matdesc.maktx                as prddesc,
      'EA'                         as uomid,
      'EACH'                       as uomdesc,
      substring( mat.prdha, 1, 3 ) as brandid,
      substring( mat.prdha, 4, 4 ) as category,
      uombutir.umren               as konvButir,
      mat.mtart                    as mattype,
      substring( mat.extwg, 1, 3 ) as division,
      substring( mat.extwg, 4, 2 ) as principle,
      substring( mat.extwg, 6, 4 ) as groupibp,
      substring( mat.prdha, 8, 4 ) as prdgroup
}
where
      mat.mstae = ''
  and mat.mtart = 'ZPHA'
