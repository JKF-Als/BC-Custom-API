table 50283 "JKF Item Copy Buffer"
{
    // Request/response row for the itemCopies API. Temporary: nothing is stored.
    TableType = Temporary;
    DataClassification = CustomerContent;
    fields
    {
        field(1; "Entry No."; Integer) { }
        // Request
        field(2; "Source Item No."; Code[20]) { }
        // Blank target no. = next number from Target No. Series (or Inventory Setup "Item Nos.").
        field(3; "Target Item No."; Code[20]) { }
        field(4; "Target No. Series"; Code[20]) { }
        // Blank = keep the source item's text.
        field(5; Description; Text[100]) { }
        field(6; "Description 2"; Text[50]) { }
        // What to copy. Same options as BC's "Copy Item" dialog; prices/discounts are off by default.
        field(10; "Units of Measure"; Boolean) { InitValue = true; }
        field(11; Dimensions; Boolean) { InitValue = true; }
        field(12; Picture; Boolean) { InitValue = true; }
        field(13; Comments; Boolean) { InitValue = true; }
        field(14; "Item Variants"; Boolean) { InitValue = true; }
        field(15; Translations; Boolean) { InitValue = true; }
        field(16; "Extended Texts"; Boolean) { InitValue = true; }
        field(17; "BOM Components"; Boolean) { InitValue = true; }
        field(18; "Item Vendors"; Boolean) { InitValue = true; }
        field(19; Attributes; Boolean) { InitValue = true; }
        field(20; "Item References"; Boolean) { InitValue = true; }
        field(21; "Sales Prices"; Boolean) { }
        field(22; "Sales Line Discounts"; Boolean) { }
        field(23; "Purchase Prices"; Boolean) { }
        field(24; "Purchase Line Discounts"; Boolean) { }
        // Response
        field(50; "New Item No."; Code[20]) { }
        field(51; "New Item Id"; Guid) { }
    }
    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}
