// API-side til Vera (OB-kontrol), købsordrehoved (tabel 38).
// Felter fra JKF Customizations (Purchase Header_EVAS):
//   60008 "Shipping Time Calculation_EVAS" = Leveringstid (speditør)
//   60009 "Promised Shipment Date_EVAS"    = Bekræftet afsendelsesdato
// Standard: 5791 "Promised Receipt Date" = Bekræftet modtagelsesdato, 66 "Vendor Order No." = Kreditors ordrenr.
//
// "Vil du opdatere linjerne?" besvares altid med JA, når Vera retter datoerne.
// Datofelterne er derfor bundet til variabler: siden sætter HideValidationDialog FØR Validate,
// så Purchase Header opdaterer linjerne uden at spørge (UpdatePurchLinesByFieldNo).
// Afprøv i testmiljøet: PATCH confirmedReceiptDate / confirmedShipmentDate på en ordre,
// og tjek at linjernes "Promised Receipt Date" / "Promised Shipment Date_EVAS" følger med.
// Hvis JKF Customizations selv laver en Confirm på 60009, skal den springe over, når GetHideValidationDialog() er true.
page 50236 "Vera Purchase Headers API"
{
    PageType = API;
    APIPublisher = 'jkf';
    APIGroup = 'vera';
    APIVersion = 'v1.0';
    EntityName = 'veraPurchaseHeader';
    EntitySetName = 'veraPurchaseHeaders';
    SourceTable = "Purchase Header";
    SourceTableView = where("Document Type" = const(Order));
    ODataKeyFields = SystemId;
    InsertAllowed = false;
    DeleteAllowed = false;
    ModifyAllowed = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Headers)
            {
                field(id; Rec.SystemId) { Editable = false; }
                field(number; Rec."No.") { Editable = false; }
                field(vendorNo; Rec."Buy-from Vendor No.") { Editable = false; }
                field(vendorName; Rec."Buy-from Vendor Name") { Editable = false; }
                field(status; Rec.Status) { Editable = false; }
                field(requestedReceiptDate; Rec."Requested Receipt Date") { Editable = false; }
                field(expectedReceiptDate; Rec."Expected Receipt Date") { Editable = false; }
                field(shippingTimeCalculation; Rec."Shipping Time Calculation_EVAS") { Editable = false; } // Leveringstid (speditør), fx 1D
                field(confirmedShipmentDate; ConfirmedShipmentDate)                                        // Bekræftet afsendelsesdato (60009) – Vera retter
                {
                    trigger OnValidate()
                    begin
                        Rec.SetHideValidationDialog(true);   // svar "Ja" til at opdatere linjerne
                        Rec.Validate("Promised Shipment Date_EVAS", ConfirmedShipmentDate);
                    end;
                }
                field(confirmedReceiptDate; ConfirmedReceiptDate)                                          // Bekræftet modtagelsesdato (5791) – Vera retter
                {
                    trigger OnValidate()
                    begin
                        Rec.SetHideValidationDialog(true);   // svar "Ja" til at opdatere linjerne
                        Rec.Validate("Promised Receipt Date", ConfirmedReceiptDate);
                    end;
                }
                field(vendorOrderNo; Rec."Vendor Order No.") { }                                           // Kreditors ordrenr. (66) – Vera udfylder med leverandørens OB-/ordrenr.
                field(lastModifiedDateTime; Rec.SystemModifiedAt) { Editable = false; }
            }
        }
    }

    var
        ConfirmedShipmentDate: Date;
        ConfirmedReceiptDate: Date;

    trigger OnAfterGetRecord()
    begin
        ConfirmedShipmentDate := Rec."Promised Shipment Date_EVAS";
        ConfirmedReceiptDate := Rec."Promised Receipt Date";
        Rec.SetHideValidationDialog(true);
    end;
}
