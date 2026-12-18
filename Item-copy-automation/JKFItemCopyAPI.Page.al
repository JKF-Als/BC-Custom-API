page 50283 "JKF Item Copy API"
{
    // POST one row = copy one item. See ItemCopy.http.
    PageType = API;
    APIPublisher = 'jkf';
    APIGroup = 'integration';
    APIVersion = 'v1.0';
    EntityName = 'itemCopy';
    EntitySetName = 'itemCopies';
    SourceTable = "JKF Item Copy Buffer";
    SourceTableTemporary = true;
    ODataKeyFields = SystemId;
    DelayedInsert = true;
    InsertAllowed = true;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Extensible = false;
    layout
    {
        area(content)
        {
            repeater(General)
            {
                field(id; Rec.SystemId) { Editable = false; }
                field(sourceItemNo; Rec."Source Item No.") { }
                field(targetItemNo; Rec."Target Item No.") { }
                field(targetNoSeries; Rec."Target No. Series") { }
                field(description; Rec.Description) { }
                field(description2; Rec."Description 2") { }
                field(copyUnitsOfMeasure; Rec."Units of Measure") { }
                field(copyDimensions; Rec.Dimensions) { }
                field(copyPicture; Rec.Picture) { }
                field(copyComments; Rec.Comments) { }
                field(copyItemVariants; Rec."Item Variants") { }
                field(copyTranslations; Rec.Translations) { }
                field(copyExtendedTexts; Rec."Extended Texts") { }
                field(copyBomComponents; Rec."BOM Components") { }
                field(copyItemVendors; Rec."Item Vendors") { }
                field(copyAttributes; Rec.Attributes) { }
                field(copyItemReferences; Rec."Item References") { }
                field(copySalesPrices; Rec."Sales Prices") { }
                field(copySalesLineDiscounts; Rec."Sales Line Discounts") { }
                field(copyPurchasePrices; Rec."Purchase Prices") { }
                field(copyPurchaseLineDiscounts; Rec."Purchase Line Discounts") { }
                field(newItemNo; Rec."New Item No.") { Editable = false; }
                field(newItemId; Rec."New Item Id") { Editable = false; }
            }
        }
    }
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        ItemCopy: Codeunit "JKF Item Copy";
    begin
        ItemCopy.CopyItem(Rec);
        Rec."Entry No." := 1;
        exit(true);
    end;
}
