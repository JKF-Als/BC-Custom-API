/// <summary>
/// Planlægningskladdens linjer som API.
/// GET  .../api/jkf/purchasing/v1.0/companies({id})/planningLines?$filter=journalBatchName eq 'AI' and vendorNo eq '5707'
/// PATCH .../planningLines({systemId})  { "acceptActionMessage": true }
/// Kun feltet acceptActionMessage kan ændres, og kun på linjer i kladden AI. Kladden MANKO er skrivebeskyttet.
/// </summary>
page 50213 "JKF Planning Lines API"
{
    PageType = API;
    APIPublisher = 'jkf';
    APIGroup = 'purchasing';
    APIVersion = 'v1.0';
    EntityName = 'planningLine';
    EntitySetName = 'planningLines';
    EntityCaption = 'Planning Line';
    EntitySetCaption = 'Planning Lines';
    SourceTable = "Requisition Line";
    ODataKeyFields = SystemId;
    DelayedInsert = true;
    InsertAllowed = false;
    DeleteAllowed = false;
    ModifyAllowed = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(id; Rec.SystemId) { Caption = 'Id'; Editable = false; }
                field(worksheetTemplateName; Rec."Worksheet Template Name") { Caption = 'Worksheet Template Name'; Editable = false; }
                field(journalBatchName; Rec."Journal Batch Name") { Caption = 'Journal Batch Name'; Editable = false; }
                field(lineNo; Rec."Line No.") { Caption = 'Line No.'; Editable = false; }
                field(type; Rec.Type) { Caption = 'Type'; Editable = false; }
                field(itemNo; Rec."No.") { Caption = 'No.'; Editable = false; }
                field(variantCode; Rec."Variant Code") { Caption = 'Variant Code'; Editable = false; }
                field(description; Rec.Description) { Caption = 'Description'; Editable = false; }
                field(locationCode; Rec."Location Code") { Caption = 'Location Code'; Editable = false; }
                field(vendorNo; Rec."Vendor No.") { Caption = 'Vendor No.'; Editable = false; }
                field(replenishmentSystem; Rec."Replenishment System") { Caption = 'Replenishment System'; Editable = false; }
                field(actionMessage; Rec."Action Message") { Caption = 'Action Message'; Editable = false; }
                field(acceptActionMessage; Rec."Accept Action Message") { Caption = 'Accept Action Message'; }
                field(originalQuantity; Rec."Original Quantity") { Caption = 'Original Quantity'; Editable = false; }
                field(quantity; Rec.Quantity) { Caption = 'Quantity'; Editable = false; }
                field(unitOfMeasureCode; Rec."Unit of Measure Code") { Caption = 'Unit of Measure Code'; Editable = false; }
                field(directUnitCost; Rec."Direct Unit Cost") { Caption = 'Direct Unit Cost'; Editable = false; }
                field(orderDate; Rec."Order Date") { Caption = 'Order Date'; Editable = false; }
                field(dueDate; Rec."Due Date") { Caption = 'Due Date'; Editable = false; }
                field(originalDueDate; Rec."Original Due Date") { Caption = 'Original Due Date'; Editable = false; }
                field(refOrderType; Rec."Ref. Order Type") { Caption = 'Ref. Order Type'; Editable = false; }
                field(refOrderNo; Rec."Ref. Order No.") { Caption = 'Ref. Order No.'; Editable = false; }
                field(refLineNo; Rec."Ref. Line No.") { Caption = 'Ref. Line No.'; Editable = false; }
                field(planningLineOrigin; Rec."Planning Line Origin") { Caption = 'Planning Line Origin'; Editable = false; }
                // Ekstra læsefelter (mankoliste): hvorfor er der behov?
                field(inventory; InventoryQty) { Caption = 'Inventory'; Editable = false; DecimalPlaces = 0 : 5; }
                field(safetyStockQuantity; SafetyStockQty) { Caption = 'Safety Stock Quantity'; Editable = false; DecimalPlaces = 0 : 5; }
                field(reorderPoint; ReorderPointQty) { Caption = 'Reorder Point'; Editable = false; DecimalPlaces = 0 : 5; }
                field(itemCategoryCode; ItemCategoryCode) { Caption = 'Item Category Code'; Editable = false; }
                field(purchaserCode; PurchaserCode) { Caption = 'Purchaser Code'; Editable = false; }
                field(lastModifiedDateTime; Rec.SystemModifiedAt) { Caption = 'Last Modified Date Time'; Editable = false; }
            }
        }
    }

    var
        InventoryQty: Decimal;
        SafetyStockQty: Decimal;
        ReorderPointQty: Decimal;
        ItemCategoryCode: Code[20];
        PurchaserCode: Code[20];

    trigger OnAfterGetRecord()
    begin
        CalcExtraFields();
    end;

    trigger OnModifyRecord(): Boolean
    var
        PlanningApiMgt: Codeunit "JKF Planning API Mgt.";
    begin
        PlanningApiMgt.CheckLineModifyAllowed(Rec."Worksheet Template Name", Rec."Journal Batch Name");
        exit(true);
    end;

    /// <summary>
    /// Beholdning på linjens lokation (og variant). Sikkerhedslager og genbestillingspunkt tages fra
    /// lagerenheden (SKU), hvis den findes, ellers fra varekortet – samme kilde som planberegningen bruger.
    /// </summary>
    local procedure CalcExtraFields()
    var
        Item: Record Item;
        SKU: Record "Stockkeeping Unit";
        Vendor: Record Vendor;
    begin
        Clear(InventoryQty);
        Clear(SafetyStockQty);
        Clear(ReorderPointQty);
        ItemCategoryCode := Rec."Item Category Code";
        PurchaserCode := '';

        if (Rec.Type = Rec.Type::Item) and (Rec."No." <> '') then
            if Item.Get(Rec."No.") then begin
                Item.SetRange("Location Filter", Rec."Location Code");
                Item.SetRange("Variant Filter", Rec."Variant Code");
                Item.CalcFields(Inventory);
                InventoryQty := Item.Inventory;
                if ItemCategoryCode = '' then
                    ItemCategoryCode := Item."Item Category Code";
                if SKU.Get(Rec."Location Code", Rec."No.", Rec."Variant Code") then begin
                    SafetyStockQty := SKU."Safety Stock Quantity";
                    ReorderPointQty := SKU."Reorder Point";
                end else begin
                    SafetyStockQty := Item."Safety Stock Quantity";
                    ReorderPointQty := Item."Reorder Point";
                end;
            end;

        if Rec."Vendor No." <> '' then
            if Vendor.Get(Rec."Vendor No.") then
                PurchaserCode := Vendor."Purchaser Code";
    end;
}

