/// <summary>
/// Behandler én nesting-tilbagemelding (én skåret plade). Køres med Codeunit.Run fra
/// "JKF Nesting Feedback Mgt.", så alt rulles tilbage, hvis noget fejler.
///
/// For hver emnelinje:
///   1. Find den frigivne ordrelinje og dens skæreoperation (207/307/410).
///      Fastlagt ordre -> "Ordren er fastlagt" (behandl igen, når den er frigivet).
///   2. Afgang på skæreoperationen = hele stk af varen, der nu er skåret dele nok til.
///      En vare kan bestå af flere skæremaskinedele (Item Cutting Machine Part_EVAS), måske på
///      forskellige plader. Derfor regnes der på alt, der er meldt til ordrelinjen indtil nu.
///   3. Pladens forbrugte vægt fordeles på linjerne efter emnevægt og lægges som forbrug på
///      ordrens pladekomponent. Komponenter, der afløftes automatisk, får intet forbrug herfra.
/// Linjerne lægges i kladden PLADENEST (afgang og forbrug). Der bogføres ikke herfra.
/// </summary>
codeunit 50364 "JKF Nesting Feedback Post"
{
    TableNo = "JKF Nesting Sheet Report";
    Permissions = tabledata "JKF Nesting Sheet Report" = rm,
                  tabledata "JKF Nesting Sheet Report Line" = rm,
                  tabledata "Item Journal Template" = r,
                  tabledata "Item Journal Batch" = rim,
                  tabledata "Item Journal Line" = rim,
                  tabledata "Production Order" = r,
                  tabledata "Prod. Order Line" = r,
                  tabledata "Prod. Order Component" = r,
                  tabledata "Prod. Order Routing Line" = r,
                  tabledata "Item Cutting Machine Part_EVAS" = r;

    var
        BatchTok: Label 'PLADENEST', Locked = true;
        BatchDescTxt: Label 'pladenest (tilbagemelding fra skæremaskinen)';
        DocNoTok: Label 'NEST%1', Locked = true, Comment = '%1 = Løbenr.';
        CutWorkCentersTok: Label '207|307|410', Locked = true;
        NothingToDoErr: Label 'Der er ingen linjer at behandle på pladen %1.', Comment = '%1 = Plade-id';
        NoTemplateErr: Label 'Der findes ingen kladdetype af typen %1. Opret en, før tilbagemeldinger kan behandles.', Comment = '%1 = Afgang/Forbrug';
        QtyErr: Label 'Antal skal være større end 0.';
        FirmPlannedTxt: Label 'Ordre %1 er fastlagt. Frigiv den, og behandl tilbagemeldingen igen.', Comment = '%1 = Ordrenr.';
        NotFoundTxt: Label 'Ordre %1 findes ikke som frigivet ordre med vare %2.', Comment = '%1 = Ordrenr., %2 = Varenr.';
        CutOpFinishedTxt: Label 'Skæreoperationen (%1) på ordre %2 linje %3 er allerede færdigmeldt. Der lægges ingen afgang.', Comment = '%1 = Operationsnr., %2 = Ordrenr., %3 = Linjenr.';
        NoCutOpTxt: Label 'Ordre %1 linje %2 har ingen skæreoperation på %3.', Comment = '%1 = Ordrenr., %2 = Linjenr., %3 = Arbejdscentre';
        OutputTxt: Label 'Afgang %1 stk.', Comment = '%1 = Antal';
        WaitPartsTxt: Label 'Ingen afgang endnu: venter på flere dele til varen.';
        WhsePickTxt: Label ' Lokationen kræver pluk af pladen, så forbruget bogføres via pluk og ikke herfra.';
        AutoFlushTxt: Label ' Pladen afløftes automatisk på ordren, så forbruget er ikke lagt i kladden.';
        NotOnBomTxt: Label ' Pladen står ikke på ordrens komponenter. Forbruget er lagt på ordren alligevel.';
        ConsTxt: Label ' Forbrug %1 kg.', Comment = '%1 = Kg';
        SummaryTxt: Label '%1 af %2 linjer lagt i kladden %3. Afgang %4 stk, forbrug %5 kg.', Comment = '%1 = Linjer i kladde, %2 = Linjer i alt, %3 = Kladdenavn, %4 = Stk, %5 = Kg';

    trigger OnRun()
    begin
        ProcessReport(Rec);
    end;

    local procedure ProcessReport(var SheetReport: Record "JKF Nesting Sheet Report")
    var
        ReportLine: Record "JKF Nesting Sheet Report Line";
        ProdOrderLine: Record "Prod. Order Line";
        RoutingLine: Record "Prod. Order Routing Line";
        ProdOrderComp: Record "Prod. Order Component";
        NewLines: List of [Integer];
        Groups: Dictionary of [Text, Integer];
        GroupKey: Text;
        Note: Text;
        FirstLineNo: Integer;
        TotalWeight: Decimal;
        OutputQty: Decimal;
        ConsKg: Decimal;
        TotalOutput: Decimal;
        TotalKg: Decimal;
        InJournal: Integer;
        Total: Integer;
        OnBom: Boolean;
    begin
        if SheetReport."Document No." = '' then
            SheetReport."Document No." := CopyStr(StrSubstNo(DocNoTok, SheetReport."Entry No."), 1, MaxStrLen(SheetReport."Document No."));
        if SheetReport."Posting Date" = 0D then
            SheetReport."Posting Date" := Today();

        ReportLine.SetRange("Report Entry No.", SheetReport."Entry No.");
        ReportLine.SetFilter(Status, '<>%1', ReportLine.Status::InJournal);
        if ReportLine.IsEmpty() then
            Error(NothingToDoErr, SheetReport."Sheet Id");

        // 1. Tjek linjerne. Gode linjer markeres "I kladde" med det samme, så de tæller med i afgangen.
        //    Linjer, der allerede er i kladden fra en tidligere behandling, røres ikke.
        ReportLine.FindSet(true);
        repeat
            CheckLine(SheetReport, ReportLine);
            ReportLine.Modify();
            if ReportLine.Status = ReportLine.Status::InJournal then begin
                NewLines.Add(ReportLine."Line No.");
                GroupKey := ReportLine."Prod. Order No." + '|' + Format(ReportLine."Prod. Order Line No.");
                if not Groups.ContainsKey(GroupKey) then
                    Groups.Add(GroupKey, ReportLine."Line No.");
            end;
        until ReportLine.Next() = 0;

        // Pladens vægt fordeles på alle pladens linjer efter emnevægt.
        ReportLine.Reset();
        ReportLine.SetRange("Report Entry No.", SheetReport."Entry No.");
        ReportLine.CalcSums("Part Weight (kg)");
        TotalWeight := ReportLine."Part Weight (kg)";

        // 2. Én afgang og ét forbrug pr. ordrelinje (kun linjer, der kom i kladden nu).
        foreach GroupKey in Groups.Keys() do begin
            FirstLineNo := Groups.Get(GroupKey);
            ReportLine.Get(SheetReport."Entry No.", FirstLineNo);
            ProdOrderLine.Get(ProdOrderLine.Status::Released, ReportLine."Prod. Order No.", ReportLine."Prod. Order Line No.");
            FindCutOperation(SheetReport, ProdOrderLine, RoutingLine);

            OutputQty := CalcNewOutput(ProdOrderLine);
            if OutputQty > 0 then
                InsertOutputLine(SheetReport, ProdOrderLine, RoutingLine, OutputQty);

            Note := '';
            ConsKg := 0;
            if (TotalWeight > 0) and (SheetReport."Consumed Weight (kg)" > 0) and (SheetReport."Plate Item No." <> '') then begin
                OnBom := FindPlateComponent(SheetReport, ProdOrderLine, ProdOrderComp);
                if OnBom and (ProdOrderComp."Flushing Method" <> ProdOrderComp."Flushing Method"::Manual) then
                    Note := AutoFlushTxt
                else if PickRequired(ProdOrderLine, ProdOrderComp, OnBom) then
                    Note := WhsePickTxt
                else begin
                    ConsKg := SetGroupShares(SheetReport, ReportLine, NewLines, TotalWeight);
                    if ConsKg > 0 then begin
                        InsertConsumption(SheetReport, ProdOrderLine, ProdOrderComp, OnBom, ConsKg);
                        if not OnBom then
                            Note := NotOnBomTxt;
                        Note += StrSubstNo(ConsTxt, Format(ConsKg));
                    end;
                end;
            end;

            ReportLine.Get(SheetReport."Entry No.", FirstLineNo);
            ReportLine."Output Quantity" := OutputQty;
            if OutputQty > 0 then
                ReportLine."Result Text" := CopyStr(StrSubstNo(OutputTxt, Format(OutputQty)) + Note, 1, MaxStrLen(ReportLine."Result Text"))
            else
                ReportLine."Result Text" := CopyStr(WaitPartsTxt + Note, 1, MaxStrLen(ReportLine."Result Text"));
            ReportLine.Modify();
            TotalOutput += OutputQty;
            TotalKg += ConsKg;
        end;

        // 3. Status på pladen.
        ReportLine.Reset();
        ReportLine.SetRange("Report Entry No.", SheetReport."Entry No.");
        Total := ReportLine.Count();
        ReportLine.SetRange(Status, ReportLine.Status::InJournal);
        InJournal := ReportLine.Count();
        case true of
            InJournal = Total:
                SheetReport.Status := SheetReport.Status::Processed;
            InJournal = 0:
                SheetReport.Status := SheetReport.Status::Error;
            else
                SheetReport.Status := SheetReport.Status::Partly;
        end;
        SheetReport."Result Text" := CopyStr(StrSubstNo(SummaryTxt, InJournal, Total, BatchTok, Format(TotalOutput), Format(TotalKg)), 1, MaxStrLen(SheetReport."Result Text"));
        SheetReport."Processed At" := CurrentDateTime();
        SheetReport.Modify();
    end;

    local procedure CheckLine(SheetReport: Record "JKF Nesting Sheet Report"; var ReportLine: Record "JKF Nesting Sheet Report Line")
    var
        ProdOrder: Record "Production Order";
        ProdOrderLine: Record "Prod. Order Line";
        RoutingLine: Record "Prod. Order Routing Line";
    begin
        ReportLine."Result Text" := '';
        if ReportLine.Quantity <= 0 then begin
            SetLineStatus(ReportLine, ReportLine.Status::Error, QtyErr);
            exit;
        end;
        if not FindProdOrderLine(ReportLine, ProdOrderLine) then begin
            if ProdOrder.Get(ProdOrder.Status::"Firm Planned", ReportLine."Prod. Order No.") then
                SetLineStatus(ReportLine, ReportLine.Status::NeedsRelease, StrSubstNo(FirmPlannedTxt, ReportLine."Prod. Order No."))
            else
                SetLineStatus(ReportLine, ReportLine.Status::Error, StrSubstNo(NotFoundTxt, ReportLine."Prod. Order No.", ReportLine."Item No."));
            exit;
        end;
        ReportLine."Prod. Order Line No." := ProdOrderLine."Line No.";
        ReportLine."Item No." := ProdOrderLine."Item No.";
        if not FindCutOperation(SheetReport, ProdOrderLine, RoutingLine) then begin
            // En færdigmeldt skæreoperation ville få BC til at spørge "Vil du bogføre afgang for den færdige
            // operation?". Et API kan ikke svare på spørgsmål, så linjen får en fejl i stedet.
            RoutingLine.SetRange("Routing Status");
            if RoutingLine.FindFirst() then
                SetLineStatus(ReportLine, ReportLine.Status::Error,
                    StrSubstNo(CutOpFinishedTxt, RoutingLine."Operation No.", ProdOrderLine."Prod. Order No.", ProdOrderLine."Line No."))
            else
                SetLineStatus(ReportLine, ReportLine.Status::Error,
                    StrSubstNo(NoCutOpTxt, ProdOrderLine."Prod. Order No.", ProdOrderLine."Line No.", CutWorkCentersFilter(SheetReport)));
            exit;
        end;
        ReportLine.Status := ReportLine.Status::InJournal;
    end;

    local procedure SetLineStatus(var ReportLine: Record "JKF Nesting Sheet Report Line"; NewStatus: Enum "JKF Nesting Rep. Line Status"; Msg: Text)
    begin
        ReportLine.Status := NewStatus;
        ReportLine."Result Text" := CopyStr(Msg, 1, MaxStrLen(ReportLine."Result Text"));
    end;

    local procedure FindProdOrderLine(ReportLine: Record "JKF Nesting Sheet Report Line"; var ProdOrderLine: Record "Prod. Order Line"): Boolean
    begin
        ProdOrderLine.Reset();
        ProdOrderLine.SetRange(Status, ProdOrderLine.Status::Released);
        ProdOrderLine.SetRange("Prod. Order No.", ReportLine."Prod. Order No.");
        if ReportLine."Prod. Order Line No." <> 0 then begin
            ProdOrderLine.SetRange("Line No.", ReportLine."Prod. Order Line No.");
            exit(ProdOrderLine.FindFirst());
        end;
        if ReportLine."Item No." <> '' then
            ProdOrderLine.SetRange("Item No.", ReportLine."Item No.")
        else
            ProdOrderLine.SetRange("Item No.", CopyStr(ReportLine."Part No.", 1, MaxStrLen(ProdOrderLine."Item No.")));
        if ProdOrderLine.FindFirst() then
            exit(true);
        // Ukendt vare, men ordren har kun én linje: brug den.
        ProdOrderLine.SetRange("Item No.");
        if ProdOrderLine.Count() <> 1 then
            exit(false);
        exit(ProdOrderLine.FindFirst());
    end;

    local procedure FindCutOperation(SheetReport: Record "JKF Nesting Sheet Report"; ProdOrderLine: Record "Prod. Order Line"; var RoutingLine: Record "Prod. Order Routing Line"): Boolean
    begin
        RoutingLine.Reset();
        RoutingLine.SetRange(Status, RoutingLine.Status::Released);
        RoutingLine.SetRange("Prod. Order No.", ProdOrderLine."Prod. Order No.");
        RoutingLine.SetRange("Routing Reference No.", ProdOrderLine."Routing Reference No.");
        RoutingLine.SetRange("Routing No.", ProdOrderLine."Routing No.");
        RoutingLine.SetFilter("Work Center No.", CutWorkCentersFilter(SheetReport));
        RoutingLine.SetFilter("Routing Status", '<>%1', RoutingLine."Routing Status"::Finished);
        exit(RoutingLine.FindFirst());
    end;

    local procedure CutWorkCentersFilter(SheetReport: Record "JKF Nesting Sheet Report"): Text
    begin
        if SheetReport."Work Center No." <> '' then
            exit(SheetReport."Work Center No.");
        exit(CutWorkCentersTok);
    end;

    /// <summary>
    /// Nye hele stk af varen, som alt meldt til ordrelinjen nu rækker til, minus det, tidligere
    /// tilbagemeldinger allerede har lagt i kladden (linjer fra denne behandling har 0 endnu). Højst ordrelinjens restantal.
    /// </summary>
    local procedure CalcNewOutput(ProdOrderLine: Record "Prod. Order Line"): Decimal
    var
        CMPart: Record "Item Cutting Machine Part_EVAS";
        ReportLine: Record "JKF Nesting Sheet Report Line";
        QtyPer: Decimal;
        Units: Decimal;
        MinUnits: Decimal;
        Already: Decimal;
        NewQty: Decimal;
        HasParts: Boolean;
    begin
        MinUnits := -1;
        CMPart.SetRange("Item No.", ProdOrderLine."Item No.");
        if CMPart.FindSet() then
            repeat
                if CMPart."Part No." <> '' then begin
                    HasParts := true;
                    QtyPer := CMPart."Quantity Per";
                    if QtyPer <= 0 then
                        QtyPer := 1;
                    Units := Round(SumCut(ProdOrderLine, CMPart."Part No.") / QtyPer, 1, '<');
                    if (MinUnits < 0) or (Units < MinUnits) then
                        MinUnits := Units;
                end;
            until CMPart.Next() = 0;
        if not HasParts then
            MinUnits := Round(SumCut(ProdOrderLine, ''), 1, '<');

        ReportLine.SetCurrentKey("Prod. Order No.", "Prod. Order Line No.", "Part No.", Status);
        ReportLine.SetRange("Prod. Order No.", ProdOrderLine."Prod. Order No.");
        ReportLine.SetRange("Prod. Order Line No.", ProdOrderLine."Line No.");
        ReportLine.SetRange(Status, ReportLine.Status::InJournal);
        ReportLine.CalcSums("Output Quantity");
        Already := ReportLine."Output Quantity";

        NewQty := MinUnits - Already;
        if NewQty > ProdOrderLine."Remaining Qty. (Base)" then
            NewQty := ProdOrderLine."Remaining Qty. (Base)";
        if NewQty < 0 then
            NewQty := 0;
        exit(NewQty);
    end;

    /// <summary>Alt meldt skåret til ordrelinjen af en del ('' = alle dele, for varer uden skæremaskinedele).</summary>
    local procedure SumCut(ProdOrderLine: Record "Prod. Order Line"; PartNo: Code[50]): Decimal
    var
        ReportLine: Record "JKF Nesting Sheet Report Line";
    begin
        ReportLine.SetCurrentKey("Prod. Order No.", "Prod. Order Line No.", "Part No.", Status);
        ReportLine.SetRange("Prod. Order No.", ProdOrderLine."Prod. Order No.");
        ReportLine.SetRange("Prod. Order Line No.", ProdOrderLine."Line No.");
        if PartNo <> '' then
            ReportLine.SetRange("Part No.", PartNo);
        ReportLine.SetRange(Status, ReportLine.Status::InJournal);
        ReportLine.CalcSums(Quantity);
        exit(ReportLine.Quantity);
    end;

    /// <summary>
    /// Pladevægten for ordrelinjens nye linjer på denne plade. Hver linje får sin andel i "Consumption (kg)".
    /// </summary>
    local procedure SetGroupShares(SheetReport: Record "JKF Nesting Sheet Report"; FirstLine: Record "JKF Nesting Sheet Report Line"; NewLines: List of [Integer]; TotalWeight: Decimal): Decimal
    var
        ReportLine: Record "JKF Nesting Sheet Report Line";
        Kg: Decimal;
        Sum: Decimal;
    begin
        ReportLine.SetRange("Report Entry No.", SheetReport."Entry No.");
        ReportLine.SetRange("Prod. Order No.", FirstLine."Prod. Order No.");
        ReportLine.SetRange("Prod. Order Line No.", FirstLine."Prod. Order Line No.");
        ReportLine.SetRange(Status, ReportLine.Status::InJournal);
        if ReportLine.FindSet(true) then
            repeat
                if NewLines.Contains(ReportLine."Line No.") then begin
                    Kg := Round(SheetReport."Consumed Weight (kg)" * ReportLine."Part Weight (kg)" / TotalWeight, 0.001);
                    ReportLine."Consumption (kg)" := Kg;
                    ReportLine.Modify();
                    Sum += Kg;
                end;
            until ReportLine.Next() = 0;
        exit(Sum);
    end;

    /// <summary>
    /// Kræver lokationen lagerpluk af komponenter til produktion, kan forbruget ikke bogføres fra en kladde,
    /// før pladen er plukket. Så overlades pladeforbruget til pluk/afløftning, og der lægges kun afgang.
    /// </summary>
    local procedure PickRequired(ProdOrderLine: Record "Prod. Order Line"; ProdOrderComp: Record "Prod. Order Component"; OnBom: Boolean): Boolean
    var
        Location: Record Location;
        LocationCode: Code[10];
    begin
        LocationCode := ProdOrderLine."Location Code";
        if OnBom then
            LocationCode := ProdOrderComp."Location Code";
        if not Location.Get(LocationCode) then
            exit(false);
        exit(Location."Prod. Consump. Whse. Handling" in
            [Location."Prod. Consump. Whse. Handling"::"Warehouse Pick (mandatory)",
             Location."Prod. Consump. Whse. Handling"::"Inventory Pick/Movement"]);
    end;

    local procedure FindPlateComponent(SheetReport: Record "JKF Nesting Sheet Report"; ProdOrderLine: Record "Prod. Order Line"; var ProdOrderComp: Record "Prod. Order Component"): Boolean
    begin
        ProdOrderComp.Reset();
        ProdOrderComp.SetRange(Status, ProdOrderComp.Status::Released);
        ProdOrderComp.SetRange("Prod. Order No.", ProdOrderLine."Prod. Order No.");
        ProdOrderComp.SetRange("Prod. Order Line No.", ProdOrderLine."Line No.");
        ProdOrderComp.SetRange("Item No.", SheetReport."Plate Item No.");
        exit(ProdOrderComp.FindFirst());
    end;

    local procedure InsertOutputLine(SheetReport: Record "JKF Nesting Sheet Report"; ProdOrderLine: Record "Prod. Order Line"; RoutingLine: Record "Prod. Order Routing Line"; QtyBase: Decimal)
    var
        ItemJnlLine: Record "Item Journal Line";
        TemplateName: Code[10];
        QtyPerUoM: Decimal;
    begin
        TemplateName := EnsureBatch(Enum::"Item Journal Template Type"::Output);
        InitJnlLine(ItemJnlLine, TemplateName, SheetReport);
        ItemJnlLine.Validate("Entry Type", ItemJnlLine."Entry Type"::Output);
        ItemJnlLine.Validate("Order Type", ItemJnlLine."Order Type"::Production);
        ItemJnlLine.Validate("Order No.", ProdOrderLine."Prod. Order No.");
        ItemJnlLine.Validate("Order Line No.", ProdOrderLine."Line No.");
        ItemJnlLine.Validate("Item No.", ProdOrderLine."Item No.");
        ItemJnlLine.Validate("Variant Code", ProdOrderLine."Variant Code");
        ItemJnlLine.Validate("Location Code", ProdOrderLine."Location Code");
        if ProdOrderLine."Bin Code" <> '' then
            ItemJnlLine.Validate("Bin Code", ProdOrderLine."Bin Code");
        ItemJnlLine.Validate("Routing No.", ProdOrderLine."Routing No.");
        ItemJnlLine.Validate("Routing Reference No.", ProdOrderLine."Routing Reference No.");
        ItemJnlLine.Validate("Operation No.", RoutingLine."Operation No.");
        ItemJnlLine.Validate("Unit of Measure Code", ProdOrderLine."Unit of Measure Code");
        ItemJnlLine.Validate("Setup Time", 0);
        ItemJnlLine.Validate("Run Time", 0);
        QtyPerUoM := ProdOrderLine."Qty. per Unit of Measure";
        if QtyPerUoM = 0 then
            QtyPerUoM := 1;
        ItemJnlLine.Validate("Output Quantity", QtyBase / QtyPerUoM);
        ItemJnlLine.Insert(true);
    end;

    local procedure InsertConsumption(SheetReport: Record "JKF Nesting Sheet Report"; ProdOrderLine: Record "Prod. Order Line"; ProdOrderComp: Record "Prod. Order Component"; OnBom: Boolean; Kg: Decimal)
    var
        ItemJnlLine: Record "Item Journal Line";
        TemplateName: Code[10];
        QtyPerUoM: Decimal;
    begin
        TemplateName := EnsureBatch(Enum::"Item Journal Template Type"::Consumption);
        InitJnlLine(ItemJnlLine, TemplateName, SheetReport);
        ItemJnlLine.Validate("Entry Type", ItemJnlLine."Entry Type"::Consumption);
        ItemJnlLine.Validate("Order Type", ItemJnlLine."Order Type"::Production);
        ItemJnlLine.Validate("Order No.", ProdOrderLine."Prod. Order No.");
        ItemJnlLine.Validate("Source No.", ProdOrderLine."Item No.");
        ItemJnlLine.Validate("Item No.", SheetReport."Plate Item No.");
        ItemJnlLine.Validate("Order Line No.", ProdOrderLine."Line No.");
        QtyPerUoM := 1;
        if OnBom then begin
            ItemJnlLine.Validate("Prod. Order Comp. Line No.", ProdOrderComp."Line No.");
            ItemJnlLine.Validate("Unit of Measure Code", ProdOrderComp."Unit of Measure Code");
            ItemJnlLine.Validate("Location Code", ProdOrderComp."Location Code");
            if ProdOrderComp."Bin Code" <> '' then
                ItemJnlLine.Validate("Bin Code", ProdOrderComp."Bin Code");
            if ProdOrderComp."Qty. per Unit of Measure" <> 0 then
                QtyPerUoM := ProdOrderComp."Qty. per Unit of Measure";
        end else
            ItemJnlLine.Validate("Location Code", ProdOrderLine."Location Code");
        ItemJnlLine.Validate(Quantity, Round(Kg / QtyPerUoM, 0.00001));
        ItemJnlLine.Insert(true);
    end;

    local procedure InitJnlLine(var ItemJnlLine: Record "Item Journal Line"; TemplateName: Code[10]; SheetReport: Record "JKF Nesting Sheet Report")
    var
        LastLine: Record "Item Journal Line";
    begin
        LastLine.SetRange("Journal Template Name", TemplateName);
        LastLine.SetRange("Journal Batch Name", BatchTok);
        ItemJnlLine.Init();
        ItemJnlLine."Journal Template Name" := TemplateName;
        ItemJnlLine."Journal Batch Name" := BatchTok;
        if LastLine.FindLast() then
            ItemJnlLine."Line No." := LastLine."Line No." + 10000
        else
            ItemJnlLine."Line No." := 10000;
        ItemJnlLine.Validate("Posting Date", SheetReport."Posting Date");
        ItemJnlLine."Document No." := SheetReport."Document No.";
        ItemJnlLine."External Document No." := CopyStr(SheetReport."Sheet Id", 1, MaxStrLen(ItemJnlLine."External Document No."));
    end;

    /// <summary>Første ikke-gentagende kladdetype af typen (afgang/forbrug) og kladden PLADENEST i den.</summary>
    local procedure EnsureBatch(TemplateType: Enum "Item Journal Template Type"): Code[10]
    var
        ItemJnlTemplate: Record "Item Journal Template";
        ItemJnlBatch: Record "Item Journal Batch";
    begin
        ItemJnlTemplate.SetRange(Type, TemplateType);
        ItemJnlTemplate.SetRange(Recurring, false);
        if not ItemJnlTemplate.FindFirst() then
            Error(NoTemplateErr, Format(TemplateType));
        if not ItemJnlBatch.Get(ItemJnlTemplate.Name, BatchTok) then begin
            ItemJnlBatch.Init();
            ItemJnlBatch."Journal Template Name" := ItemJnlTemplate.Name;
            ItemJnlBatch.Name := BatchTok;
            ItemJnlBatch.Description := BatchDescTxt;
            ItemJnlBatch."No. Series" := '';
            ItemJnlBatch."Posting No. Series" := '';
            ItemJnlBatch.Insert(true);
        end;
        exit(ItemJnlTemplate.Name);
    end;
}
