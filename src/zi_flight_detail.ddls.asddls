@AbapCatalog.sqlViewName: 'ZI_FLIGHT_D_V'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'RAP - Voos'
@Metadata.ignorePropagatedAnnotations: true
define view ZI_FLIGHT_DETAIL
  as select from ZI_FLIGHT
  association [1..1] to /DMO/I_Carrier as _Carrier on $projection.CarrierId = _Carrier.AirlineID
  association [1..1] to /DMO/I_Connection as _Connection on $projection.ConnectionId = _Connection.ConnectionID
                                                         and $projection.CarrierId = _Connection.AirlineID
{
  key CarrierId,
  key ConnectionId,
  key FlightDate,
      @Semantics.amount.currencyCode: 'CurrencyCode'
      Price,
      @Semantics.currencyCode: true
      CurrencyCode,
      PlaneTypeId,
      SeatsMax,
      SeatsOccupied,

      case when SeatsMax < 260 then 'Small'
      else 'Big' end as SizeFlight,
      
      @ObjectModel.virtualElement: true
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_RAP001'
      cast('' as langt) as DayOfWeek,
      
      _Carrier,
      _Connection,
      _Currency
}
where FlightDate <= $session.system_date
