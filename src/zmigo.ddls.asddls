@EndUserText.label: 'MIGO'
define root custom entity ZMIGO
{
  key DocumentNumber  : char10;
      Material        : char18;
      Plant           : char4;
      StorageLocation : char4;
      MovementType    : char3;
      Quantity        : abap.dec(13,3);
      UnitOfMeasure   : char3;
}
