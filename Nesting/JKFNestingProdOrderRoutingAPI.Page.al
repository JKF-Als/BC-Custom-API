// Ruteliner på produktionsordrer (skrivebeskyttet). Laseremner kendes på
// arbejdscenter 207, 307 og 410 (svar i pladenest/SPOERGSMAAL.md, spørgsmål 3).
//
// GET .../api/jkf/nesting/v1.0/companies({id})/nestingProdOrderRoutingLines?$filter=workCenterNo eq '207' or workCenterNo eq '307' or workCenterNo eq '410'
page 50362 "JKF Nesting Prod Order Routing"
{
    PageType = API;
    APIPublisher = 'jkf';
    APIGroup = 'nesting';
    APIVersion = 'v1.0';
    EntityName = 'nestingProdOrderRoutingLine';
    EntitySetName = 'nestingProdOrderRoutingLines';
    Caption = 'Nesting - ordreruter';
    SourceTable = "Prod. Order Routing Line";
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
                field(routingReferenceNo; Rec."Routing Reference No.") { Caption = 'Routing Reference No.'; }
                field(routingNo; Rec."Routing No.") { Caption = 'Routing No.'; }
                field(operationNo; Rec."Operation No.") { Caption = 'Operation No.'; }
                field(type; Rec.Type) { Caption = 'Type'; }
                field(no; Rec."No.") { Caption = 'No.'; }
                field(workCenterNo; Rec."Work Center No.") { Caption = 'Work Center No.'; }
                field(description; Rec.Description) { Caption = 'Description'; }
                field(routingStatus; Rec."Routing Status") { Caption = 'Routing Status'; }
                field(startingDate; Rec."Starting Date") { Caption = 'Starting Date'; }
                field(endingDate; Rec."Ending Date") { Caption = 'Ending Date'; }
                field(lastModifiedDateTime; Rec.SystemModifiedAt) { Caption = 'Last Modified'; }
            }
        }
    }
}
