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

    trigger OnAfterGetRecord()
    var
        Item: Record Item;
        ItemTrackingCode: Record "Item Tracking Code";
        ScannerMgt: Codeunit "JKF Scanner Mgt.";
    begin
        Description2 := '';
        ItemTracked := false;
        if Item.Get(Rec."Item No.") then begin
            Description2 := Item."Description 2";
            if Item."Item Tracking Code" <> '' then
                if ItemTrackingCode.Get(Item."Item Tracking Code") then
                    ItemTracked :=
                        ItemTrackingCode."SN Specific Tracking" or ItemTrackingCode."SN Warehouse Tracking" or
                        ItemTrackingCode."Lot Specific Tracking" or ItemTrackingCode."Lot Warehouse Tracking";
        end;
        Counted := ScannerMgt.IsCountedByScanner(Rec, CountedBy, CountedAt);
    end;
}
