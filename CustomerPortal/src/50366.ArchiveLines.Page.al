namespace JKF.CustomerPortal;

using Microsoft.Sales.Archive;

// Customer portal (myJKF): lines of archived sales quotes and sales orders.
// Needed for delivered orders, because BC deletes the open order lines.
// The OCT filters on documentNumber and versionNumber (the highest version).
page 50366 "JKF Portal Archive Lines"
{
    PageType = API;
    APIPublisher = 'jkf';
    APIGroup = 'portal';
    APIVersion = 'v1.0';
    EntityName = 'portalArchiveLine';
    EntitySetName = 'portalArchiveLines';
    SourceTable = "Sales Line Archive";
    SourceTableView = where("Document Type" = filter(Quote | Order));
    ODataKeyFields = SystemId;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Editable = false;
    Extensible = false;
    DataAccessIntent = ReadOnly;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(id; Rec.SystemId) { }
                field(documentType; Rec."Document Type") { }
                field(documentNumber; Rec."Document No.") { }
                field(versionNumber; Rec."Version No.") { }
                field(occurrenceNumber; Rec."Doc. No. Occurrence") { }
                field(lineNumber; Rec."Line No.") { }
                field(customerNumber; Rec."Sell-to Customer No.") { }
                field(lineType; Rec.Type) { }
                field(itemNumber; Rec."No.") { }
                field(description; Rec.Description) { }
                field(description2; Rec."Description 2") { }
                field(quantity; Rec.Quantity) { }
                field(unitOfMeasureCode; Rec."Unit of Measure Code") { }
                field(quantityShipped; Rec."Quantity Shipped") { }
                field(quantityInvoiced; Rec."Quantity Invoiced") { }
                field(lineAmount; Rec."Line Amount") { }
            }
        }
    }
}
