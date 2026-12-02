/// <summary>
/// Sikring af planlægningskladden MANKO (Lones mankoliste). MANKO er en ren læsekladde:
/// - Planberegningen i MANKO sletter kun MANKO's egne linjer, og beregninger i andre kladder
///   (fx AI) sletter ikke MANKO's linjer. Standard-BC sletter ellers varens planlægningslinjer
///   i ALLE kladder (Calc. Item Plan - Plan Wksh., procedure Code), så MANKO og AI ville slette
///   hinandens forslag.
/// - Alle MANKO-linjer gemmes altid med Accepter aktionsmeddelelse = false.
/// - Accepter aktionsmeddelelse kan ikke sættes til Ja på MANKO-linjer i BC-klienten.
/// - Udfør aktionsmeddelelser afvises for MANKO, også fra BC-klienten.
/// </summary>
codeunit 50217 "JKF Manko Planning Guard"
{
    var
        MankoCarryOutErr: Label 'Planlægningskladden %1 er en ren læsekladde (mankoliste). Aktionsmeddelelser må ikke udføres herfra.', Comment = '%1 = MANKO';
        MankoAcceptErr: Label 'Accepter aktionsmeddelelse kan ikke sættes på linjer i planlægningskladden %1 (mankoliste, må ikke føres ud).', Comment = '%1 = MANKO';

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Calc. Item Plan - Plan Wksh.", 'OnCodeOnAfterSetReqLineFilters', '', false, false)]
    local procedure ScopeDeleteOfExistingPlanningLines(var ReqLineExtern: Record "Requisition Line"; CurrTemplateName: Code[10]; CurrWorksheetName: Code[10]; var FromDate: Date; var ToDate: Date)
    var
        PlanningApiMgt: Codeunit "JKF Planning API Mgt.";
    begin
        if PlanningApiMgt.IsMankoBatch(CurrWorksheetName) then begin
            // Beregning i MANKO: rør kun MANKO's egne linjer.
            ReqLineExtern.SetRange("Worksheet Template Name", CurrTemplateName);
            ReqLineExtern.SetRange("Journal Batch Name", CurrWorksheetName);
        end else
            // Beregning i alle andre kladder (AI m.fl.): uændret, bortset fra at MANKO's linjer får lov at blive.
            ReqLineExtern.SetFilter("Journal Batch Name", '<>%1', PlanningApiMgt.GetMankoBatchName());
    end;

    [EventSubscriber(ObjectType::Table, Database::"Requisition Line", 'OnBeforeInsertEvent', '', false, false)]
    local procedure ForceNotAcceptedOnInsert(var Rec: Record "Requisition Line"; RunTrigger: Boolean)
    begin
        ForceNotAccepted(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"Requisition Line", 'OnBeforeModifyEvent', '', false, false)]
    local procedure ForceNotAcceptedOnModify(var Rec: Record "Requisition Line"; var xRec: Record "Requisition Line"; RunTrigger: Boolean)
    begin
        ForceNotAccepted(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"Requisition Line", 'OnAfterValidateEvent', 'Accept Action Message', false, false)]
    local procedure BlockAcceptOnValidate(var Rec: Record "Requisition Line"; var xRec: Record "Requisition Line"; CurrFieldNo: Integer)
    var
        PlanningApiMgt: Codeunit "JKF Planning API Mgt.";
    begin
        if Rec."Accept Action Message" and PlanningApiMgt.IsMankoBatch(Rec."Journal Batch Name") then
            Error(MankoAcceptErr, Rec."Journal Batch Name");
    end;

    [EventSubscriber(ObjectType::Report, Report::"Carry Out Action Msg. - Plan.", 'OnBeforeRequisitionLineOnAfterGetRecord', '', false, false)]
    local procedure BlockCarryOut(var RequisitionLine: Record "Requisition Line"; var CombineTransferOrders: Boolean)
    var
        PlanningApiMgt: Codeunit "JKF Planning API Mgt.";
    begin
        if PlanningApiMgt.IsMankoBatch(RequisitionLine."Journal Batch Name") then
            Error(MankoCarryOutErr, RequisitionLine."Journal Batch Name");
    end;

    local procedure ForceNotAccepted(var Rec: Record "Requisition Line")
    var
        PlanningApiMgt: Codeunit "JKF Planning API Mgt.";
    begin
        if Rec.IsTemporary() then
            exit;
        if Rec."Accept Action Message" and PlanningApiMgt.IsMankoBatch(Rec."Journal Batch Name") then
            Rec."Accept Action Message" := false;
    end;
}

