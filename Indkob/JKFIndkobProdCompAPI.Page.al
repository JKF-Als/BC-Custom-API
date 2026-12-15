// NEU-JKF Indkøb: produktionsordrekomponenter på fastlagte og frigivne ordrer (kun læs).
// Bruges til mails til planlægning (Fastlagt/Frigivet-skabelonen).
//   $filter=itemNo eq '63223007' and remainingQuantity gt 0
page 50289 "JKF Indkob Prod. Comp. API"
{
    PageType = API;
    Caption = 'JKF Indkob Prod. Comp. API';
    APIPublisher = 'jkf';
    APIGroup = 'indkob';
    APIVersion = 'v1.0';
    EntityName = 'prodOrderComponent';
    EntitySetName = 'prodOrderComponents';
    SourceTable = "Prod. Order Component";
    SourceTableView = where(Status = filter("Firm Planned" | Released));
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
            repeater(Components)
            {
                field(id; Rec.SystemId) { }
                field(status; Rec.Status) { }
                field(prodOrderNo; Rec."Prod. Order No.") { }
                field(prodOrderLineNo; Rec."Prod. Order Line No.") { }
                field(lineNo; Rec."Line No.") { }
                field(itemNo; Rec."Item No.") { }
                field(description; Rec.Description) { }
                field(locationCode; Rec."Location Code") { }
                field(dueDate; Rec."Due Date") { }
                field(quantityPer; Rec."Quantity per") { }
                field(expectedQuantity; Rec."Expected Quantity") { }
                field(remainingQuantity; Rec."Remaining Quantity") { }
                field(unitOfMeasureCode; Rec."Unit of Measure Code") { }
                field(shortage; Rec.Shortage_EVAS) { }
                field(prodOrderDescription; ProdOrderDescription) { }   // Fra produktionsordren
                field(prodOrderDueDate; ProdOrderDueDate) { }
            }
        }
    }

    var
        ProdOrder: Record "Production Order";
        ProdOrderDescription: Text[100];
        ProdOrderDueDate: Date;

    trigger OnAfterGetRecord()
    begin
        if (ProdOrder.Status <> Rec.Status) or (ProdOrder."No." <> Rec."Prod. Order No.") then
            if not ProdOrder.Get(Rec.Status, Rec."Prod. Order No.") then
                Clear(ProdOrder);
        ProdOrderDescription := ProdOrder.Description;
        ProdOrderDueDate := ProdOrder."Due Date";
    end;
}