/// <summary>
/// Planlægningskladdenavne som API med to bundne handlinger.
/// POST .../api/jkf/purchasing/v1.0/companies({id})/planningBatches({systemId})/Microsoft.NAV.calculatePlan
///      { "vendorFilter": "5707", "locationFilter": "JKF", "startDate": "2026-11-20", "endDate": "2026-12-04" }
/// POST .../planningBatches({systemId})/Microsoft.NAV.carryOutAcceptedPurchaseLines   (kun AI)
/// POST .../planningBatches({systemId})/Microsoft.NAV.clearLines                      (kun MANKO)
/// </summary>
page 50214 "JKF Planning Batches API"
{
    PageType = API;
    APIPublisher = 'jkf';
    APIGroup = 'purchasing';
    APIVersion = 'v1.0';
    EntityName = 'planningBatch';
    EntitySetName = 'planningBatches';
    EntityCaption = 'Planning Batch';
    EntitySetCaption = 'Planning Batches';
    SourceTable = "Requisition Wksh. Name";
    ODataKeyFields = SystemId;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Batches)
            {
                field(id; Rec.SystemId) { Caption = 'Id'; }
                field(worksheetTemplateName; Rec."Worksheet Template Name") { Caption = 'Worksheet Template Name'; }
                field(name; Rec.Name) { Caption = 'Name'; }
                field(description; Rec.Description) { Caption = 'Description'; }
            }
        }
    }

    /// <summary>Beregn totalplan (regenerativ) for varer hos de angivne kreditorer. Udfører IKKE aktionsmeddelelser.</summary>
    [ServiceEnabled]
    procedure calculatePlan(var ActionContext: WebServiceActionContext; vendorFilter: Text; locationFilter: Text; startDate: Date; endDate: Date)
    var
        PlanningApiMgt: Codeunit "JKF Planning API Mgt.";
    begin
        PlanningApiMgt.CalculatePlan(Rec, vendorFilter, locationFilter, startDate, endDate);
        SetActionResult(ActionContext);
    end;

    /// <summary>Udfør aktionsmeddelelser for linjer med acceptActionMessage = true. Laver kun købsordrer.</summary>
    [ServiceEnabled]
    procedure carryOutAcceptedPurchaseLines(var ActionContext: WebServiceActionContext)
    var
        PlanningApiMgt: Codeunit "JKF Planning API Mgt.";
    begin
        PlanningApiMgt.CarryOutAcceptedPurchaseLines(Rec);
        SetActionResult(ActionContext);
    end;

    /// <summary>Slet alle linjer i kladden. Kun tilladt for MANKO (køres én gang før dagens beregninger).</summary>
    [ServiceEnabled]
    procedure clearLines(var ActionContext: WebServiceActionContext)
    var
        PlanningApiMgt: Codeunit "JKF Planning API Mgt.";
    begin
        PlanningApiMgt.ClearLines(Rec);
        SetActionResult(ActionContext);
    end;

    local procedure SetActionResult(var ActionContext: WebServiceActionContext)
    begin
        ActionContext.SetObjectType(ObjectType::Page);
        ActionContext.SetObjectId(Page::"JKF Planning Batches API");
        ActionContext.AddEntityKey(Rec.FieldNo(SystemId), Rec.SystemId);
        ActionContext.SetResultCode(WebServiceActionResultCode::Updated);
    end;
}

