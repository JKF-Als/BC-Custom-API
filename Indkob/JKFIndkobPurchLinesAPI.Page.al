// NEU-JKF Indkøb: købsordre- og rammeordrelinjer (kun læs). Ryk KO og forsinkede købslinjer.
// Åbne linjer:  $filter=documentType eq 'Order' and outstandingQuantity gt 0
// vendorOrderNo hentes fra hovedet (kan ikke bruges i $filter).
page 50287 "JKF Indkob Purch. Lines API"
{
    PageType = API;
    Caption = 'JKF Indkob Purch. Lines API';
    APIPublisher = 'jkf';
    APIGroup = 'indkob';
    APIVersion = 'v1.0';
    EntityName = 'purchaseLine';
    EntitySetName = 'purchaseLines';
    SourceTable = "Purchase Line";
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
            repeater(Lines)
            {
                field(id; Rec.SystemId) { }
                field(documentType; Rec."Document Type") { }
                field(documentNo; Rec."Document No.") { }
                field(lineNo; Rec."Line No.") { }
                field(vendorNo; Rec."Buy-from Vendor No.") { }
                field(vendorName; Rec."Buy-from Vendor Name_EVAS") { }
                field(vendorOrderNo; VendorOrderNo) { }                       // Kreditors ordrenr. (fra hovedet)
                field(type; Rec.Type) { }
                field(no; Rec."No.") { }
                field(description; Rec.Description) { }
                field(description2; Rec."Description 2") { }
                field(vendorItemNo; Rec."Vendor Item No._EVAS") { }
                field(locationCode; Rec."Location Code") { }
                field(quantity; Rec.Quantity) { }
                field(outstandingQuantity; Rec."Outstanding Quantity") { }
                field(quantityReceived; Rec."Quantity Received") { }
                field(unitOfMeasureCode; Rec."Unit of Measure Code") { }
                field(directUnitCost; Rec."Direct Unit Cost") { }
                field(lineAmount; Rec."Line Amount") { }
                field(requestedReceiptDate; Rec."Requested Receipt Date") { }
                field(confirmedReceiptDate; Rec."Promised Receipt Date") { }        // Bekræftet modtagelsesdato
                field(plannedReceiptDate; Rec."Planned Receipt Date") { }
                field(expectedReceiptDate; Rec."Expected Receipt Date") { }         // Forventet modt.dato (styrer rykkere)
                field(confirmedShipmentDate; Rec."Promised Shipment Date_EVAS") { } // Bekræftet afsendelsesdato
                field(plannedShipmentDate; Rec."Planned Shipment Date_EVAS") { }
                field(purchaserCode; Rec."Purchaser Code_EVAS") { }
                field(blanketOrderNo; Rec."Blanket Order No.") { }
                field(blanketOrderLineNo; Rec."Blanket Order Line No.") { }
                field(lastModifiedDateTime; Rec.SystemModifiedAt) { }
            }
        }
    }

    var
        Header: Record "Purchase Header";
        VendorOrderNo: Code[35];

    trigger OnAfterGetRecord()
    begin
        if (Header."Document Type" <> Rec."Document Type") or (Header."No." <> Rec."Document No.") then
            if not Header.Get(Rec."Document Type", Rec."Document No.") then
                Clear(Header);
        VendorOrderNo := Header."Vendor Order No.";
    end;
}
