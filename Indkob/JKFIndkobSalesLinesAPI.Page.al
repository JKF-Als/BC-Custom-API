// NEU-JKF Indkøb: salgsordrelinjer (kun læs). Mails til salg går til den, der har oprettet ordren.
// createdByInitials læses fra salgshovedets felt 20020770 "ITI IIC Created By" (Advanced Intercompany)
// uden kompileringsafhængighed – samme opslag som "JKF Sales Order Created By API" (50272).
//   $filter=type eq 'Item' and no eq '63223007' and outstandingQuantity gt 0
page 50292 "JKF Indkob Sales Lines API"
{
    PageType = API;
    Caption = 'JKF Indkob Sales Lines API';
    APIPublisher = 'jkf';
    APIGroup = 'indkob';
    APIVersion = 'v1.0';
    EntityName = 'salesLine';
    EntitySetName = 'salesLines';
    SourceTable = "Sales Line";
    SourceTableView = where("Document Type" = const(Order));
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
            repeater(Lines)
            {
                field(id; Rec.SystemId) { }
                field(documentNo; Rec."Document No.") { }
                field(lineNo; Rec."Line No.") { }
                field(customerNo; Rec."Sell-to Customer No.") { }
                field(customerName; CustomerName) { }                         // Fra salgshovedet
                field(createdByInitials; CreatedByInitials) { }               // "Oprettet af" – initialer
                field(type; Rec.Type) { }
                field(no; Rec."No.") { }
                field(description; Rec.Description) { }
                field(locationCode; Rec."Location Code") { }
                field(quantity; Rec.Quantity) { }
                field(outstandingQuantity; Rec."Outstanding Quantity") { }
                field(unitOfMeasureCode; Rec."Unit of Measure Code") { }
                field(shipmentDate; Rec."Shipment Date") { }                  // Afsendelsesdato
                field(plannedShipmentDate; Rec."Planned Shipment Date") { }   // Planlagt afgang
                field(plannedDeliveryDate; Rec."Planned Delivery Date") { }
                field(requestedDeliveryDate; Rec."Requested Delivery Date") { }
                field(lastModifiedDateTime; Rec.SystemModifiedAt) { }
            }
        }
    }

    var
        SalesHeader: Record "Sales Header";
        CustomerName: Text[100];
        CreatedByInitials: Code[50];

    trigger OnAfterGetRecord()
    var
        HeaderRef: RecordRef;
    begin
        if SalesHeader."No." <> Rec."Document No." then begin
            if not SalesHeader.Get(Rec."Document Type", Rec."Document No.") then
                Clear(SalesHeader);
            CustomerName := SalesHeader."Sell-to Customer Name";
            Clear(CreatedByInitials);
            if SalesHeader."No." <> '' then begin
                HeaderRef.GetTable(SalesHeader);
                if HeaderRef.FieldExist(CreatedByFieldNo()) then
                    CreatedByInitials := CopyStr(Format(HeaderRef.Field(CreatedByFieldNo()).Value), 1, MaxStrLen(CreatedByInitials));
            end;
        end;
    end;

    local procedure CreatedByFieldNo(): Integer
    begin
        exit(20020770); // Sales Header."ITI IIC Created By" (Advanced Intercompany)
    end;
}
