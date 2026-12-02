page 50350 "JKF License Invoices API"
{
    PageType = API;
    Caption = 'JKF License Invoices';
    APIPublisher = 'jkf';
    APIGroup = 'licenses';
    APIVersion = 'v1.0';
    EntityName = 'licenseInvoice';
    EntitySetName = 'licenseInvoices';
    SourceTable = "Purch. Inv. Header";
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
                field(number; Rec."No.") { }
                field(vendorInvoiceNumber; Rec."Vendor Invoice No.") { }
                field(buyFromVendorNumber; Rec."Buy-from Vendor No.") { }
                field(buyFromVendorName; Rec."Buy-from Vendor Name") { }
                field(payToVendorNumber; Rec."Pay-to Vendor No.") { }
                field(postingDate; Rec."Posting Date") { }
                field(documentDate; Rec."Document Date") { }
                field(dueDate; Rec."Due Date") { }
                field(postingDescription; Rec."Posting Description") { }
                field(currencyCode; Rec."Currency Code") { }
                field(amount; Rec.Amount) { }
                field(amountIncludingVAT; Rec."Amount Including VAT") { }
                field(remainingAmount; Rec."Remaining Amount") { }
                field(closed; Rec.Closed) { }
                field(cancelled; Rec.Cancelled) { }
                field(corrective; Rec.Corrective) { }
                field(orderNumber; Rec."Order No.") { }
                field(purchaserCode; Rec."Purchaser Code") { }
                field(userId; Rec."User ID") { }
                field(shortcutDimension1Code; Rec."Shortcut Dimension 1 Code") { }
                field(shortcutDimension2Code; Rec."Shortcut Dimension 2 Code") { }
                field(incomingDocumentEntryNumber; IncomingDocEntryNo)
                {
                    Caption = 'Incoming Document Entry No.';
                }
                field(licenseStartDate; LicenseStartDate)
                {
                    Caption = 'License Start Date';
                    ToolTip = 'Earliest deferral start date on the invoice lines. Falls back to the document date when no lines are deferred.';
                }
                field(licenseEndDate; LicenseEndDate)
                {
                    Caption = 'License End Date';
                    ToolTip = 'Latest deferral end date on the invoice lines. Blank when no lines are deferred.';
                }
                field(daysRemaining; DaysRemaining)
                {
                    Caption = 'Days Remaining';
                    ToolTip = 'Days from today until the license end date (0 when expired or unknown).';
                }
                field(hasDeferral; HasDeferral)
                {
                    Caption = 'Has Deferral';
                }
                field(lastModifiedDateTime; Rec.SystemModifiedAt) { }
            }
            part(lines; "JKF License Invoice Lines API")
            {
                Caption = 'Lines';
                EntityName = 'licenseInvoiceLine';
                EntitySetName = 'licenseInvoiceLines';
                SubPageLink = "Document No." = field("No.");
            }
            part(incomingDocumentFiles; "JKF License Inc Doc Files API")
            {
                Caption = 'Incoming Document Files';
                EntityName = 'incomingDocumentFile';
                EntitySetName = 'incomingDocumentFiles';
                SubPageLink = "Document No." = field("No."), "Posting Date" = field("Posting Date");
            }
            part(attachments; "JKF License Attachments API")
            {
                Caption = 'Attachments';
                EntityName = 'attachment';
                EntitySetName = 'attachments';
                SubPageLink = "Table ID" = const(122), "No." = field("No.");
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        PurchInvLine: Record "Purch. Inv. Line";
        LicensePeriod: Codeunit "JKF License Period";
        LineStart: Date;
        LineEnd: Date;
    begin
        Clear(LicenseStartDate);
        Clear(LicenseEndDate);
        Clear(DaysRemaining);
        HasDeferral := false;
        IncomingDocEntryNo := FindIncomingDocEntryNo();

        PurchInvLine.SetRange("Document No.", Rec."No.");
        PurchInvLine.SetFilter("Deferral Code", '<>%1', '');
        if PurchInvLine.FindSet() then
            repeat
                if LicensePeriod.GetLinePeriod(PurchInvLine, LineStart, LineEnd) then begin
                    HasDeferral := true;
                    if (LicenseStartDate = 0D) or (LineStart < LicenseStartDate) then
                        LicenseStartDate := LineStart;
                    if LineEnd > LicenseEndDate then
                        LicenseEndDate := LineEnd;
                end;
            until PurchInvLine.Next() = 0;

        if LicenseStartDate = 0D then
            LicenseStartDate := Rec."Document Date";
        DaysRemaining := LicensePeriod.DaysRemaining(LicenseEndDate);
    end;

    local procedure FindIncomingDocEntryNo(): Integer
    var
        IncomingDocument: Record "Incoming Document";
    begin
        IncomingDocument.SetRange("Document No.", Rec."No.");
        IncomingDocument.SetRange("Posting Date", Rec."Posting Date");
        IncomingDocument.SetRange(Posted, true);
        if IncomingDocument.FindFirst() then
            exit(IncomingDocument."Entry No.");
    end;

    var
        IncomingDocEntryNo: Integer;
        LicenseStartDate: Date;
        LicenseEndDate: Date;
        DaysRemaining: Integer;
        HasDeferral: Boolean;
}
