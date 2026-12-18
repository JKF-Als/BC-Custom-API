namespace JKF.CustomerPortal;

// Temporary buffer for one PDF request from the portal.
// TableType = Temporary: nothing is ever written to the BC database.
// The OCT POSTs documentType, documentNumber and customerNumber.
// BC fills fileName and the PDF and returns them in the POST response.
table 50358 "JKF Portal Pdf Request"
{
    TableType = Temporary;
    DataClassification = SystemMetadata;
    Caption = 'JKF Portal PDF Request';

    fields
    {
        field(1; Id; Guid) { Caption = 'Id'; }
        field(2; "Document Type"; Enum "JKF Portal Document Type") { Caption = 'Document Type'; }
        field(3; "Document No."; Code[20]) { Caption = 'Document No.'; }
        // The customer the caller believes owns the document.
        // BC checks it, so one customer can never get another customer's PDF.
        field(4; "Customer No."; Code[20]) { Caption = 'Customer No.'; }
        field(5; "File Name"; Text[250]) { Caption = 'File Name'; }
        field(6; "Pdf Content"; Blob) { Caption = 'PDF Content'; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}