/// <summary>
/// Opretter planlægningskladden MANKO ved installation/opgradering, i samme skabelon som kladden AI
/// (PLANLÆG.). Gør intet, hvis AI ikke findes eller MANKO allerede findes.
/// </summary>
codeunit 50218 "JKF Manko Batch Setup"
{
    Subtype = Install;

    var
        MankoDescriptionTxt: Label 'Lone – mankoliste (må ikke føres ud)', MaxLength = 50;

    trigger OnInstallAppPerCompany()
    begin
        CreateMankoBatch();
    end;

    procedure CreateMankoBatch()
    var
        AiBatch: Record "Requisition Wksh. Name";
        MankoBatch: Record "Requisition Wksh. Name";
        PlanningApiMgt: Codeunit "JKF Planning API Mgt.";
    begin
        AiBatch.SetRange(Name, 'AI');
        if not AiBatch.FindFirst() then
            exit;
        if MankoBatch.Get(AiBatch."Worksheet Template Name", PlanningApiMgt.GetMankoBatchName()) then
            exit;

        MankoBatch.Init();
        MankoBatch."Worksheet Template Name" := AiBatch."Worksheet Template Name";
        MankoBatch.Name := PlanningApiMgt.GetMankoBatchName();
        MankoBatch.Description := MankoDescriptionTxt;
        MankoBatch.Insert(true);
    end;
}

codeunit 50219 "JKF Manko Batch Upgrade"
{
    Subtype = Upgrade;

    trigger OnUpgradePerCompany()
    var
        MankoBatchSetup: Codeunit "JKF Manko Batch Setup";
    begin
        MankoBatchSetup.CreateMankoBatch();
    end;
}

/// <summary>
/// Tildeles brugeren bag Lones connector til mankolisten. Kun læs på forretningsdata;
/// skriveret kun på de planlægningstabeller, som planberegningen selv bruger.
/// Ingen ret på salgs-/købs-/produktionshoveder, så der hverken kan oprettes, frigives eller bogføres ordrer.
/// Sikkerhedsreglerne (kun MANKO, ingen udførsel) håndhæves desuden i koden.
/// Test i Robex_test: mangler planberegningen en tabel, nævner fejlen den – tilføj den så her med R.
/// </summary>
permissionset 50217 "JKF MANKO API"
{
    Assignable = true;
    Caption = 'JKF Mankoliste API (kun læs)';

    Permissions =
        // Læseret (kravspec afsnit 1.3)
        tabledata Item = R,
        tabledata "Purchase Line" = R,
        tabledata "Sales Line" = R,
        tabledata "Prod. Order Component" = R,
        tabledata "Requisition Wksh. Name" = R,
        tabledata "Req. Wksh. Template" = R,
        tabledata Vendor = R,
        tabledata "Stockkeeping Unit" = R,
        tabledata "Item Ledger Entry" = R,
        tabledata "Item Variant" = R,
        tabledata "Item Unit of Measure" = R,
        tabledata "Item Vendor" = R,
        tabledata Location = R,
        tabledata "Prod. Order Line" = R,
        tabledata "Production Order" = R,
        tabledata "Purchase Header" = R,
        tabledata "Sales Header" = R,
        tabledata "Transfer Line" = R,
        tabledata "Transfer Header" = R,
        tabledata "Assembly Header" = R,
        tabledata "Assembly Line" = R,
        tabledata "Job Planning Line" = R,
        tabledata "Service Line" = R,
        tabledata "Production Forecast Entry" = R,
        tabledata "Manufacturing Setup" = R,
        tabledata "Inventory Setup" = R,
        tabledata "Company Information" = R,
        tabledata "Planning Assignment" = R,
        // Planberegningens egne arbejdstabeller (kun planlægningskladden)
        tabledata "Requisition Line" = RIMD,
        tabledata "Planning Component" = RIMD,
        tabledata "Planning Routing Line" = RIMD,
        tabledata "Planning Error Log" = RIMD,
        tabledata "Reservation Entry" = RIMD,
        tabledata "Action Message Entry" = RIMD,
        tabledata "Untracked Planning Element" = RIMD,
        // Objekter
        page "JKF Planning Lines API" = X,
        page "JKF Planning Batches API" = X,
        codeunit "JKF Planning API Mgt." = X,
        codeunit "JKF Manko Planning Guard" = X,
        report "Calculate Plan - Plan. Wksh." = X;
}
