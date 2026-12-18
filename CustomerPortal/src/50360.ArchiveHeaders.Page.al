namespace JKF.CustomerPortal;

using Microsoft.Sales.Archive;

// Customer portal (myJKF): archived sales quotes and sales orders.
// BC deletes an order from "Sales Header" when it is fully shipped and invoiced,
// so delivered orders must be read from the archive.
// One document can have several archive versions. The OCT keeps the highest versionNumber.
page 50360 "JKF Portal Archive Headers"
{
    PageType = API;
    APIPublisher = 'jkf';
    APIGroup = 'portal';
    APIVersion = 'v1.0';
    EntityName = 'portalArchiveHeader';
    EntitySetName = 'portalArchiveHeaders';
    SourceTable = "Sales Header Archive";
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
                field(versionNumber; Rec."Version No.") { }
                field(occurrenceNumber; Rec."Doc. No. Occurrence") { }
                field(dateArchived; Rec."Date Archived") { }
                field(customerNumber; Rec."Sell-to Customer No.") { }
                field(customerName; Rec."Sell-to Customer Name") { }
                field(yourReference; Rec."Your Reference") { }
                field(externalDocumentNumber; Rec."External Document No.") { }
                field(orderDate; Rec."Order Date") { }
                field(documentDate; Rec."Document Date") { }
                field(requestedDeliveryDate; Rec."Requested Delivery Date") { }
                field(promisedDeliveryDate; Rec."Promised Delivery Date") { }
                field(currencyCode; Rec."Currency Code") { }
            }
        }
    }
}
