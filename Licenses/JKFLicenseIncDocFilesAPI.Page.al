page 50352 "JKF License Inc Doc Files API"
{
    PageType = API;
    Caption = 'JKF License Incoming Document Files';
    APIPublisher = 'jkf';
    APIGroup = 'licenses';
    APIVersion = 'v1.0';
    EntityName = 'incomingDocumentFile';
    EntitySetName = 'incomingDocumentFiles';
    SourceTable = "Incoming Document Attachment";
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
                field(incomingDocumentEntryNumber; Rec."Incoming Document Entry No.") { }
                field(lineNumber; Rec."Line No.") { }
                field(name; Rec.Name) { }
                field(fileExtension; Rec."File Extension") { }
                field(fileName; FileName)
                {
                    Caption = 'File Name';
                }
                field(mainAttachment; Rec."Main Attachment") { }
                field(createdDateTime; Rec."Created Date-Time") { }
                field(createdBy; Rec."Created By User Name") { }
                // Binary file: GET .../incomingDocumentFiles({id})/fileContent
                field(fileContent; Rec.Content) { }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        FileName := Rec.Name;
        if Rec."File Extension" <> '' then
            FileName += '.' + Rec."File Extension";
    end;

    var
        FileName: Text;
}
