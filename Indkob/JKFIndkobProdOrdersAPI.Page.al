// NEU-JKF Indkøb: fastlagte og frigivne produktionsordrer (kun læs). Beskrivelse i mails til planlægning.
page 50290 "JKF Indkob Prod. Orders API"
{
    PageType = API;
    Caption = 'JKF Indkob Prod. Orders API';
    APIPublisher = 'jkf';
    APIGroup = 'indkob';
    APIVersion = 'v1.0';
    EntityName = 'productionOrder';
    EntitySetName = 'productionOrders';
    SourceTable = "Production Order";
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
            repeater(Orders)
            {
                field(id; Rec.SystemId) { }
                field(status; Rec.Status) { }
                field(number; Rec."No.") { }
                field(description; Rec.Description) { }
                field(description2; Rec."Description 2") { }
                field(sourceType; Rec."Source Type") { }
                field(sourceNo; Rec."Source No.") { }
                field(quantity; Rec.Quantity) { }
                field(startingDate; Rec."Starting Date") { }
                field(endingDate; Rec."Ending Date") { }
                field(dueDate; Rec."Due Date") { }
                field(locationCode; Rec."Location Code") { }
                field(shortage; Rec.Shortage_EVAS) { }
                field(lastModifiedDateTime; Rec.SystemModifiedAt) { }
            }
        }
    }
}
