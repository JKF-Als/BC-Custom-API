codeunit 50283 "JKF Item Copy"
{
    // Business logic called by the itemCopies API page.
    // One request copies one item with BC's own "Copy Item" logic (codeunit 730),
    // the same code as the "Copy Item" action on the item card, without the dialog.
    // Then it sets the optional new descriptions.
    // Any error rolls back the whole copy; nothing is half-created.

    [CommitBehavior(CommitBehavior::Ignore)]
    procedure CopyItem(var Request: Record "JKF Item Copy Buffer")
    var
        SourceItem: Record Item;
        NewItem: Record Item;
        InventorySetup: Record "Inventory Setup";
        TempCopyItemBuffer: Record "Copy Item Buffer" temporary;
        CopyItem: Codeunit "Copy Item";
        FirstItemNo: Code[20];
        LastItemNo: Code[20];
    begin
        if Request."Source Item No." = '' then
            Error('sourceItemNo is required.');
        SourceItem.Get(Request."Source Item No.");

        TempCopyItemBuffer."Source Item No." := SourceItem."No.";
        TempCopyItemBuffer."Number of Copies" := 1;
        TempCopyItemBuffer."General Item Information" := true;
        TempCopyItemBuffer."Target Item No." := Request."Target Item No.";
        TempCopyItemBuffer."Target No. Series" := Request."Target No. Series";
        if (Request."Target Item No." = '') and (Request."Target No. Series" = '') then begin
            InventorySetup.Get();
            TempCopyItemBuffer."Target No. Series" := InventorySetup."Item Nos.";
        end;
        TempCopyItemBuffer."Units of Measure" := Request."Units of Measure";
        TempCopyItemBuffer.Dimensions := Request.Dimensions;
        TempCopyItemBuffer.Picture := Request.Picture;
        TempCopyItemBuffer.Comments := Request.Comments;
        TempCopyItemBuffer."Item Variants" := Request."Item Variants";
        TempCopyItemBuffer.Translations := Request.Translations;
        TempCopyItemBuffer."Extended Texts" := Request."Extended Texts";
        TempCopyItemBuffer."BOM Components" := Request."BOM Components";
        TempCopyItemBuffer."Item Vendors" := Request."Item Vendors";
        TempCopyItemBuffer.Attributes := Request.Attributes;
        TempCopyItemBuffer."Item References" := Request."Item References";
        TempCopyItemBuffer."Sales Prices" := Request."Sales Prices";
        TempCopyItemBuffer."Sales Line Discounts" := Request."Sales Line Discounts";
        TempCopyItemBuffer."Purchase Prices" := Request."Purchase Prices";
        TempCopyItemBuffer."Purchase Line Discounts" := Request."Purchase Line Discounts";

        CopyItem.SetCopyItemBuffer(TempCopyItemBuffer);
        CopyItem.DoCopyItem();
        CopyItem.GetNewItemNo(FirstItemNo, LastItemNo);

        NewItem.Get(FirstItemNo);
        if Request.Description <> '' then
            NewItem.Validate(Description, Request.Description);
        if Request."Description 2" <> '' then
            NewItem.Validate("Description 2", Request."Description 2");
        if (Request.Description <> '') or (Request."Description 2" <> '') then
            NewItem.Modify(true);

        Request."New Item No." := NewItem."No.";
        Request."New Item Id" := NewItem.SystemId;
    end;
}
