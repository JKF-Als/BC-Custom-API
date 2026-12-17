// Materialetyper til skæremaskinen (skrivebeskyttet), fx kobling til Libellulas materialenavn.
// GET .../api/jkf/nesting/v1.0/companies({id})/nestingCMMaterialTypes
page 50360 "JKF Nesting CM Material Types"
{
    PageType = API;
    APIPublisher = 'jkf';
    APIGroup = 'nesting';
    APIVersion = 'v1.0';
    EntityName = 'nestingCMMaterialType';
    EntitySetName = 'nestingCMMaterialTypes';
    Caption = 'Nesting - materialetyper';
    SourceTable = "CM Material Type_EVAS";
    ODataKeyFields = SystemId;
    DataAccessIntent = ReadOnly;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Extensible = false;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field(id; Rec.SystemId) { Caption = 'Id'; }
                field("code"; Rec."Code") { Caption = 'Code'; }
                field(description; Rec.Description) { Caption = 'Description'; }
                field(cmDescription; Rec."CM Description") { Caption = 'CM Description'; }
            }
        }
    }
}
