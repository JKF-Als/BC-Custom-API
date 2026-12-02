page 50351 "JKF License Invoice Lines API"
{
    PageType = API;
    Caption = 'JKF License Invoice Lines';
    APIPublisher = 'jkf';
    APIGroup = 'licenses';
    APIVersion = 'v1.0';
    EntityName = 'licenseInvoiceLine';
    EntitySetName = 'licenseInvoiceLines';
    SourceTable = "Purch. Inv. Line";
    ODataKeyFields = SystemId;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Editable = false;
    DataAccessIntent = ReadOnly;
    Extensible = false;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field(id; Rec.SystemId) { }
                field(documentNumber; Rec."Document No.") { }
                field(lineNumber; Rec."Line No.") { }
                field(buyFromVendorNumber; Rec."Buy-from Vendor No.") { }
                field(postingDate; Rec."Posting Date") { }
                field(lineType; Rec.Type) { }
                field(number; Rec."No.") { }
                field(description; Rec.Description) { }
                field(description2; Rec."Description 2") { }
                field(quantity; Rec.Quantity) { }
                field(unitOfMeasureCode; Rec."Unit of Measure Code") { }
                field(directUnitCost; Rec."Direct Unit Cost") { }
                field(lineDiscountPercent; Rec."Line Discount %") { }
                field(amount; Rec.Amount) { }
                field(amountIncludingVAT; Rec."Amount Including VAT") { }
                field(shortcutDimension1Code; Rec."Shortcut Dimension 1 Code") { }
                field(shortcutDimension2Code; Rec."Shortcut Dimension 2 Code") { }
                field(deferralCode; Rec."Deferral Code") { }
                field(licenseStartDate; LicenseStartDate)
                {
                    Caption = 'License Start Date';
                }
                field(licenseEndDate; LicenseEndDate)
                {
                    Caption = 'License End Date';
                }
                field(numberOfPeriods; NoOfPeriods)
                {
                    Caption = 'No. of Periods';
                }
                field(daysRemaining; DaysRemaining)
                {
                    Caption = 'Days Remaining';
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        LicensePeriod: Codeunit "JKF License Period";
    begin
        Clear(LicenseStartDate);
        Clear(LicenseEndDate);
        Clear(NoOfPeriods);
        Clear(DaysRemaining);
        if Rec."Deferral Code" = '' then
            exit;
        if LicensePeriod.GetLinePeriod(Rec, LicenseStartDate, LicenseEndDate) then begin
            NoOfPeriods := LicensePeriod.GetNoOfPeriods(Rec);
            DaysRemaining := LicensePeriod.DaysRemaining(LicenseEndDate);
        end;
    end;

    var
        LicenseStartDate: Date;
        LicenseEndDate: Date;
        NoOfPeriods: Integer;
        DaysRemaining: Integer;
}
