namespace JKF.CustomerPortal;

using Microsoft.Sales.History;

// Customer portal (myJKF): lines of posted sales shipments.
// Read-only. The OCT filters on documentNumber (the shipment number) or orderNumber.
page 50333 "JKF Portal Shipment Lines"
{
    PageType = API;
    APIPublisher = 'jkf';
    APIGroup = 'portal';
    APIVersion = 'v1.0';
    EntityName = 'portalShipmentLine';
    EntitySetName = 'portalShipmentLines';
    SourceTable = "Sales Shipment Line";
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
                field(documentNumber; Rec."Document No.") { }
                field(lineNumber; Rec."Line No.") { }
                field(orderNumber; Rec."Order No.") { }
                field(orderLineNumber; Rec."Order Line No.") { }
                field(customerNumber; Rec."Sell-to Customer No.") { }
                field(lineType; Rec.Type) { }
                field(itemNumber; Rec."No.") { }
                field(description; Rec.Description) { }
                field(quantity; Rec.Quantity) { }
                field(unitOfMeasureCode; Rec."Unit of Measure Code") { }
            }
        }
    }
}
