// Skæremaskinedele pr. vare (skrivebeskyttet) fra JKF Customizations.
// En vare kan bestå af flere skæremaskinedele (Part No. = DXF-navn), hver med
// eget antal, materialetype og tykkelse. Det forklarer varer med flere plader i styklisten.
//
// GET .../api/jkf/nesting/v1.0/companies({id})/nestingCuttingMachineParts?$filter=itemNo eq '64612323'
page 50359 "JKF Nesting CM Parts"
{
    PageType = API;
    APIPublisher = 'jkf';
    APIGroup = 'nesting';
    APIVersion = 'v1.0';
    EntityName = 'nestingCuttingMachinePart';
    EntitySetName = 'nestingCuttingMachineParts';
    Caption = 'Nesting - skæremaskinedele';
    SourceTable = "Item Cutting Machine Part_EVAS";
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
                field(itemNo; Rec."Item No.") { Caption = 'Item No.'; }
                field(lineNo; Rec."Line No.") { Caption = 'Line No.'; }
                field(partNo; Rec."Part No.") { Caption = 'Part No.'; }
                field(quantityPer; Rec."Quantity Per") { Caption = 'Quantity Per'; }
                field(materialTypeCode; Rec."CM Material Type Code") { Caption = 'CM Material Type Code'; }
                field(materialThicknessCode; Rec."CM Mat. Thickness Code") { Caption = 'CM Mat. Thickness Code'; }
                field(lastModifiedDateTime; Rec.SystemModifiedAt) { Caption = 'Last Modified'; }
            }
        }
    }
}
