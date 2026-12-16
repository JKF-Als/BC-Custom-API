/// <summary>
/// Optællingsordrer i scanner-appen = kladdenavne i lageropgørelseskladder (type Lageropgørelse).
/// Scanner-appens egen kladde til uplanlagt optælling (JKFSCANCNT) vises ikke.
/// </summary>
page 50348 "JKF API Count Journals"
{
    PageType = API;
    APIPublisher = 'jkf';
    APIGroup = 'scanner';
    APIVersion = 'v1.0';
    EntityName = 'countJournal';
    EntitySetName = 'countJournals';
    EntityCaption = 'Optællingskladde';
    EntitySetCaption = 'Optællingskladder';
    SourceTable = "Item Journal Batch";
    SourceTableView = where("Template Type" = const("Phys. Inventory"));
    ODataKeyFields = SystemId;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    DataAccessIntent = ReadOnly;

    layout
    {
        area(Content)
        {
            repeater(Records)
            {
                field(id; Rec.SystemId) { }
                field(journalTemplateName; Rec."Journal Template Name") { }
                field(name; Rec.Name) { }
                field(description; Rec.Description) { }
                field(numberOfLines; NoOfLines) { }
                field(locationCode; LocationCode) { }
            }
        }
    }

    var
        NoOfLines: Integer;
        LocationCode: Code[10];
        ScannerCountTemplateTok: Label 'JKFSCANCNT', Locked = true;

    trigger OnOpenPage()
    begin
        Rec.FilterGroup(2);
        Rec.SetFilter("Journal Template Name", '<>%1', ScannerCountTemplateTok);
        Rec.FilterGroup(0);
    end;

    trigger OnAfterGetRecord()
    var
        ItemJnlLine: Record "Item Journal Line";
    begin
        ItemJnlLine.SetRange("Journal Template Name", Rec."Journal Template Name");
        ItemJnlLine.SetRange("Journal Batch Name", Rec.Name);
        NoOfLines := ItemJnlLine.Count();
        LocationCode := '';
        if ItemJnlLine.FindFirst() then
            LocationCode := ItemJnlLine."Location Code";
    end;
}
