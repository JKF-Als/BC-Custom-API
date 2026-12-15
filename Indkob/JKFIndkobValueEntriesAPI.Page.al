// NEU-JKF Indkøb: værdiposter (kun læs). Købsbeløb og kostværdi pr. vare.
// Brug altid et filter:  $filter=postingDate ge 2025-12-01 and itemLedgerEntryType eq 'Purchase'
page 50294 "JKF Indkob Value Entries API"
{
    PageType = API;
    Caption = 'JKF Indkob Value Entries API';
    APIPublisher = 'jkf';
    APIGroup = 'indkob';
    APIVersion = 'v1.0';
    EntityName = 'valueEntry';
    EntitySetName = 'valueEntries';
    SourceTable = "Value Entry";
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
                field(itemLedgerEntryType; Rec."Item Ledger Entry Type") { }
                field(itemLedgerEntryNo; Rec."Item Ledger Entry No.") { }
                field(entryType; Rec."Entry Type") { }
                field(documentType; Rec."Document Type") { }
                field(documentNo; Rec."Document No.") { }
                field(sourceNo; Rec."Source No.") { }
                field(locationCode; Rec."Location Code") { }
                field(invoicedQuantity; Rec."Invoiced Quantity") { }
                field(itemLedgerEntryQuantity; Rec."Item Ledger Entry Quantity") { }
                field(costAmountActual; Rec."Cost Amount (Actual)") { }
                field(purchaseAmountActual; Rec."Purchase Amount (Actual)") { }
                field(costPerUnit; Rec."Cost per Unit") { }
            }
        }
    }
}
