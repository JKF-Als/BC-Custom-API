// NEU-JKF Indkøb: vareposter (kun læs). Forbrug og årskøb.
// Brug altid et filter:  $filter=postingDate ge 2025-12-01 and entryType eq 'Consumption'
page 50293 "JKF Indkob Item Ledger API"
{
    PageType = API;
    Caption = 'JKF Indkob Item Ledger API';
    APIPublisher = 'jkf';
    APIGroup = 'indkob';
    APIVersion = 'v1.0';
    EntityName = 'itemLedgerEntry';
    EntitySetName = 'itemLedgerEntries';
    SourceTable = "Item Ledger Entry";
    ODataKeyFields = SystemId;
    DataAccessIntent = ReadOnly;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Entries)
            {
                field(id; Rec.SystemId) { }
                field(entryNo; Rec."Entry No.") { }
                field(itemNo; Rec."Item No.") { }
                field(postingDate; Rec."Posting Date") { }
                field(entryType; Rec."Entry Type") { }
                field(documentType; Rec."Document Type") { }
                field(documentNo; Rec."Document No.") { }
                field(sourceType; Rec."Source Type") { }
                field(sourceNo; Rec."Source No.") { }                         // Kreditor ved køb
                field(orderType; Rec."Order Type") { }
                field(orderNo; Rec."Order No.") { }
                field(locationCode; Rec."Location Code") { }
                field(quantity; Rec.Quantity) { }
                field(invoicedQuantity; Rec."Invoiced Quantity") { }
                field(unitOfMeasureCode; Rec."Unit of Measure Code") { }
            }
        }
    }
}
