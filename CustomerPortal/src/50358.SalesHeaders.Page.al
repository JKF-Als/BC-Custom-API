namespace JKF.CustomerPortal;

using Microsoft.Sales.Document;

// Customer portal (myJKF): open sales quotes and sales orders.
// Read-only. The Online Configuration Tool (OCT) filters on customerNumber
// and caches the result, so BC is asked once per document.
// Use lastModifiedAt in a $filter to fetch only documents changed since the last sync.
page 50358 "JKF Portal Sales Headers"
{
    PageType = API;
    APIPublisher = 'jkf';
    APIGroup = 'portal';
    APIVersion = 'v1.0';
    EntityName = 'portalSalesHeader';
    EntitySetName = 'portalSalesHeaders';
    SourceTable = "Sales Header";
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
                field(number; Rec."No.") { }
                field(customerNumber; Rec."Sell-to Customer No.") { }
                field(customerName; Rec."Sell-to Customer Name") { }
                field(yourReference; Rec."Your Reference") { }
                field(externalDocumentNumber; Rec."External Document No.") { }
                // Links an order back to the quote it was made from.
                field(quoteNumber; Rec."Quote No.") { }
                field(orderDate; Rec."Order Date") { }
                field(documentDate; Rec."Document Date") { }
                field(quoteValidUntil; Rec."Quote Valid Until Date") { }
                field(requestedDeliveryDate; Rec."Requested Delivery Date") { }
                field(promisedDeliveryDate; Rec."Promised Delivery Date") { }
                field(shipmentDate; Rec."Shipment Date") { }
                field(status; Rec.Status) { }
                field(completelyShipped; Rec."Completely Shipped") { }
                field(currencyCode; Rec."Currency Code") { }
                field(amount; Rec.Amount) { }
                field(amountIncludingVat; Rec."Amount Including VAT") { }
                field(shipToName; Rec."Ship-to Name") { }
                field(shipToCity; Rec."Ship-to City") { }
                field(shipToCountryCode; Rec."Ship-to Country/Region Code") { }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        // Amounts are FlowFields. Calculate them so the API returns real values.
        Rec.CalcFields(Amount, "Amount Including VAT", "Completely Shipped");
    end;
}
