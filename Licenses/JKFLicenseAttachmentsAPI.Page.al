page 50353 "JKF License Attachments API"
{
    PageType = API;
    Caption = 'JKF License Attachments';
    APIPublisher = 'jkf';
    APIGroup = 'licenses';
    APIVersion = 'v1.0';
    EntityName = 'attachment';
    EntitySetName = 'attachments';
    SourceTable = "Document Attachment";
    SourceTableView = where("Table ID" = const(122));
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
                field(documentNumber; Rec."No.") { }
                field(fileName; Rec."File Name") { }
                field(fileExtension; Rec."File Extension") { }
                field(fileType; Rec."File Type") { }
                field(attachedDate; Rec."Attached Date") { }
                field(user; Rec.User) { }
                // Binary file: GET .../attachments({id})/fileContent
                field(fileContent; Rec."Document Reference ID") { }
            }
        }
    }
}
