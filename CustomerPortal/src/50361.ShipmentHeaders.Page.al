namespace JKF.CustomerPortal;

using Microsoft.Inventory.Ledger;
using Microsoft.Sales.History;

// Customer portal (myJKF): posted sales shipments (delivery notes).
// Read-only. The OCT filters on orderNumber or customerNumber.
// A posted shipment never changes, so the OCT fetches each one only once.
page 50361 "JKF Portal Shipment Headers"
{
    PageType = API;
    APIPublisher = 'jkf';
    APIGroup = 'portal';
    APIVersion = 'v1.0';
    EntityName = 'portalShipmentHeader';
    EntitySetName = 'portalShipmentHeaders';
    SourceTable = "Sales Shipment Header";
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
                field(number; Rec."No.") { }
                field(orderNumber; Rec."Order No.") { }
                field(customerNumber; Rec."Sell-to Customer No.") { }
                field(yourReference; Rec."Your Reference") { }
                field(externalDocumentNumber; Rec."External Document No.") { }
                field(postingDate; Rec."Posting Date") { }
                field(shipmentDate; Rec."Shipment Date") { }
                field(shippingAgentCode; Rec."Shipping Agent Code") { }
                field(packageTrackingNumber; Rec."Package Tracking No.") { }
                field(shipToName; Rec."Ship-to Name") { }
                field(shipToCity; Rec."Ship-to City") { }
                field(shipToCountryCode; Rec."Ship-to Country/Region Code") { }
                // True when the shipment has items with serial numbers. Only then does report 60003
                // "Spare Part List_EVAS" have content, so only then does the OCT offer a spare parts list.
                field(hasSparePartList; HasSparePartList) { }
            }
        }
    }

    var
        HasSparePartList: Boolean;

    // Uses the same filter as the "Item Ledger Entry" data item of report 60003.
    trigger OnAfterGetRecord()
    var
        ItemLedgerEntry: Record "Item Ledger Entry";
    begin
        ItemLedgerEntry.SetCurrentKey("Document No.", "Document Type", "Document Line No.");
        ItemLedgerEntry.SetRange("Document No.", Rec."No.");
        ItemLedgerEntry.SetRange("Document Type", ItemLedgerEntry."Document Type"::"Sales Shipment");
        ItemLedgerEntry.SetRange("Entry Type", ItemLedgerEntry."Entry Type"::Sale);
        ItemLedgerEntry.SetFilter("Serial No.", '<>%1', '');
        HasSparePartList := not ItemLedgerEntry.IsEmpty();
    end;
}
