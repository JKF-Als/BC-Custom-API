// Produktionsordrelinjer til pladenesting (skrivebeskyttet).
// Frigivne = "skal med", planlagte og fastlagte = "må med" (kigge frem i tid).
//
// GET .../api/jkf/nesting/v1.0/companies({id})/nestingProdOrderLines?$filter=status eq 'Released' and remainingQuantity gt 0
// GET .../nestingProdOrderLines?$filter=dueDate le 2027-01-31 and remainingQuantity gt 0
// GET .../nestingProdOrderLines?$expand=nestingProdOrderComponents
page 50355 "JKF Nesting Prod Order Lines"
{
    PageType = API;
    APIPublisher = 'jkf';
    APIGroup = 'nesting';
    APIVersion = 'v1.0';
    EntityName = 'nestingProdOrderLine';
    EntitySetName = 'nestingProdOrderLines';
    Caption = 'Nesting - produktionsordrelinjer';
    SourceTable = "Prod. Order Line";
    SourceTableView = where(Status = filter(Planned | "Firm Planned" | Released));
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
                field(status; Rec.Status) { Caption = 'Status'; }
                field(prodOrderNo; Rec."Prod. Order No.") { Caption = 'Prod. Order No.'; }
                field(lineNo; Rec."Line No.") { Caption = 'Line No.'; }
                field(itemNo; Rec."Item No.") { Caption = 'Item No.'; }
                field(variantCode; Rec."Variant Code") { Caption = 'Variant Code'; }
                field(description; Rec.Description) { Caption = 'Description'; }
                field(quantity; Rec.Quantity) { Caption = 'Quantity'; }
                field(finishedQuantity; Rec."Finished Quantity") { Caption = 'Finished Quantity'; }
                field(remainingQuantity; Rec."Remaining Quantity") { Caption = 'Remaining Quantity'; }
                field(unitOfMeasureCode; Rec."Unit of Measure Code") { Caption = 'Unit of Measure Code'; }
                field(quantityPerUnitOfMeasure; Rec."Qty. per Unit of Measure") { Caption = 'Qty. per Unit of Measure'; }
                field(startingDate; Rec."Starting Date") { Caption = 'Starting Date'; }
                field(endingDate; Rec."Ending Date") { Caption = 'Ending Date'; }
                field(dueDate; Rec."Due Date") { Caption = 'Due Date'; }
                field(locationCode; Rec."Location Code") { Caption = 'Location Code'; }
                field(routingNo; Rec."Routing No.") { Caption = 'Routing No.'; }
                field(productionBOMNo; Rec."Production BOM No.") { Caption = 'Production BOM No.'; }
                field(planningFlexibility; Rec."Planning Flexibility") { Caption = 'Planning Flexibility'; }
                field(lastModifiedDateTime; Rec.SystemModifiedAt) { Caption = 'Last Modified'; }
            }
            part(nestingProdOrderComponents; "JKF Nesting Prod Order Comps")
            {
                Caption = 'Components';
                EntityName = 'nestingProdOrderComponent';
                EntitySetName = 'nestingProdOrderComponents';
                SubPageLink = Status = field(Status), "Prod. Order No." = field("Prod. Order No."), "Prod. Order Line No." = field("Line No.");
            }
        }
    }
}
