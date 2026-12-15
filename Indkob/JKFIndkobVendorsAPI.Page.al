// NEU-JKF Indkøb: kreditorer (kun læs). Mail, sprogkode og land styrer modtager og sprog på mails.
page 50285 "JKF Indkob Vendors API"
{
    PageType = API;
    Caption = 'JKF Indkob Vendors API';
    APIPublisher = 'jkf';
    APIGroup = 'indkob';
    APIVersion = 'v1.0';
    EntityName = 'vendor';
    EntitySetName = 'vendors';
    SourceTable = Vendor;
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
            repeater(Vendors)
            {
                field(id; Rec.SystemId) { }
                field(number; Rec."No.") { }
                field(name; Rec.Name) { }
                field(email; Rec."E-Mail") { }
                field(phoneNo; Rec."Phone No.") { }
                field(languageCode; Rec."Language Code") { }
                field(countryRegionCode; Rec."Country/Region Code") { }
                field(purchaserCode; Rec."Purchaser Code") { }
                field(leadTimeCalculation; Rec."Lead Time Calculation") { }
                field(shippingTimeCalculation; Rec."Shipping Time Calculation_EVAS") { }   // Leveringstid (speditør)
                field(categoryCode; Rec."Category Code_EVAS") { }
                field(currencyCode; Rec."Currency Code") { }
                field(blocked; Rec.Blocked) { }
                field(lastModifiedDateTime; Rec.SystemModifiedAt) { }
            }
        }
    }
}
