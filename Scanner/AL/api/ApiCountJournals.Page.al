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
                field(releasedToMobile; ReleasedToMobile) { }
                field(mobileFieldName; MobileFieldName) { }
            }
        }
    }

    var
        NoOfLines: Integer;
        LocationCode: Code[10];
        ScannerCountTemplateTok: Label 'JKFSCANCNT', Locked = true;
        ScannerPostBatchTok: Label 'SCANBOGF', Locked = true;
        ReleasedToMobile: Boolean;
        MobileFieldNo: Integer;
        MobileFieldName: Text[30];

    trigger OnOpenPage()
    begin
        Rec.FilterGroup(2);
        Rec.SetFilter("Journal Template Name", '<>%1', ScannerCountTemplateTok);
        // Mellemstation når scanneren bogfører optalte linjer
        Rec.SetFilter(Name, '<>%1', ScannerPostBatchTok);
        Rec.FilterGroup(0);
        FindMobileField();
    end;

    /// <summary>
    /// Tasklet (Mobile WMS) har et ja/nej-felt på kladdenavnet, der bestemmer om kladden vises på
    /// scanneren. Tasklet er ikke en afhængighed her, så feltet findes ved navn ("...Mobile...").
    /// Findes det ikke, er releasedToMobile altid sand, og appen viser alle kladder.
    /// </summary>
    local procedure FindMobileField()
    var
        Field: Record Field;
    begin
        MobileFieldNo := 0;
        MobileFieldName := '';
        Field.SetRange(TableNo, Database::"Item Journal Batch");
        Field.SetRange(Type, Field.Type::Boolean);
        Field.SetRange(Class, Field.Class::Normal);
        Field.SetFilter(ObsoleteState, '<>%1', Field.ObsoleteState::Removed);
        Field.SetFilter(FieldName, '@*mobile*');
        if Field.FindFirst() then begin
            MobileFieldNo := Field."No.";
            MobileFieldName := CopyStr(Field.FieldName, 1, MaxStrLen(MobileFieldName));
        end;
    end;

    trigger OnAfterGetRecord()
    var
        ItemJnlLine: Record "Item Journal Line";
        RecRef: RecordRef;
    begin
        ReleasedToMobile := true;
        if MobileFieldNo <> 0 then begin
            RecRef.GetTable(Rec);
            ReleasedToMobile := RecRef.Field(MobileFieldNo).Value();
        end;

        ItemJnlLine.SetLoadFields("Location Code");
        ItemJnlLine.SetRange("Journal Template Name", Rec."Journal Template Name");
        ItemJnlLine.SetRange("Journal Batch Name", Rec.Name);
        NoOfLines := ItemJnlLine.Count();
        LocationCode := '';
        if ItemJnlLine.FindFirst() then
            LocationCode := ItemJnlLine."Location Code";
    end;
}
