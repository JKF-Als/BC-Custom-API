// NEU-JKF Indkøb: købsordre- og rammeordrehoveder (kun læs).
// Skrivning af bekræftede datoer og kreditors ordrenr. sker via "Vera Purchase Headers API" (50236).
page 50286 "JKF Indkob Purch. Headers API"
{
    PageType = API;
    Caption = 'JKF Indkob Purch. Headers API';
    APIPublisher = 'jkf';
    APIGroup = 'indkob';
    APIVersion = 'v1.0';
    EntityName = 'purchaseHeader';
    EntitySetName = 'purchaseHeaders';
    SourceTable = "Purchase Header";
    SourceTableView = where("Document Type" = filter(Order | "Blanket Order"));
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
            repeater(Headers)
            {
                field(id; Rec.SystemId) { }
                field(documentType; Rec."Document Type") { }                // Order | Blanket Order
                field(number; Rec."No.") { }
                field(vendorNo; Rec."Buy-from Vendor No.") { }
                field(vendorName; Rec."Buy-from Vendor Name") { }
                field(status; Rec.Status) { }
                field(orderDate; Rec."Order Date") { }
                field(documentDate; Rec."Document Date") { }
                field(vendorOrderNo; Rec."Vendor Order No.") { }            // Kreditors ordrenr.
                field(purchaserCode; Rec."Purchaser Code") { }
                field(purchaserEmail; Rec."Purchaser E-mail_EVAS") { }
                field(requestedReceiptDate; Rec."Requested Receipt Date") { }
                field(expectedReceiptDate; Rec."Expected Receipt Date") { }
                field(confirmedReceiptDate; Rec."Promised Receipt Date") { }       // Bekræftet modtagelsesdato
                field(confirmedShipmentDate; Rec."Promised Shipment Date_EVAS") { }  // Bekræftet afsendelsesdato
                field(shippingTimeCalculation; Rec."Shipping Time Calculation_EVAS") { }
                field(expirationDate; Rec."Expiration Date_EVAS") { }       // Rammeordrer: udløbsdato
                field(locationCode; Rec."Location Code") { }
                field(currencyCode; Rec."Currency Code") { }
                field(lastModifiedDateTime; Rec.SystemModifiedAt) { }
            }
        }
    }
}
