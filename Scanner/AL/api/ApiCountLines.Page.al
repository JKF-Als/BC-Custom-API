/// <summary>
/// Linjerne i en lageropgørelseskladde (optællingsordrelinjer i scanner-appen).
/// Filtrér på journalTemplateName og journalBatchName.
/// counted = linjen er talt med scanneren (se "JKF Scanner Mgt.".IsCountedByScanner);
/// quantityCounted er "Antal (optalt)" på linjen.
/// </summary>
page 50349 "JKF API Count Lines"
{
    PageType = API;
    APIPublisher = 'jkf';
    APIGroup = 'scanner';
    APIVersion = 'v1.0';
    EntityName = 'countLine';
    EntitySetName = 'countLines';
    EntityCaption = 'Optællingslinje';
    EntitySetCaption = 'Optællingslinjer';
    SourceTable = "Item Journal Line";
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
                field(journalBatchName; Rec."Journal Batch Name") { }
                field(lineNumber; Rec."Line No.") { }
                field(physInventory; Rec."Phys. Inventory") { }
                field(itemNumber; Rec."Item No.") { }
                field(variantCode; Rec."Variant Code") { }
                field(description; Rec.Description) { }
                field(description2; Description2) { }
                field(locationCode; Rec."Location Code") { }
                field(binCode; Rec."Bin Code") { }
                field(unitOfMeasureCode; Rec."Unit of Measure Code") { }
                field(quantityCalculated; Rec."Qty. (Calculated)") { }
                field(quantityCounted; Rec."Qty. (Phys. Inventory)") { }
                field(counted; Counted) { }
                field(countedBy; CountedBy) { }
                field(countedAt; CountedAt) { }
                field(itemTracked; ItemTracked) { }
            }
        }
    }

    var
        Description2: Text[50];
        Counted: Boolean;
        CountedBy: Code[50];
        CountedAt: DateTime;
        ItemTracked: Boolean;
        // Varesporingskoder slås kun op én gang pr. kald (hastighed på scanneren)
        TrackedByCode: Dictionary of [Code[10], Boolean];
        ScannerMgt: Codeunit "JKF Scanner Mgt.";

    trigger OnAfterGetRecord()
    var
        Item: Record Item;
    begin
        Description2 := '';
        ItemTracked := false;
        Item.SetLoadFields("Description 2", "Item Tracking Code");
        if Item.Get(Rec."Item No.") then begin
            Description2 := Item."Description 2";
            if Item."Item Tracking Code" <> '' then
                ItemTracked := IsTrackingCode(Item."Item Tracking Code");
        end;
        Counted := ScannerMgt.IsCountedByScanner(Rec, CountedBy, CountedAt);
    end;

    local procedure IsTrackingCode(TrackingCode: Code[10]): Boolean
    var
        ItemTrackingCode: Record "Item Tracking Code";
        Tracked: Boolean;
    begin
        if TrackedByCode.Get(TrackingCode, Tracked) then
            exit(Tracked);
        if ItemTrackingCode.Get(TrackingCode) then
            Tracked :=
                ItemTrackingCode."SN Specific Tracking" or ItemTrackingCode."SN Warehouse Tracking" or
                ItemTrackingCode."Lot Specific Tracking" or ItemTrackingCode."Lot Warehouse Tracking";
        TrackedByCode.Add(TrackingCode, Tracked);
        exit(Tracked);
    end;
}
