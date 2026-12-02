// Produktionsordrekomponenter til pladenesting (skrivebeskyttet).
// For et laseremne er komponenten typisk råpladen (fx 8035203, enhed KG).
// Det er koblingen ordre -> materiale og tykkelse.
//
// GET .../api/jkf/nesting/v1.0/companies({id})/nestingProdOrderComponents?$filter=startswith(itemNo,'80') and remainingQuantity gt 0
page 50356 "JKF Nesting Prod Order Comps"
{
    PageType = API;
    APIPublisher = 'jkf';
    APIGroup = 'nesting';
    APIVersion = 'v1.0';
    EntityName = 'nestingProdOrderComponent';
    EntitySetName = 'nestingProdOrderComponents';
    Caption = 'Nesting - ordrekomponenter';
    SourceTable = "Prod. Order Component";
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
                field(prodOrderLineNo; Rec."Prod. Order Line No.") { Caption = 'Prod. Order Line No.'; }
                field(lineNo; Rec."Line No.") { Caption = 'Line No.'; }
                field(itemNo; Rec."Item No.") { Caption = 'Item No.'; }
                field(variantCode; Rec."Variant Code") { Caption = 'Variant Code'; }
                field(description; Rec.Description) { Caption = 'Description'; }
                field(unitOfMeasureCode; Rec."Unit of Measure Code") { Caption = 'Unit of Measure Code'; }
                field(quantityPer; Rec."Quantity per") { Caption = 'Quantity per'; }
                field(expectedQuantity; Rec."Expected Quantity") { Caption = 'Expected Quantity'; }
                field(remainingQuantity; Rec."Remaining Quantity") { Caption = 'Remaining Quantity'; }
                field(dueDate; Rec."Due Date") { Caption = 'Due Date'; }
                field(locationCode; Rec."Location Code") { Caption = 'Location Code'; }
                field(routingLinkCode; Rec."Routing Link Code") { Caption = 'Routing Link Code'; }
                field(flushingMethod; Rec."Flushing Method") { Caption = 'Flushing Method'; }
                field(lastModifiedDateTime; Rec.SystemModifiedAt) { Caption = 'Last Modified'; }
            }
        }
    }
}
