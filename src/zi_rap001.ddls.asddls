@AbapCatalog.sqlViewName: 'ZRAPV001'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'RAP'
@Metadata.ignorePropagatedAnnotations: true
define view ZI_RAP001 as select from zrapt001
{
    carrier_id as CarrierId
}
