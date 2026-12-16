// NEU-JKF Indkøb: varer (kun læs). Se Indkob/README.md.
page 50284 "JKF Indkob Items API"
{
    PageType = API;
    Caption = 'JKF Indkob Items API';
    APIPublisher = 'jkf';
    APIGroup = 'indkob';
    APIVersion = 'v1.0';
    EntityName = 'item';
    EntitySetName = 'items';
    SourceTable = Item;
    ODataKeyFields = SystemId;
    DataAccessIntent = ReadOnly;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Items)
            {
                field(id; Rec.SystemId) { }
                field(number; Rec."No.") { }
                field(description; Rec.Description) { }
                field(description2; Rec."Description 2") { }
                field(vendorNo; Rec."Vendor No.") { }
                field(vendorItemNo; Rec."Vendor Item No.") { }
                field(leadTimeCalculation; Rec."Lead Time Calculation") { }
                field(reorderPoint; Rec."Reorder Point") { }
                field(reorderQuantity; Rec."Reorder Quantity") { }
                field(safetyStockQuantity; Rec."Safety Stock Quantity") { }
                field(maximumInventory; Rec."Maximum Inventory") { }
                field(reorderingPolicy; Rec."Reordering Policy") { }
                field(replenishmentSystem; Rec."Replenishment System") { }
                field(inventoryPostingGroup; Rec."Inventory Posting Group") { }
                field(itemCategoryCode; Rec."Item Category Code") { }
                field(planner; Rec.Planner_EVM) { }                      // Disponent (EV Manovo – Features)
                field(baseUnitOfMeasure; Rec."Base Unit of Measure") { }
                field(purchUnitOfMeasure; Rec."Purch. Unit of Measure") { }
                field(unitCost; Rec."Unit Cost") { }
                field(lastDirectCost; Rec."Last Direct Cost") { }
                field(blocked; Rec.Blocked) { }
                field(purchasingBlocked; Rec."Purchasing Blocked") { }
                field(inventory; Rec.Inventory) { }                      // FlowField – beregnes kun, når feltet er valgt
                field(lastModifiedDateTime; Rec.SystemModifiedAt) { }
            }
        }
    }
}
