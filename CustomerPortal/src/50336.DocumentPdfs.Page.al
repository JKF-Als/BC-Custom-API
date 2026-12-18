namespace JKF.CustomerPortal;

// Customer portal (myJKF): render one document as PDF.
// Call:  POST .../api/jkf/portal/v1.0/companies({id})/portalDocumentPdfs
// Body:  { "documentType": "Shipment", "documentNumber": "SF-104582-1", "customerNumber": "10482" }
// Reply: the same record with fileName and pdfBase64 filled.
// The source table is temporary, so nothing is stored in BC.
page 50336 "JKF Portal Document Pdfs"
{
    PageType = API;
    APIPublisher = 'jkf';
    APIGroup = 'portal';
    APIVersion = 'v1.0';
    EntityName = 'portalDocumentPdf';
    EntitySetName = 'portalDocumentPdfs';
    SourceTable = "JKF Portal Pdf Request";
    SourceTableTemporary = true;
    ODataKeyFields = Id;
    DelayedInsert = true;
    InsertAllowed = true;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(id; Rec.Id) { Editable = false; }
                field(documentType; Rec."Document Type") { }
                field(documentNumber; Rec."Document No.") { }
                field(customerNumber; Rec."Customer No.") { }
                field(fileName; Rec."File Name") { Editable = false; }
                // Base64 text of the PDF. Filled by the insert trigger.
                field(pdfBase64; PdfBase64) { Editable = false; }
            }
        }
    }

    var
        PdfBase64: Text;

    // Runs on POST. Renders the PDF into the temporary record.
    // The PDF is still only in the record variable here (not inserted yet), so it is
    // converted to base64 directly, without CalcFields (see GetPdfBase64).
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        PdfBuilder: Codeunit "JKF Portal Pdf Builder";
    begin
        if IsNullGuid(Rec.Id) then
            Rec.Id := CreateGuid();
        PdfBuilder.Build(Rec);
        PdfBase64 := PdfBuilder.GetPdfBase64(Rec);
    end;

    // Runs when BC reads the record back after the insert, to build the POST response.
    // Keep the value made in OnInsertRecord. Only when it is empty, load the BLOB from the
    // (temporary) table with CalcFields and convert that.
    trigger OnAfterGetRecord()
    var
        PdfBuilder: Codeunit "JKF Portal Pdf Builder";
    begin
        if PdfBase64 <> '' then
            exit;
        Rec.CalcFields("Pdf Content");
        PdfBase64 := PdfBuilder.GetPdfBase64(Rec);
    end;
}
