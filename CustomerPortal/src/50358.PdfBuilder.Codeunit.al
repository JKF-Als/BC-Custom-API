namespace JKF.CustomerPortal;

using Microsoft.Foundation.Reporting;
using Microsoft.Sales.Document;
using Microsoft.Sales.History;
using System.Text;
using System.Utilities;

// Renders one sales document as PDF for the customer portal.
// - Sales documents use the report set up in "Report Selections", so the portal shows
//   the same layout that is e-mailed to customers today.
// - Packing lists and spare parts lists use fixed partner (EV) reports (see the constants below).
// - Checks that the document belongs to the given customer before rendering.
// Called from page "JKF Portal Document Pdfs". The OCT calls it once per
// document and caches the PDF, so BC renders each document only once.
codeunit 50358 "JKF Portal Pdf Builder"
{
    var
        WrongCustomerErr: Label 'Document %1 does not belong to customer %2.', Comment = '%1 = document no., %2 = customer no.';
        NoReportErr: Label 'No report is set up in Report Selections for usage %1.', Comment = '%1 = report usage';
        RenderFailedErr: Label 'BC could not render document %1 as PDF.', Comment = '%1 = document no.';
        NotReleasedErr: Label 'Document %1 is not released.', Comment = '%1 = document no.';

    // Fills "File Name" and "Pdf Content" on the request record.
    // Raises an error (HTTP 400 for the caller) if the document is not found,
    // belongs to another customer, or has no report set up.
    procedure Build(var Request: Record "JKF Portal Pdf Request")
    var
        RecRef: RecordRef;
        ReportId: Integer;
        OutStr: OutStream;
    begin
        // 1. Find the document, check its owner and choose the report. RecRef is filtered to this one document.
        FindDocument(Request, RecRef, ReportId);

        // 2. Render it.
        Request."Pdf Content".CreateOutStream(OutStr);
        if not Report.SaveAs(ReportId, '', ReportFormat::Pdf, OutStr, RecRef) then
            Error(RenderFailedErr, Request."Document No.");

        Request."File Name" := CopyStr(StrSubstNo('%1_%2.pdf', Request."Document Type", Request."Document No."), 1, MaxStrLen(Request."File Name"));
    end;

    // Returns the PDF as base64 text, so it can travel in a JSON response.
    // Reads the BLOB as it is in the record variable now. It does NOT call CalcFields:
    // CalcFields reloads the BLOB from the table, and in OnInsertRecord the record is not
    // inserted yet, so CalcFields replaced the new PDF with an empty value (pdfBase64 was always '').
    // A caller that reads a record from the table must call CalcFields("Pdf Content") first.
    procedure GetPdfBase64(var Request: Record "JKF Portal Pdf Request"): Text
    var
        Base64Convert: Codeunit "Base64 Convert";
        InStr: InStream;
    begin
        if not Request."Pdf Content".HasValue() then
            exit('');
        Request."Pdf Content".CreateInStream(InStr);
        exit(Base64Convert.ToBase64(InStr));
    end;

    // Opens the right table for the document type, checks the customer
    // and returns the report to render it with.
    local procedure FindDocument(Request: Record "JKF Portal Pdf Request"; var RecRef: RecordRef; var ReportId: Integer)
    var
        SalesHeader: Record "Sales Header";
        ShipmentHeader: Record "Sales Shipment Header";
        InvoiceHeader: Record "Sales Invoice Header";
        PackingNoteHeader: Record "Packing Note Header_EVAS";
        Usage: Enum "Report Selection Usage";
    begin
        case Request."Document Type" of
            Request."Document Type"::Quote,
            Request."Document Type"::OrderConfirmation:
                begin
                    if Request."Document Type" = Request."Document Type"::Quote then begin
                        SalesHeader.Get(SalesHeader."Document Type"::Quote, Request."Document No.");
                        Usage := Usage::"S.Quote";
                    end else begin
                        SalesHeader.Get(SalesHeader."Document Type"::Order, Request."Document No.");
                        Usage := Usage::"S.Order";
                    end;
                    CheckCustomer(SalesHeader."Sell-to Customer No.", Request);
                    // A quote or order that is not released is a draft. The portal hides it, and BC refuses it too.
                    if SalesHeader.Status <> SalesHeader.Status::Released then
                        Error(NotReleasedErr, Request."Document No.");
                    SalesHeader.SetRecFilter();
                    RecRef.GetTable(SalesHeader);
                    ReportId := GetReportId(Usage);
                end;
            Request."Document Type"::Shipment,
            Request."Document Type"::SparePartList:
                begin
                    // A spare parts list is printed from the posted delivery note, like the delivery note itself.
                    ShipmentHeader.Get(Request."Document No.");
                    CheckCustomer(ShipmentHeader."Sell-to Customer No.", Request);
                    ShipmentHeader.SetRecFilter();
                    RecRef.GetTable(ShipmentHeader);
                    if Request."Document Type" = Request."Document Type"::Shipment then
                        ReportId := GetReportId(Usage::"S.Shipment")
                    else
                        ReportId := SparePartListReportId();
                end;
            Request."Document Type"::Invoice:
                begin
                    InvoiceHeader.Get(Request."Document No.");
                    CheckCustomer(InvoiceHeader."Sell-to Customer No.", Request);
                    InvoiceHeader.SetRecFilter();
                    RecRef.GetTable(InvoiceHeader);
                    ReportId := GetReportId(Usage::"S.Invoice");
                end;
            Request."Document Type"::PackingList:
                begin
                    // One packing note = one colli (pallet). The report prints only the filtered note.
                    PackingNoteHeader.Get(Request."Document No.");
                    CheckCustomer(PackingNoteHeader."Sell-to Customer No.", Request);
                    PackingNoteHeader.SetRecFilter();
                    RecRef.GetTable(PackingNoteHeader);
                    ReportId := PackingListReportId();
                end;
        end;
    end;

    // Report 60016 "Packing List_EVAS" (JKF Customizations). Data item: Packing Note Header_EVAS.
    // It is not in Report Selections, so the ID is fixed here.
    local procedure PackingListReportId(): Integer
    begin
        exit(60016);
    end;

    // Report 60003 "Spare Part List_EVAS" (JKF Customizations). Data item: Sales Shipment Header.
    // It lists the serial numbers in the item ledger entries of the shipment.
    local procedure SparePartListReportId(): Integer
    begin
        exit(60003);
    end;

    // Stops the request if the document belongs to another customer.
    local procedure CheckCustomer(DocumentCustomerNo: Code[20]; Request: Record "JKF Portal Pdf Request")
    begin
        if (Request."Customer No." = '') or (DocumentCustomerNo <> Request."Customer No.") then
            Error(WrongCustomerErr, Request."Document No.", Request."Customer No.");
    end;

    // Returns the first report set up for the usage (lowest sequence).
    local procedure GetReportId(Usage: Enum "Report Selection Usage"): Integer
    var
        ReportSelections: Record "Report Selections";
    begin
        ReportSelections.SetRange(Usage, Usage);
        ReportSelections.SetFilter("Report ID", '<>0');
        if not ReportSelections.FindFirst() then
            Error(NoReportErr, Usage);
        exit(ReportSelections."Report ID");
    end;
}
