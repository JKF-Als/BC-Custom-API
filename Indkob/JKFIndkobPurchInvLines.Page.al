// NEU-JKF Indkøb: bogførte købsfakturalinjer (kun læs). Forbrug af forbrugsvarer og prisudvikling.
// Brug altid et datofilter:  $filter=postingDate ge 2025-12-01 and type eq 'Item'
page 50288 "JKF Indkob Purch. Inv. Lines"
{
    PageType = API;
    Caption = 'JKF Indkob Purch. Inv. Lines';
    APIPublisher = 'jkf';
    APIGroup = 'indkob';
    APIVersion = 'v1.0';
    EntityName = 'postedPurchaseInvoiceLine';
    EntitySetName = 'postedPurchaseInvoiceLines';
    SourceTable = "Purch. Inv. Line";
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
                field(documentNo; Rec."Document No.") { }
                field(lineNo; Rec."Line No.") { }
                field(postingDate; Rec."Posting Date") { }
                field(vendorNo; Rec."Buy-from Vendor No.") { }
                field(orderNo; Rec."Order No.") { }
                field(orderLineNo; Rec."Order Line No.") { }
                field(type; Rec.Type) { }
                field(no; Rec."No.") { }
                field(description; Rec.Description) { }
                field(locationCode; Rec."Location Code") { }
                field(quantity; Rec.Quantity) { }
                field(unitOfMeasureCode; Rec."Unit of Measure Code") { }
                field(directUnitCost; Rec."Direct Unit Cost") { }
                field(lineDiscountPercent; Rec."Line Discount %") { }
                field(lineAmount; Rec."Line Amount") { }
                field(amount; Rec.Amount) { }
                field(currencyCode; CurrencyCode) { }                         // Fra fakturahovedet (tom = DKK)
            }
        }
    }

    var
        InvHeader: Record "Purch. Inv. Header";
        CurrencyCode: Code[10];

    trigger OnAfterGetRecord()
    begin
        if InvHeader."No." <> Rec."Document No." then
            if not InvHeader.Get(Rec."Document No.") then
                Clear(InvHeader);
        CurrencyCode := InvHeader."Currency Code";
    end;
}
