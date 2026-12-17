// Materialetykkelser til skæremaskinen (skrivebeskyttet).
// GET .../api/jkf/nesting/v1.0/companies({id})/nestingCMThicknesses
page 50361 "JKF Nesting CM Thicknesses"
{
    PageType = API;
    APIPublisher = 'jkf';
    APIGroup = 'nesting';
    APIVersion = 'v1.0';
    EntityName = 'nestingCMThickness';
    EntitySetName = 'nestingCMThicknesses';
    Caption = 'Nesting - tykkelser';
    SourceTable = "CM Material Thickness_EVAS";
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