/// <summary>
/// Logik bag planlægnings-API'et. Sikkerhedsregler håndhæves her og ikke kun i assistentens prompt:
/// - kun kladderne AI (indkøbsforslag) og MANKO (mankoliste, ren læsekladde)
/// - beregning kræver et kreditorfilter (aldrig alle varer)
/// - udførsel kun for AI; laver kun købsordrer og afviser, hvis accepterede linjer ikke er køb
/// - MANKO: højst 25 kreditorer adskilt af |, linjer kan ikke ændres eller udføres, Accepter = false
/// </summary>
codeunit 50215 "JKF Planning API Mgt."
{
    var
        AiBatchName: Label 'AI', Locked = true;
        MankoBatchName: Label 'MANKO', Locked = true;
        BatchNotAllowedErr: Label 'Kun planlægningskladderne %1 og %2 må bruges via API. Fik %3.', Comment = '%1 = AI, %2 = MANKO, %3 = anvendt kladde';
        OnlyBatchAllowedErr: Label 'Denne handling er kun tilladt for planlægningskladden %1. Fik %2.', Comment = '%1 = tilladt kladde, %2 = anvendt kladde';
        MankoReadOnlyErr: Label 'Planlægningskladden %1 er skrivebeskyttet. Linjerne kan kun læses.', Comment = '%1 = MANKO';
        MankoVendorFilterErr: Label 'Kreditorfilteret for %1 skal være en liste af kreditornumre adskilt af | (fx 5083|5201|5322). Jokertegn, intervaller og andre filtertegn er ikke tilladt. Fejl i: "%2".', Comment = '%1 = MANKO, %2 = filterdel';
        MankoTooManyVendorsErr: Label 'Højst %1 kreditorer pr. kald for %2. Fik %3.', Comment = '%1 = max, %2 = MANKO, %3 = antal';
        VendorFilterRequiredErr: Label 'Kreditorfilter skal udfyldes. Beregning for alle varer er ikke tilladt via API.';
        DatesInvalidErr: Label 'Startdato og slutdato skal udfyldes, og slutdato skal ligge efter startdato.';
        HorizonTooLongErr: Label 'Planlægningsperioden må højst være %1 dage.', Comment = '%1 = antal dage';
        NothingAcceptedErr: Label 'Der er ingen linjer med Accepter aktionsmeddelelse i kladden %1.', Comment = '%1 = kladde';
        NonPurchaseAcceptedErr: Label 'Der er accepterede linjer, som ikke er køb (fx produktion eller overførsel). Kun købslinjer må udføres via API.';
        MaxHorizonDays: Integer;
        MaxMankoVendors: Integer;

    procedure GetMankoBatchName(): Code[10]
    begin
        exit(MankoBatchName);
    end;

    procedure IsMankoBatch(BatchName: Code[10]): Boolean
    begin
        exit(BatchName = MankoBatchName);
    end;

    procedure CheckBatchAllowed(TemplateName: Code[10]; BatchName: Code[10])
    begin
        if not (BatchName in [AiBatchName, MankoBatchName]) then
            Error(BatchNotAllowedErr, AiBatchName, MankoBatchName, BatchName);
    end;

    /// <summary>PATCH på planningLines: kun AI. MANKO er skrivebeskyttet.</summary>
    procedure CheckLineModifyAllowed(TemplateName: Code[10]; BatchName: Code[10])
    begin
        if IsMankoBatch(BatchName) then
            Error(MankoReadOnlyErr, MankoBatchName);
        CheckOnlyBatch(BatchName, AiBatchName);
    end;

    local procedure CheckOnlyBatch(BatchName: Code[10]; AllowedName: Code[10])
    begin
        if BatchName <> AllowedName then
            Error(OnlyBatchAllowedErr, AllowedName, BatchName);
    end;

    local procedure CheckMankoVendorFilter(VendorFilter: Text)
    var
        Parts: List of [Text];
        Part: Text;
    begin
        MaxMankoVendors := 25;
        Parts := VendorFilter.Split('|');
        if Parts.Count() > MaxMankoVendors then
            Error(MankoTooManyVendorsErr, MaxMankoVendors, MankoBatchName, Parts.Count());
        foreach Part in Parts do begin
            Part := DelChr(Part, '<>', ' ');
            if (Part = '') or (StrLen(Part) > 20) or (DelChr(Part, '=', '*?.<>&=()@%''') <> Part) then
                Error(MankoVendorFilterErr, MankoBatchName, Part);
        end;
    end;

    /// <summary>
    /// Sæt Accepter aktionsmeddelelse = false på alle MANKO-linjer. Subscriberen i codeunit 50217
    /// gør det også ved hver Insert/Modify; dette er en ekstra sikring efter beregningen.
    /// </summary>
    local procedure ResetAcceptActionMessage(ReqWkshName: Record "Requisition Wksh. Name")
    var
        RequisitionLine: Record "Requisition Line";
    begin
        RequisitionLine.SetRange("Worksheet Template Name", ReqWkshName."Worksheet Template Name");
        RequisitionLine.SetRange("Journal Batch Name", ReqWkshName.Name);
        RequisitionLine.SetRange("Accept Action Message", true);
        if not RequisitionLine.IsEmpty() then
            RequisitionLine.ModifyAll("Accept Action Message", false);
    end;

    /// <summary>Slet alle linjer (inkl. komponenter, ruter og sporing via OnDelete) og fejlloggen i MANKO.</summary>
    procedure ClearLines(ReqWkshName: Record "Requisition Wksh. Name")
    var
        RequisitionLine: Record "Requisition Line";
        PlanningErrorLog: Record "Planning Error Log";
    begin
        CheckOnlyBatch(ReqWkshName.Name, MankoBatchName);

        RequisitionLine.SetRange("Worksheet Template Name", ReqWkshName."Worksheet Template Name");
        RequisitionLine.SetRange("Journal Batch Name", ReqWkshName.Name);
        if RequisitionLine.FindSet() then
            repeat
                RequisitionLine.Delete(true);
            until RequisitionLine.Next() = 0;

        PlanningErrorLog.SetRange("Worksheet Template Name", ReqWkshName."Worksheet Template Name");
        PlanningErrorLog.SetRange("Journal Batch Name", ReqWkshName.Name);
        PlanningErrorLog.DeleteAll();
    end;

    procedure CalculatePlan(ReqWkshName: Record "Requisition Wksh. Name"; VendorFilter: Text; LocationFilter: Text; StartDate: Date; EndDate: Date)
    var
        Item: Record Item;
        PlanningErrorLog: Record "Planning Error Log";
        CalculatePlanPlanWksh: Report "Calculate Plan - Plan. Wksh.";
    begin
        CheckBatchAllowed(ReqWkshName."Worksheet Template Name", ReqWkshName.Name);
        if DelChr(VendorFilter, '=', ' ') = '' then
            Error(VendorFilterRequiredErr);
        if IsMankoBatch(ReqWkshName.Name) then begin
            VendorFilter := DelChr(VendorFilter, '=', ' ');
            CheckMankoVendorFilter(VendorFilter);
        end;
        if (StartDate = 0D) or (EndDate = 0D) or (EndDate < StartDate) then
            Error(DatesInvalidErr);
        MaxHorizonDays := 62;
        if EndDate - StartDate > MaxHorizonDays then
            Error(HorizonTooLongErr, MaxHorizonDays);

        Item.SetFilter("Vendor No.", VendorFilter);
        if LocationFilter <> '' then
            Item.SetFilter("Location Filter", LocationFilter);

        // Rapporten spørger med Confirm, hvis der ligger en fejllog fra en tidligere kørsel.
        // Confirm fejler i API-kald, så loggen ryddes først (= svaret "Nej", start forfra).
        PlanningErrorLog.SetRange("Worksheet Template Name", ReqWkshName."Worksheet Template Name");
        PlanningErrorLog.SetRange("Journal Batch Name", ReqWkshName.Name);
        PlanningErrorLog.DeleteAll();

        CalculatePlanPlanWksh.SetTemplAndWorksheet(ReqWkshName."Worksheet Template Name", ReqWkshName.Name, true);
        CalculatePlanPlanWksh.InitializeRequest(StartDate, EndDate, false);
        CalculatePlanPlanWksh.SetTableView(Item);
        CalculatePlanPlanWksh.UseRequestPage(false);
        CalculatePlanPlanWksh.RunModal();

        if IsMankoBatch(ReqWkshName.Name) then
            ResetAcceptActionMessage(ReqWkshName);
    end;

    procedure CarryOutAcceptedPurchaseLines(ReqWkshName: Record "Requisition Wksh. Name")
    var
        RequisitionLine: Record "Requisition Line";
        CarryOutActionMsgPlan: Report "Carry Out Action Msg. - Plan.";
    begin
        // Kun AI. MANKO afvises her og igen i rapporten (codeunit 50217), også fra BC-klienten.
        if IsMankoBatch(ReqWkshName.Name) then
            Error(MankoReadOnlyErr, MankoBatchName);
        CheckOnlyBatch(ReqWkshName.Name, AiBatchName);

        RequisitionLine.SetRange("Worksheet Template Name", ReqWkshName."Worksheet Template Name");
        RequisitionLine.SetRange("Journal Batch Name", ReqWkshName.Name);
        RequisitionLine.SetRange("Accept Action Message", true);
        if RequisitionLine.IsEmpty() then
            Error(NothingAcceptedErr, ReqWkshName.Name);

        RequisitionLine.SetFilter("Replenishment System", '<>%1', RequisitionLine."Replenishment System"::Purchase);
        if not RequisitionLine.IsEmpty() then
            Error(NonPurchaseAcceptedErr);
        RequisitionLine.SetRange("Replenishment System");

        RequisitionLine.FindFirst();
        CarryOutActionMsgPlan.SetReqWkshLine(RequisitionLine);
        // InitializeRequest2 tager Option-parametre (kontrolleret mod Base App 28.5), derfor AsInteger().
        CarryOutActionMsgPlan.InitializeRequest2(
            Enum::"Planning Create Prod. Order"::" ".AsInteger(),
            Enum::"Planning Create Purchase Order"::"Make Purch. Orders".AsInteger(),
            Enum::"Planning Create Transfer Order"::" ".AsInteger(),
            Enum::"Planning Create Assembly Order"::" ".AsInteger(),
            '', '', '', '');
        CarryOutActionMsgPlan.UseRequestPage(false);
        CarryOutActionMsgPlan.RunModal();
    end;
}

/// <summary>
/// Tildeles assistentens app-bruger sammen med jeres almindelige planlægnings-/indkøbsrettigheder
/// (beregning og udførsel rører mange standardtabeller, som ikke er med her).
/// </summary>
permissionset 50216 "JKF PLAN API"
{
    Assignable = true;
    Caption = 'JKF Planning Worksheet API';

    Permissions =
        tabledata "Requisition Line" = RIMD,
        tabledata "Requisition Wksh. Name" = R,
        tabledata "Planning Error Log" = RD,
        page "JKF Planning Lines API" = X,
        page "JKF Planning Batches API" = X,
        codeunit "JKF Planning API Mgt." = X;
}
