namespace JKF.CustomerPortal;

using Microsoft.Sales.Document;

// Customer portal (myJKF): lines of open sales quotes and sales orders.
// Read-only. The OCT filters on documentNumber.
// quantityShipped and quantityInvoiced drive the progress bar in the portal.
page 50359 "JKF Portal Sales Lines"
{
    PageType = API;
    APIPublisher = 'jkf';
    APIGroup = 'portal';
    APIVersion = 'v1.0';
    EntityName = 'portalSalesLine';
    EntitySetName = 'portalSalesLines';
    SourceTable = "Sales Line";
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
                field(lastModifiedAt; Rec.SystemModifiedAt) { }
                field(documentType; Rec."Document Type") { }
                field(documentNumber; Rec."Document No.") { }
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
                field(outstandingQuantity; Rec."Outstanding Quantity") { }
                field(shipmentDate; Rec."Shipment Date") { }
                field(lineAmount; Rec."Line Amount") { }
            }
        }
    }
}
