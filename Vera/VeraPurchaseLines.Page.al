// API-side til Vera (OB-kontrol), købsordrelinjer (tabel 39).
// Felter fra JKF Customizations (Purchase Line_EVAS):
//   60008 "Promised Shipment Date_EVAS" = Bekræftet afsendelsesdato
//   (Leveringstid "Shipping Time Calculation_EVAS" findes kun på hovedet – se Vera Purchase Headers API.)
// Standard: 5791 "Promised Receipt Date" = Bekræftet modtagelsesdato.
// Rettigheder: permissionset "JKF VERA API" (50237).
page 50237 "Vera Purchase Lines API"
{
    PageType = API;
    APIPublisher = 'jkf';
    APIGroup = 'vera';
    APIVersion = 'v1.0';
    EntityName = 'veraPurchaseLine';
    EntitySetName = 'veraPurchaseLines';
    SourceTable = "Purchase Line";
    SourceTableView = where("Document Type" = const(Order));
    ODataKeyFields = SystemId;
    DelayedInsert = true;
    InsertAllowed = false;   // sæt til true, hvis Vera skal kunne oprette en hastetillægslinje
    DeleteAllowed = false;
    ModifyAllowed = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(id; Rec.SystemId) { Editable = false; }
                field(documentNo; Rec."Document No.") { Editable = false; }
                field(lineNo; Rec."Line No.") { Editable = false; }
                field(type; Rec.Type) { Editable = false; }
                field(no; Rec."No.") { Editable = false; }
                field(description; Rec.Description) { Editable = false; }
                field(description2; Rec."Description 2") { Editable = false; }
                field(quantity; Rec.Quantity) { Editable = false; }
                field(quantityReceived; Rec."Quantity Received") { Editable = false; }
                field(unitOfMeasureCode; Rec."Unit of Measure Code") { Editable = false; }
                field(directUnitCost; Rec."Direct Unit Cost") { }                              // Vera retter købspris
                field(requestedReceiptDate; Rec."Requested Receipt Date") { Editable = false; }
                field(expectedReceiptDate; Rec."Expected Receipt Date") { Editable = false; }
                field(confirmedShipmentDate; Rec."Promised Shipment Date_EVAS") { }             // Bekræftet afsendelsesdato (60008 på linjen) – Vera retter
                field(confirmedReceiptDate; Rec."Promised Receipt Date") { }                    // Bekræftet modtagelsesdato (5791) – Vera retter
                field(lastModifiedDateTime; Rec.SystemModifiedAt) { Editable = false; }
            }
        }
    }
}
