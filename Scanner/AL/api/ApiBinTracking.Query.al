/// <summary>
/// Serie- og lotnumre pr. placering (sum af lagerposter, kun numre med beholdning).
/// Bruges af "Uplanlagt flyt" til at vise/validere serienumre på fra-placeringen.
/// Fx: binTrackings?$filter=locationCode eq 'JKF' and binCode eq '10-02-222-B1' and itemNumber eq '1596-421975'
/// </summary>
query 50340 "JKF API Bin Tracking"
{
    QueryType = API;
    APIPublisher = 'jkf';
    APIGroup = 'scanner';
    APIVersion = 'v1.0';
    EntityName = 'binTracking';
    EntitySetName = 'binTrackings';
    Caption = 'Serie-/lotnumre på placering';
    DataAccessIntent = ReadOnly;

    elements
    {
        dataitem(WhseEntry; "Warehouse Entry")
        {
            column(locationCode; "Location Code") { }
            column(binCode; "Bin Code") { }
            column(itemNumber; "Item No.") { }
            column(variantCode; "Variant Code") { }
            column(unitOfMeasureCode; "Unit of Measure Code") { }
            column(serialNumber; "Serial No.") { }
            column(lotNumber; "Lot No.") { }
            column(quantityBase; "Qty. (Base)")
            {
                Method = Sum;
                ColumnFilter = quantityBase = filter(<> 0);
            }
        }
    }
}
