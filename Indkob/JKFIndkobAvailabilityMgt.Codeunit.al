// Beregning til mankoliste-API'en (side 50295).
// Svarer til rapport 707 "Inventory - Availability Plan" (CalcNeed, uden lagerenheder):
//   periode 1 = alt før startdatoen, periode 2–7 = startdato + n × periodelængde, periode 8 = resten.
//   Bruttobehov og fastlagt tilgang fra codeunit "Available to Promise", planlagt tilgang fra
//   "Planning Receipt (Qty.)" + planlagte produktionsordrer – præcis som rapporten.
// Læser kun. Ændrer intet i BC.
codeunit 50284 "JKF Indkob Availability Mgt."
{
    Access = Internal;

    var
        PeriodStart: array[9] of Date;
        HasDemand: Dictionary of [Code[20], Boolean];
        MissingFilterErr: Label 'Angiv vendorFilter eller itemFilter, fx $filter=vendorFilter eq ''5083|5201''.';
        BadListErr: Label '%1 må kun indeholde numre adskilt af |. Fik: %2', Comment = '%1 = parameter, %2 = værdi';
        TooManyErr: Label '%1 indeholder %2 numre. Højst %3 pr. kald – del listen op.', Comment = '%1 = parameter, %2 = antal, %3 = maks.';
        TooManyItemsErr: Label 'Filtret giver %1 varer. Højst %2 pr. kald – brug færre kreditorer.', Comment = '%1 = antal, %2 = maks.';
        BadPeriodErr: Label 'periodLength skal være en datoformel som 1W, 2W, 1M eller 5D. Fik: %1', Comment = '%1 = værdi';

    procedure Fill(var Buffer: Record "JKF Indkob Avail. Buffer")
    var
        Item: Record Item;
        TempParams: Record "JKF Indkob Avail. Buffer" temporary;
        PeriodFormula: DateFormula;
        i: Integer;
    begin
        ReadParameters(Buffer, TempParams);
        if not Evaluate(PeriodFormula, '<' + TempParams."Period Length" + '>') then
            Error(BadPeriodErr, TempParams."Period Length");

        PeriodStart[1] := 0D;
        PeriodStart[2] := TempParams."Start Date";
        for i := 2 to 7 do
            PeriodStart[i + 1] := CalcDate(PeriodFormula, PeriodStart[i]);
        PeriodStart[9] := DMY2Date(31, 12, 9999);

        if TempParams."Vendor Filter" <> '' then
            Item.SetFilter("Vendor No.", TempParams."Vendor Filter");
        if TempParams."Item Filter" <> '' then
            Item.SetFilter("No.", TempParams."Item Filter");
        Item.SetRange(Blocked, false);
        Item.SetRange(Type, Item.Type::Inventory);
        if Item.Count() > MaxItems() then
            Error(TooManyItemsErr, Item.Count(), MaxItems());

        if TempParams."Only Shortage" then
            BuildDemandSet();

        Item.SetLoadFields("No.", Description, "Vendor No.", "Lead Time Calculation", Planner_EVM,
            "Item Category Code", "Base Unit of Measure", "Reorder Point", "Safety Stock Quantity");
        if Item.FindSet() then
            repeat
                if NeedsCalculation(Item, TempParams) then
                    CalcItem(Item, TempParams, Buffer);
            until Item.Next() = 0;
    end;

    // Hurtigt fravalg (kun onlyShortage): en vare uden åbent behov og uden negativt lager kan aldrig
    // få en negativ saldo, så de 8 periodeberegninger springes over. Behovet findes med én gennemgang
    // af de åbne behovslinjer i stedet for FlowField-beregninger pr. vare.
    // Har varen behov, men dækker lageret allerede hele behovet (alle datoer), kan saldoen heller ikke
    // gå under 0 – tilgange kan kun løfte den. Det koster én beregning i stedet for otte.
    local procedure NeedsCalculation(var Item: Record Item; TempParams: Record "JKF Indkob Avail. Buffer" temporary): Boolean
    var
        AvailToPromise: Codeunit "Available to Promise";
    begin
        if not TempParams."Only Shortage" then
            exit(true);
        Item.SetFilter("Location Filter", TempParams."Location Filter");
        Item.SetRange("Variant Filter");
        Item.SetRange("Date Filter");
        Item.CalcFields(Inventory);
        if Item.Inventory < 0 then
            exit(true);
        if not HasDemand.ContainsKey(Item."No.") then
            exit(false);
        exit(AvailToPromise.CalcGrossRequirement(Item) > Item.Inventory);
    end;

    // Varer med åbent behov – samme kilder som bruttobehovet i "Available to Promise".
    local procedure BuildDemandSet()
    var
        ProdOrderComp: Record "Prod. Order Component";
        SalesLine: Record "Sales Line";
        PurchLine: Record "Purchase Line";
        TransferLine: Record "Transfer Line";
        JobPlanningLine: Record "Job Planning Line";
        AssemblyLine: Record "Assembly Line";
        PlanningComp: Record "Planning Component";
    begin
        Clear(HasDemand);

        ProdOrderComp.SetFilter(Status, '%1|%2|%3', ProdOrderComp.Status::Planned, ProdOrderComp.Status::"Firm Planned", ProdOrderComp.Status::Released);
        ProdOrderComp.SetFilter("Remaining Qty. (Base)", '<>0');
        ProdOrderComp.SetLoadFields("Item No.");
        if ProdOrderComp.FindSet() then
            repeat
                AddDemand(ProdOrderComp."Item No.");
            until ProdOrderComp.Next() = 0;

        SalesLine.SetRange("Document Type", SalesLine."Document Type"::Order);
        SalesLine.SetRange(Type, SalesLine.Type::Item);
        SalesLine.SetFilter("Outstanding Qty. (Base)", '<>0');
        SalesLine.SetLoadFields("No.");
        if SalesLine.FindSet() then
            repeat
                AddDemand(SalesLine."No.");
            until SalesLine.Next() = 0;

        PurchLine.SetRange("Document Type", PurchLine."Document Type"::"Return Order");
        PurchLine.SetRange(Type, PurchLine.Type::Item);
        PurchLine.SetFilter("Outstanding Qty. (Base)", '<>0');
        PurchLine.SetLoadFields("No.");
        if PurchLine.FindSet() then
            repeat
                AddDemand(PurchLine."No.");
            until PurchLine.Next() = 0;

        TransferLine.SetFilter("Outstanding Qty. (Base)", '<>0');
        TransferLine.SetLoadFields("Item No.");
        if TransferLine.FindSet() then
            repeat
                AddDemand(TransferLine."Item No.");
            until TransferLine.Next() = 0;

        JobPlanningLine.SetRange(Status, JobPlanningLine.Status::Order);
        JobPlanningLine.SetRange(Type, JobPlanningLine.Type::Item);
        JobPlanningLine.SetFilter("Remaining Qty. (Base)", '<>0');
        JobPlanningLine.SetLoadFields("No.");
        if JobPlanningLine.FindSet() then
            repeat
                AddDemand(JobPlanningLine."No.");
            until JobPlanningLine.Next() = 0;

        AssemblyLine.SetRange("Document Type", AssemblyLine."Document Type"::Order);
        AssemblyLine.SetRange(Type, AssemblyLine.Type::Item);
        AssemblyLine.SetFilter("Remaining Quantity (Base)", '<>0');
        AssemblyLine.SetLoadFields("No.");
        if AssemblyLine.FindSet() then
            repeat
                AddDemand(AssemblyLine."No.");
            until AssemblyLine.Next() = 0;

        PlanningComp.SetFilter("Expected Quantity (Base)", '<>0');
        PlanningComp.SetLoadFields("Item No.");
        if PlanningComp.FindSet() then
            repeat
                AddDemand(PlanningComp."Item No.");
            until PlanningComp.Next() = 0;
    end;

    local procedure AddDemand(ItemNo: Code[20])
    begin
        if (ItemNo <> '') and not HasDemand.ContainsKey(ItemNo) then
            HasDemand.Add(ItemNo, true);
    end;

    local procedure CalcItem(Item: Record Item; TempParams: Record "JKF Indkob Avail. Buffer" temporary; var Buffer: Record "JKF Indkob Avail. Buffer")
    var
        AvailToPromise: Codeunit "Available to Promise";
        GrossReq: array[8] of Decimal;
        SchedReceipt: array[8] of Decimal;
        PlanReceipt: array[8] of Decimal;
        PlanRelease: array[8] of Decimal;
        Balance: array[8] of Decimal;
        PlannedOrderReleaseQty: Decimal;
        HasMovement: Boolean;
        FirstShortage: Integer;
        Lowest: Decimal;
        i: Integer;
    begin
        FirstShortage := 0;
        Lowest := 0;
        Item.SetFilter("Location Filter", TempParams."Location Filter");
        Item.SetRange("Variant Filter");
        Item.SetRange("Date Filter");
        Item.CalcFields(Inventory);
        HasMovement := Item.Inventory <> 0;

        for i := 1 to 8 do begin
            Item.SetRange("Date Filter", PeriodStart[i], PeriodStart[i + 1] - 1);
            GrossReq[i] := AvailToPromise.CalcGrossRequirement(Item);
            SchedReceipt[i] := AvailToPromise.CalcScheduledReceipt(Item);
            Item.CalcFields("Planning Receipt (Qty.)", "Planning Release (Qty.)");
            PlannedOrderReleaseQty := Item.CalcPlannedOrderReceiptQty();
            SchedReceipt[i] := SchedReceipt[i] - PlannedOrderReleaseQty;
            PlanReceipt[i] := Item."Planning Receipt (Qty.)" + PlannedOrderReleaseQty;
            PlanRelease[i] := Item."Planning Release (Qty.)" + PlannedOrderReleaseQty;

            if i = 1 then
                Balance[1] := Item.Inventory - GrossReq[1] + SchedReceipt[1] + PlanReceipt[1]
            else
                Balance[i] := Balance[i - 1] - GrossReq[i] + SchedReceipt[i] + PlanReceipt[i];

            if (GrossReq[i] <> 0) or (SchedReceipt[i] <> 0) or (PlanReceipt[i] <> 0) or (PlanRelease[i] <> 0) then
                HasMovement := true;
            if (Balance[i] < 0) and (FirstShortage = 0) then
                FirstShortage := i;
            if (i = 1) or (Balance[i] < Lowest) then
                Lowest := Balance[i];
        end;

        // Samme udvalg som rapporten (vis kun varer med lager eller bevægelser) – og evt. kun manko.
        if not HasMovement then
            exit;
        if TempParams."Only Shortage" and (FirstShortage = 0) then
            exit;

        for i := 1 to 8 do begin
            Buffer.Init();
            CopyItemFields(Item, TempParams, Buffer);
            Buffer."Period No." := i;
            Buffer."Period Start" := PeriodStart[i];
            if i < 8 then
                Buffer."Period End" := PeriodStart[i + 1] - 1;
            Buffer."Gross Requirement" := GrossReq[i];
            Buffer."Scheduled Receipt" := SchedReceipt[i];
            Buffer."Planned Receipt" := PlanReceipt[i];
            Buffer."Projected Balance" := Balance[i];
            Buffer."Lowest Balance" := Lowest;
            Buffer."First Shortage Period" := FirstShortage;
            Buffer.Insert();
        end;
    end;

    local procedure CopyItemFields(Item: Record Item; TempParams: Record "JKF Indkob Avail. Buffer" temporary; var Buffer: Record "JKF Indkob Avail. Buffer")
    var
        Vendor: Record Vendor;
        PurchLine: Record "Purchase Line";
        PurchHeader: Record "Purchase Header";
    begin
        Buffer."Item No." := Item."No.";
        Buffer.Description := Item.Description;
        Buffer."Vendor No." := Item."Vendor No.";
        if Vendor.Get(Item."Vendor No.") then
            Buffer."Vendor Name" := Vendor.Name;
        Buffer."Lead Time Calculation" := CopyStr(Format(Item."Lead Time Calculation", 0, 9), 1, MaxStrLen(Buffer."Lead Time Calculation"));
        Buffer.Planner := Item.Planner_EVM;
        Buffer."Item Category Code" := Item."Item Category Code";
        Buffer."Base Unit of Measure" := Item."Base Unit of Measure";
        Buffer.Inventory := Item.Inventory;
        Buffer."Reorder Point" := Item."Reorder Point";
        Buffer."Safety Stock Quantity" := Item."Safety Stock Quantity";

        // Næste åbne købsordrelinje = tidligste forventede modtagelse
        PurchLine.SetRange("Document Type", PurchLine."Document Type"::Order);
        PurchLine.SetRange(Type, PurchLine.Type::Item);
        PurchLine.SetRange("No.", Item."No.");
        PurchLine.SetFilter("Outstanding Quantity", '>0');
        if TempParams."Location Filter" <> '' then
            PurchLine.SetFilter("Location Code", TempParams."Location Filter");
        PurchLine.SetLoadFields("Document No.", "Line No.", "Expected Receipt Date", "Promised Receipt Date", "Outstanding Quantity");
        if PurchLine.FindSet() then
            repeat
                Buffer."Open Purch. Lines" += 1;
                if (Buffer."Next Purch. Order No." = '') or (PurchLine."Expected Receipt Date" < Buffer."Next Purch. Expected Date") then begin
                    Buffer."Next Purch. Order No." := PurchLine."Document No.";
                    Buffer."Next Purch. Line No." := PurchLine."Line No.";
                    Buffer."Next Purch. Expected Date" := PurchLine."Expected Receipt Date";
                    Buffer."Next Purch. Confirmed Date" := PurchLine."Promised Receipt Date";
                    Buffer."Next Purch. Outstanding Qty." := PurchLine."Outstanding Quantity";
                end;
            until PurchLine.Next() = 0;
        if (Buffer."Next Purch. Confirmed Date" = 0D) and (Buffer."Next Purch. Order No." <> '') then
            if PurchHeader.Get(PurchHeader."Document Type"::Order, Buffer."Next Purch. Order No.") then
                Buffer."Next Purch. Confirmed Date" := PurchHeader."Promised Receipt Date";

        Buffer."Vendor Filter" := TempParams."Vendor Filter";
        Buffer."Item Filter" := TempParams."Item Filter";
        Buffer."Start Date" := TempParams."Start Date";
        Buffer."Period Length" := TempParams."Period Length";
        Buffer."Location Filter" := TempParams."Location Filter";
        Buffer."Only Shortage" := TempParams."Only Shortage";
    end;

    // Læser parametrene fra API-kaldets $filter (eq). Værdierne skrives tilbage på hver række,
    // så rækkerne passer til de filtre, OData har sat.
    local procedure ReadParameters(var Buffer: Record "JKF Indkob Avail. Buffer"; var TempParams: Record "JKF Indkob Avail. Buffer" temporary)
    begin
        if Buffer.GetFilter("Vendor Filter") <> '' then
            TempParams."Vendor Filter" := Buffer.GetRangeMin("Vendor Filter");
        if Buffer.GetFilter("Item Filter") <> '' then
            TempParams."Item Filter" := Buffer.GetRangeMin("Item Filter");
        if (TempParams."Vendor Filter" = '') and (TempParams."Item Filter" = '') then
            Error(MissingFilterErr);
        CheckList('vendorFilter', TempParams."Vendor Filter", 80);
        CheckList('itemFilter', TempParams."Item Filter", 200);

        TempParams."Start Date" := Today();
        if Buffer.GetFilter("Start Date") <> '' then
            TempParams."Start Date" := Buffer.GetRangeMin("Start Date");

        TempParams."Period Length" := '1W';
        if Buffer.GetFilter("Period Length") <> '' then
            TempParams."Period Length" := Buffer.GetRangeMin("Period Length");

        if Buffer.GetFilter("Location Filter") <> '' then
            TempParams."Location Filter" := Buffer.GetRangeMin("Location Filter");

        TempParams."Only Shortage" := true;
        if Buffer.GetFilter("Only Shortage") <> '' then
            TempParams."Only Shortage" := Buffer.GetRangeMin("Only Shortage");
    end;

    // Kun numre adskilt af | – ingen *, .., <>, & osv., så et filter aldrig rammer alle varer.
    local procedure CheckList(ParamName: Text; Value: Text; MaxCount: Integer)
    var
        Parts: List of [Text];
        Part: Text;
        c: Integer;
    begin
        if Value = '' then
            exit;
        Parts := Value.Split('|');
        if Parts.Count() > MaxCount then
            Error(TooManyErr, ParamName, Parts.Count(), MaxCount);
        foreach Part in Parts do begin
            if (Part = '') or (StrLen(Part) > 20) then
                Error(BadListErr, ParamName, Value);
            for c := 1 to StrLen(Part) do
                if not (Part[c] in ['0' .. '9', 'A' .. 'Z', 'a' .. 'z', '-', '_', '.', '/']) then
                    Error(BadListErr, ParamName, Value);
            if Part.Contains('..') then
                Error(BadListErr, ParamName, Value);
        end;
    end;

    local procedure MaxItems(): Integer
    begin
        exit(5000);
    end;
}
