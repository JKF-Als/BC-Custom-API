// Varer til pladenesting (skrivebeskyttet): lagerstyring, beholdning og
// behov pr. vare. Bruges både til laseremner (sikkerhedslager som fyld) og
// til råplader (pladevarer, fx 80*).
//
// GET .../api/jkf/nesting/v1.0/companies({id})/nestingItems?$filter=number eq '0739-239681-001'
// GET .../nestingItems?$filter=safetyStockQuantity gt 0
// GET .../nestingItems?$filter=startswith(number,'80')
//
// NB: inventory og qtyOn* er FlowFields og beregnes pr. række - filtrér altid.
page 50354 "JKF Nesting Items API"
{
    PageType = API;
    APIPublisher = 'jkf';
    APIGroup = 'nesting';
    APIVersion = 'v1.0';
    EntityName = 'nestingItem';
    EntitySetName = 'nestingItems';
    Caption = 'Nesting - varer';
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
        area(content)
        {
            repeater(General)
            {
                field(id; Rec.SystemId) { Caption = 'Id'; }
                field(number; Rec."No.") { Caption = 'No.'; }
                field(description; Rec.Description) { Caption = 'Description'; }
                field(description2; Rec."Description 2") { Caption = 'Description 2'; }
                field(baseUnitOfMeasure; Rec."Base Unit of Measure") { Caption = 'Base Unit of Measure'; }
                field(itemCategoryCode; Rec."Item Category Code") { Caption = 'Item Category Code'; }
                field(blocked; Rec.Blocked) { Caption = 'Blocked'; }
                field(replenishmentSystem; Rec."Replenishment System") { Caption = 'Replenishment System'; }
                field(manufacturingPolicy; Rec."Manufacturing Policy") { Caption = 'Manufacturing Policy'; }
                field(reorderingPolicy; Rec."Reordering Policy") { Caption = 'Reordering Policy'; }
                field(productionBOMNo; Rec."Production BOM No.") { Caption = 'Production BOM No.'; }
                field(routingNo; Rec."Routing No.") { Caption = 'Routing No.'; }
                field(safetyStockQuantity; Rec."Safety Stock Quantity") { Caption = 'Safety Stock Quantity'; }
                field(reorderPoint; Rec."Reorder Point") { Caption = 'Reorder Point'; }
                field(reorderQuantity; Rec."Reorder Quantity") { Caption = 'Reorder Quantity'; }
                field(maximumInventory; Rec."Maximum Inventory") { Caption = 'Maximum Inventory'; }
                field(minimumOrderQuantity; Rec."Minimum Order Quantity") { Caption = 'Minimum Order Quantity'; }
                field(maximumOrderQuantity; Rec."Maximum Order Quantity") { Caption = 'Maximum Order Quantity'; }
                field(orderMultiple; Rec."Order Multiple") { Caption = 'Order Multiple'; }
                field(inventory; Rec.Inventory) { Caption = 'Inventory'; }
                field(qtyOnProdOrder; Rec."Qty. on Prod. Order") { Caption = 'Qty. on Prod. Order'; }
                field(qtyOnComponentLines; Rec."Qty. on Component Lines") { Caption = 'Qty. on Component Lines'; }
                field(qtyOnSalesOrder; Rec."Qty. on Sales Order") { Caption = 'Qty. on Sales Order'; }
                field(qtyOnPurchOrder; Rec."Qty. on Purch. Order") { Caption = 'Qty. on Purch. Order'; }
                field(unitCost; Rec."Unit Cost") { Caption = 'Unit Cost'; }
                field(grossWeight; Rec."Gross Weight") { Caption = 'Gross Weight'; }
                field(netWeight; Rec."Net Weight") { Caption = 'Net Weight'; }
                field(lastModifiedDateTime; Rec.SystemModifiedAt) { Caption = 'Last Modified'; }
            }
        }
    }
}
