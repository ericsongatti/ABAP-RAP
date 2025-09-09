@AbapCatalog.sqlViewAppendName: 'ZRAPV001EXT'
@EndUserText.label: 'Extensão CDS'
extend view ZI_RAP001 with zi_rap001_ext
{
    zrapt001.zstatus
}
