codeunit 50340 "JKF Scanner Mgt."
{
    Permissions = tabledata "JKF Scanner Transaction" = rimd,
                  tabledata "Document Attachment" = rim,
                  tabledata "Sales Header" = r,
                  tabledata "Sales Invoice Header" = r;

    var
        ReclassTemplateTok: Label 'JKFSCAN', Locked = true;
        ReclassBatchTok: Label 'SCANNER', Locked = true;
        ReclassTemplateDescTxt: Label 'Scanner-app (uplanlagt flyt)';
        DirectedNotSupportedErr: Label 'Lokation %1 bruger "Styret læg-på-lager og pluk". Det understøttes ikke af scanner-appen endnu.', Comment = '%1 = Lokationskode';
        SameBinErr: Label 'Fra- og til-placering er den samme (%1).', Comment = '%1 = Placering';
        QtyMustBePositiveErr: Label 'Antal skal være større end 0.';
        NotTakeLineErr: Label 'Linje %1 på pluk %2 er ikke en tag-linje.', Comment = '%1 = Linjenr., %2 = Pluknr.';
        TooMuchErr: Label 'Du kan højst plukke %1 af vare %2 på linje %3.', Comment = '%1 = Antal, %2 = Varenr., %3 = Linjenr.';
        NoPlaceLineErr: Label 'Der findes ingen læg-linje til linje %1 på pluk %2.', Comment = '%1 = Linjenr., %2 = Pluknr.';
        NothingToRegisterErr: Label 'Der er intet at registrere på pluk %1.', Comment = '%1 = Pluknr.';
        DocNoTok: Label 'SCN%1', Locked = true, Comment = '%1 = Løbenr.';
        OneLineChangedTxt: Label '1 linje fik ny placering.';
        LinesChangedTxt: Label '%1 linjer fik ny placering.', Comment = '%1 = Antal linjer';
        NotCoveredTxt: Label 'For lidt på placeringen, og ingen anden placering har nok: %1', Comment = '%1 = Varenumre';
        SerialCountErr: Label 'Der er skannet %1 serienumre, men der flyttes %2 stk. af vare %3.', Comment = '%1 = Antal serienumre, %2 = Antal (basis), %3 = Varenr.';
        CountTemplateTok: Label 'JKFSCANCNT', Locked = true;
        CountTemplateDescTxt: Label 'Scanner-app (uplanlagt optælling)';
        QtyNegativeErr: Label 'Det optalte antal kan ikke være negativt.';
        CountTrackedErr: Label 'Vare %1 har serie-/lotnumre. Uplanlagt optælling af sporede varer understøttes ikke endnu.', Comment = '%1 = Varenr.';
        CountNoDiffTxt: Label 'Ingen difference: %1 %2 på %3.', Comment = '%1 = Antal, %2 = Enhed, %3 = Placering';
        CountPostedTxt: Label 'Optalt %1 %2 på %3 (var %4). Reguleret med %5.', Comment = '%1 = Optalt, %2 = Enhed, %3 = Placering, %4 = Beregnet, %5 = Difference';
        SerialTwiceErr: Label 'Serienummer %1 er skannet mere end én gang.', Comment = '%1 = Serienr.';
        FileContentBase64: Text;
        NoOrderNoErr: Label 'Angiv et salgsordrenr.';
        NoPhotoErr: Label 'Der er intet billede at vedhæfte.';
        OrderNotFoundErr: Label 'Salgsordre %1 findes ikke, og der er ingen bogført salgsfaktura til den.', Comment = '%1 = Ordrenr.';
        SalesOrderTxt: Label 'Salgsordre';
        PostedInvoiceTxt: Label 'Bogført salgsfaktura';
        PhotoAttachedTxt: Label 'Billedet er vedhæftet %1 %2.', Comment = '%1 = Salgsordre/Bogført salgsfaktura, %2 = Nr.';
        PhotoFileNameTok: Label 'Foto %1.jpg', Locked = true, Comment = '%1 = Dato og tid';
        NotCountJournalErr: Label 'Kladden %1 %2 er ikke en lageropgørelseskladde.', Comment = '%1 = Kladdetype, %2 = Kladdenavn';
        CountLineGoneErr: Label 'Linje %1 findes ikke længere i optællingen %2. Tryk Opdater.', Comment = '%1 = Linjenr., %2 = Kladdenavn';
        CountLineNotPhysErr: Label 'Linje %1 i optællingen %2 er ikke en optællingslinje (Lageropgørelse er ikke slået til).', Comment = '%1 = Linjenr., %2 = Kladdenavn';
        CountLineTrackedErr: Label 'Vare %1 har serie-/lotnumre. Den skal tælles i Business Central.', Comment = '%1 = Varenr.';
        CountLineExistsErr: Label 'Vare %1 på %2 er allerede i optællingen %3 (linje %4). Tæl den linje i stedet.', Comment = '%1 = Varenr., %2 = Placering, %3 = Kladdenavn, %4 = Linjenr.';
        CountNoLocationErr: Label 'Angiv en lokation til den nye linje.';
        CountSavedTxt: Label 'Optalt %1 %2 af vare %3 på %4.', Comment = '%1 = Antal, %2 = Enhed, %3 = Varenr., %4 = Placering';
        CountLineAddedTxt: Label 'Linje tilføjet: %1 %2 af vare %3 på %4.', Comment = '%1 = Antal, %2 = Enhed, %3 = Varenr., %4 = Placering';
        CountPostBatchTok: Label 'SCANBOGF', Locked = true;
        CountPostBatchDescTxt: Label 'Scanner-app (bogføring af optalte linjer)';
        NothingCountedErr: Label 'Der er ingen optalte linjer at bogføre i %1.', Comment = '%1 = Kladdenavn';
        CountPostedLinesTxt: Label 'Bogført %1 optalt(e) linje(r) fra %2.', Comment = '%1 = Antal linjer, %2 = Kladdenavn';

    /// <summary>Kaldes fra API'et når appen POST'er en transaktion.</summary>
    procedure Process(var ScannerTrans: Record "JKF Scanner Transaction")
    begin
        case ScannerTrans.Type of
            ScannerTrans.Type::UnplannedMove:
                PostUnplannedMove(ScannerTrans);
            ScannerTrans.Type::PickLine:
                ValidatePickLine(ScannerTrans);
            ScannerTrans.Type::PickRegister:
                RegisterPick(ScannerTrans);
            ScannerTrans.Type::ChangeDefaultBin:
                ChangeDefaultBin(ScannerTrans);
            ScannerTrans.Type::PickRefreshBins:
                RefreshPickBins(ScannerTrans);
            ScannerTrans.Type::UnplannedCount:
                PostUnplannedCount(ScannerTrans);
            ScannerTrans.Type::AttachPhoto:
                AttachPhoto(ScannerTrans);
            ScannerTrans.Type::CountLine:
                CountLine(ScannerTrans);
            ScannerTrans.Type::CountAddLine:
                CountAddLine(ScannerTrans);
            ScannerTrans.Type::CountPost:
                CountPost(ScannerTrans);
        end;
    end;

    /// <summary>Billedet til "vedhæft billede" (base64). Sættes af API-siden før Process.</summary>
    procedure SetFileContent(Base64: Text)
    begin
        FileContentBase64 := Base64;
    end;

    #region Vedhæft billede
    /// <summary>
    /// Vedhæfter et billede fra scanneren. Findes salgsordren stadig, vedhæftes den. Er ordren
    /// bogført (og slettet), vedhæftes den seneste bogførte salgsfaktura med det ordrenr.
    /// Et fakturanr. kan også angives direkte.
    /// </summary>
    local procedure AttachPhoto(var ScannerTrans: Record "JKF Scanner Transaction")
    var
        SalesHeader: Record "Sales Header";
        SalesInvHeader: Record "Sales Invoice Header";
        DocAttachment: Record "Document Attachment";
        TempBlob: Codeunit "Temp Blob";
        Base64Convert: Codeunit "Base64 Convert";
        RecRef: RecordRef;
        OutStr: OutStream;
        InStr: InStream;
        FileName: Text;
        AttachedTo: Text;
        DocNo: Code[20];
    begin
        if ScannerTrans."Source No." = '' then
            Error(NoOrderNoErr);
        if FileContentBase64 = '' then
            Error(NoPhotoErr);

        if SalesHeader.Get(SalesHeader."Document Type"::Order, ScannerTrans."Source No.") then begin
            RecRef.GetTable(SalesHeader);
            AttachedTo := SalesOrderTxt;
            DocNo := SalesHeader."No.";
        end else begin
            SalesInvHeader.SetCurrentKey("Order No.");
            SalesInvHeader.SetRange("Order No.", ScannerTrans."Source No.");
            if not SalesInvHeader.FindLast() then
                if not SalesInvHeader.Get(ScannerTrans."Source No.") then
                    Error(OrderNotFoundErr, ScannerTrans."Source No.");
            RecRef.GetTable(SalesInvHeader);
            AttachedTo := PostedInvoiceTxt;
            DocNo := SalesInvHeader."No.";
        end;

        TempBlob.CreateOutStream(OutStr);
        Base64Convert.FromBase64(FileContentBase64, OutStr);
        TempBlob.CreateInStream(InStr);

        FileName := ScannerTrans."File Name";
        if FileName = '' then
            FileName := StrSubstNo(PhotoFileNameTok, Format(CurrentDateTime(), 0, '<Year4>-<Month,2>-<Day,2> <Hours24,2><Minutes,2><Seconds,2>'));
        DocAttachment.SaveAttachmentFromStream(InStr, RecRef, FileName);

        ScannerTrans."Document No." := DocNo;
        ScannerTrans."Source Table Caption" := CopyStr(AttachedTo, 1, MaxStrLen(ScannerTrans."Source Table Caption"));
        ScannerTrans."Result Text" := CopyStr(StrSubstNo(PhotoAttachedTxt, AttachedTo, DocNo), 1, MaxStrLen(ScannerTrans."Result Text"));
        ScannerTrans.Status := ScannerTrans.Status::Processed;
        ScannerTrans."Processed At" := CurrentDateTime();
        ScannerTrans.Modify();
    end;
    #endregion

    #region Optælling (lageropgørelseskladde)
    /// <summary>
    /// Planlagt optælling: det optalte antal skrives i "Antal (optalt)" på linjen i
    /// lageropgørelseskladden. Kladden bogføres stadig i BC. Transaktionen husker linjen,
    /// så appen kan vise, hvad der er talt (API'et "countLines").
    /// </summary>
    local procedure CountLine(var ScannerTrans: Record "JKF Scanner Transaction")
    var
        ItemJnlLine: Record "Item Journal Line";
        Item: Record Item;
    begin
        if ScannerTrans.Quantity < 0 then
            Error(QtyNegativeErr);
        CheckCountJournal(ScannerTrans);
        if not ItemJnlLine.Get(ScannerTrans."Journal Template Name", ScannerTrans."Journal Batch Name", ScannerTrans."Journal Line No.") then
            Error(CountLineGoneErr, ScannerTrans."Journal Line No.", ScannerTrans."Journal Batch Name");
        if not ItemJnlLine."Phys. Inventory" then
            Error(CountLineNotPhysErr, ScannerTrans."Journal Line No.", ScannerTrans."Journal Batch Name");
        Item.Get(ItemJnlLine."Item No.");
        if IsItemTracked(Item) then
            Error(CountLineTrackedErr, Item."No.");

        ItemJnlLine.Validate("Qty. (Phys. Inventory)", ScannerTrans.Quantity);
        ItemJnlLine.Modify(true);

        ScannerTrans."Item No." := ItemJnlLine."Item No.";
        ScannerTrans."Variant Code" := ItemJnlLine."Variant Code";
        ScannerTrans."Unit of Measure Code" := ItemJnlLine."Unit of Measure Code";
        ScannerTrans."Location Code" := ItemJnlLine."Location Code";
        ScannerTrans."Bin Code" := ItemJnlLine."Bin Code";
        ScannerTrans."Document No." := ItemJnlLine."Document No.";
        ScannerTrans."Result Text" := CopyStr(StrSubstNo(CountSavedTxt, Format(ScannerTrans.Quantity), ItemJnlLine."Unit of Measure Code", ItemJnlLine."Item No.", ItemJnlLine."Bin Code"), 1, MaxStrLen(ScannerTrans."Result Text"));
        ScannerTrans.Status := ScannerTrans.Status::Processed;
        ScannerTrans."Processed At" := CurrentDateTime();
        ScannerTrans.Modify();
    end;

    /// <summary>
    /// "Tilføj linie": en vare der ligger på en placering, men ikke er med i optællingen.
    /// Beregnet antal = beholdningen på placeringen nu; optalt antal = det scannede.
    /// </summary>
    local procedure CountAddLine(var ScannerTrans: Record "JKF Scanner Transaction")
    var
        ItemJnlTemplate: Record "Item Journal Template";
        ItemJnlBatch: Record "Item Journal Batch";
        ItemJnlLine: Record "Item Journal Line";
        LastLine: Record "Item Journal Line";
        Item: Record Item;
        UnitOfMeasureCode: Code[10];
        CalcQty: Decimal;
    begin
        ScannerTrans.TestField("Item No.");
        if ScannerTrans.Quantity < 0 then
            Error(QtyNegativeErr);
        CheckCountJournal(ScannerTrans);
        ItemJnlTemplate.Get(ScannerTrans."Journal Template Name");
        ItemJnlBatch.Get(ScannerTrans."Journal Template Name", ScannerTrans."Journal Batch Name");
        Item.Get(ScannerTrans."Item No.");
        if IsItemTracked(Item) then
            Error(CountLineTrackedErr, Item."No.");

        LastLine.SetRange("Journal Template Name", ScannerTrans."Journal Template Name");
        LastLine.SetRange("Journal Batch Name", ScannerTrans."Journal Batch Name");
        if not LastLine.FindLast() then
            Clear(LastLine);
        if ScannerTrans."Location Code" = '' then
            ScannerTrans."Location Code" := LastLine."Location Code";
        if ScannerTrans."Location Code" = '' then
            Error(CountNoLocationErr);
        CheckLocation(ScannerTrans."Location Code");

        UnitOfMeasureCode := ScannerTrans."Unit of Measure Code";
        if UnitOfMeasureCode = '' then
            UnitOfMeasureCode := Item."Base Unit of Measure";
        ScannerTrans."Unit of Measure Code" := UnitOfMeasureCode;

        ItemJnlLine.SetRange("Journal Template Name", ScannerTrans."Journal Template Name");
        ItemJnlLine.SetRange("Journal Batch Name", ScannerTrans."Journal Batch Name");
        ItemJnlLine.SetRange("Item No.", ScannerTrans."Item No.");
        ItemJnlLine.SetRange("Variant Code", ScannerTrans."Variant Code");
        ItemJnlLine.SetRange("Location Code", ScannerTrans."Location Code");
        ItemJnlLine.SetRange("Bin Code", ScannerTrans."Bin Code");
        ItemJnlLine.SetRange("Unit of Measure Code", UnitOfMeasureCode);
        if ItemJnlLine.FindFirst() then
            Error(CountLineExistsErr, ScannerTrans."Item No.", ScannerTrans."Bin Code", ScannerTrans."Journal Batch Name", ItemJnlLine."Line No.");

        CalcQty := Round(CalcQtyOnBinBase(ScannerTrans, UnitOfMeasureCode) / GetQtyPerUoM(Item, UnitOfMeasureCode), 0.00001);

        ItemJnlLine.Reset();
        ItemJnlLine.Init();
        ItemJnlLine."Journal Template Name" := ScannerTrans."Journal Template Name";
        ItemJnlLine."Journal Batch Name" := ScannerTrans."Journal Batch Name";
        ItemJnlLine."Line No." := LastLine."Line No." + 10000;
        ItemJnlLine."Source Code" := ItemJnlTemplate."Source Code";
        ItemJnlLine."Reason Code" := ItemJnlBatch."Reason Code";
        ItemJnlLine."Posting No. Series" := ItemJnlBatch."Posting No. Series";
        if LastLine."Posting Date" <> 0D then
            ItemJnlLine.Validate("Posting Date", LastLine."Posting Date")
        else
            ItemJnlLine.Validate("Posting Date", WorkDate());
        if LastLine."Document No." <> '' then
            ItemJnlLine.Validate("Document No.", LastLine."Document No.")
        else
            ItemJnlLine.Validate("Document No.", StrSubstNo(DocNoTok, ScannerTrans."Entry No."));
        ItemJnlLine.Validate("Item No.", ScannerTrans."Item No.");
        if ScannerTrans."Variant Code" <> '' then
            ItemJnlLine.Validate("Variant Code", ScannerTrans."Variant Code");
        ItemJnlLine.Validate("Location Code", ScannerTrans."Location Code");
        if ScannerTrans."Bin Code" <> '' then
            ItemJnlLine.Validate("Bin Code", ScannerTrans."Bin Code");
        ItemJnlLine.Validate("Unit of Measure Code", UnitOfMeasureCode);
        ItemJnlLine."Phys. Inventory" := true;
        ItemJnlLine.Validate("Qty. (Calculated)", CalcQty);
        ItemJnlLine.Validate("Qty. (Phys. Inventory)", ScannerTrans.Quantity);
        ItemJnlLine.Insert(true);

        ScannerTrans."Journal Line No." := ItemJnlLine."Line No.";
        ScannerTrans."Document No." := ItemJnlLine."Document No.";
        ScannerTrans."Result Text" := CopyStr(StrSubstNo(CountLineAddedTxt, Format(ScannerTrans.Quantity), UnitOfMeasureCode, ScannerTrans."Item No.", ScannerTrans."Bin Code"), 1, MaxStrLen(ScannerTrans."Result Text"));
        ScannerTrans.Status := ScannerTrans.Status::Processed;
        ScannerTrans."Processed At" := CurrentDateTime();
        ScannerTrans.Modify();
    end;

    /// <summary>
    /// "Bogfør" fra scanneren: de linjer, der er talt med scanneren, flyttes til kladdenavnet
    /// SCANBOGF i samme kladdetype og bogføres derfra. Linjer der ikke er talt, bliver i kladden,
    /// så der kan bogføres flere gange undervejs. Fejler bogføringen, rulles alt tilbage.
    /// </summary>
    local procedure CountPost(var ScannerTrans: Record "JKF Scanner Transaction")
    var
        SrcBatch: Record "Item Journal Batch";
        ItemJnlLine: Record "Item Journal Line";
        PostLine: Record "Item Journal Line";
        LineNos: List of [Integer];
        LineNo: Integer;
        NewLineNo: Integer;
        CountedBy: Code[50];
        CountedAt: DateTime;
    begin
        CheckCountJournal(ScannerTrans);
        SrcBatch.Get(ScannerTrans."Journal Template Name", ScannerTrans."Journal Batch Name");
        EnsureCountPostBatch(SrcBatch);

        ItemJnlLine.SetRange("Journal Template Name", SrcBatch."Journal Template Name");
        ItemJnlLine.SetRange("Journal Batch Name", SrcBatch.Name);
        if ItemJnlLine.FindSet() then
            repeat
                if ItemJnlLine."Phys. Inventory" and IsCountedByScanner(ItemJnlLine, CountedBy, CountedAt) then
                    LineNos.Add(ItemJnlLine."Line No.");
            until ItemJnlLine.Next() = 0;
        if LineNos.Count() = 0 then
            Error(NothingCountedErr, SrcBatch.Name);

        // Rester fra et tidligere afbrudt forsøg bogføres med (de var også talt).
        PostLine.SetRange("Journal Template Name", SrcBatch."Journal Template Name");
        PostLine.SetRange("Journal Batch Name", CountPostBatchTok);
        if PostLine.FindLast() then
            NewLineNo := PostLine."Line No.";
        foreach LineNo in LineNos do begin
            ItemJnlLine.Get(SrcBatch."Journal Template Name", SrcBatch.Name, LineNo);
            NewLineNo += 10000;
            ItemJnlLine.Rename(SrcBatch."Journal Template Name", CountPostBatchTok, NewLineNo);
        end;

        PostLine.FindFirst();
        Codeunit.Run(Codeunit::"Item Jnl.-Post Batch", PostLine);

        ScannerTrans.Quantity := LineNos.Count();
        ScannerTrans."Result Text" := CopyStr(StrSubstNo(CountPostedLinesTxt, LineNos.Count(), SrcBatch.Name), 1, MaxStrLen(ScannerTrans."Result Text"));
        ScannerTrans.Status := ScannerTrans.Status::Processed;
        ScannerTrans."Processed At" := CurrentDateTime();
        ScannerTrans.Modify();
    end;

    local procedure EnsureCountPostBatch(SrcBatch: Record "Item Journal Batch")
    var
        PostBatch: Record "Item Journal Batch";
    begin
        if PostBatch.Get(SrcBatch."Journal Template Name", CountPostBatchTok) then
            exit;
        PostBatch.Init();
        PostBatch."Journal Template Name" := SrcBatch."Journal Template Name";
        PostBatch.Name := CountPostBatchTok;
        PostBatch.Description := CountPostBatchDescTxt;
        PostBatch."Reason Code" := SrcBatch."Reason Code";
        PostBatch."No. Series" := '';
        PostBatch."Posting No. Series" := '';
        PostBatch.Insert(true);
    end;

    local procedure CheckCountJournal(ScannerTrans: Record "JKF Scanner Transaction")
    var
        ItemJnlTemplate: Record "Item Journal Template";
    begin
        ScannerTrans.TestField("Journal Template Name");
        ScannerTrans.TestField("Journal Batch Name");
        ItemJnlTemplate.Get(ScannerTrans."Journal Template Name");
        if (ItemJnlTemplate.Type <> ItemJnlTemplate.Type::"Phys. Inventory") or (ItemJnlTemplate.Name = CountTemplateTok) or
           (ScannerTrans."Journal Batch Name" = CountPostBatchTok)
        then
            Error(NotCountJournalErr, ScannerTrans."Journal Template Name", ScannerTrans."Journal Batch Name");
    end;

    /// <summary>
    /// Er linjen talt med scanneren? Ja, hvis der er en optællings-transaktion for linjen, som er
    /// nyere end linjen selv (linjenumre genbruges, når kontoret beregner lager igen).
    /// Bruges af API'et "countLines".
    /// </summary>
    procedure IsCountedByScanner(ItemJnlLine: Record "Item Journal Line"; var CountedBy: Code[50]; var CountedAt: DateTime): Boolean
    var
        ScannerTrans: Record "JKF Scanner Transaction";
    begin
        Clear(CountedBy);
        Clear(CountedAt);
        ScannerTrans.SetLoadFields("User ID", "Processed At");
        ScannerTrans.SetCurrentKey("Journal Template Name", "Journal Batch Name", "Journal Line No.");
        ScannerTrans.SetRange("Journal Template Name", ItemJnlLine."Journal Template Name");
        ScannerTrans.SetRange("Journal Batch Name", ItemJnlLine."Journal Batch Name");
        ScannerTrans.SetRange("Journal Line No.", ItemJnlLine."Line No.");
        ScannerTrans.SetFilter(Type, '%1|%2', ScannerTrans.Type::CountLine, ScannerTrans.Type::CountAddLine);
        ScannerTrans.SetRange(Status, ScannerTrans.Status::Processed);
        ScannerTrans.SetRange("Item No.", ItemJnlLine."Item No.");
        ScannerTrans.SetRange("Bin Code", ItemJnlLine."Bin Code");
        // Et minuts slør: ved "Tilføj linie" oprettes linjen og transaktionen i samme kald.
        ScannerTrans.SetFilter("Processed At", '>=%1', ItemJnlLine.SystemCreatedAt - 60000);
        if not ScannerTrans.FindLast() then
            exit(false);
        CountedBy := ScannerTrans."User ID";
        CountedAt := ScannerTrans."Processed At";
        exit(true);
    end;
    #endregion

    #region Skift standardplacering
    /// <summary>
    /// Samme logik som Tasklet-tilretningen "ChangeItemDefaultBin_EVAS" fra Elbek &amp; Vejrup:
    /// nuværende standardplacering mister Standard og Fast, den nye placering bliver Standard
    /// (placeringsindhold oprettes, hvis det ikke findes).
    /// </summary>
    local procedure ChangeDefaultBin(var ScannerTrans: Record "JKF Scanner Transaction")
    var
        Bin: Record Bin;
        BinContent: Record "Bin Content";
    begin
        ScannerTrans.TestField("Location Code");
        ScannerTrans.TestField("Item No.");
        ScannerTrans.TestField("New Bin Code");
        Bin.Get(ScannerTrans."Location Code", ScannerTrans."New Bin Code");

        // Fjern nuværende standard
        BinContent.SetRange("Location Code", ScannerTrans."Location Code");
        BinContent.SetRange("Item No.", ScannerTrans."Item No.");
        BinContent.SetRange("Variant Code", ScannerTrans."Variant Code");
        BinContent.SetRange(Default, true);
        if BinContent.FindFirst() then begin
            ScannerTrans."Bin Code" := BinContent."Bin Code";
            if BinContent."Bin Code" = ScannerTrans."New Bin Code" then
                exit; // allerede standard
            BinContent.Validate(Default, false);
            BinContent.Validate(Fixed, false);
            BinContent.Modify();
        end;

        // Sæt ny standard
        BinContent.Reset();
        BinContent.SetRange("Location Code", ScannerTrans."Location Code");
        BinContent.SetRange("Bin Code", ScannerTrans."New Bin Code");
        BinContent.SetRange("Item No.", ScannerTrans."Item No.");
        BinContent.SetRange("Variant Code", ScannerTrans."Variant Code");
        if BinContent.FindFirst() then begin
            BinContent.Validate(Default, true);
            BinContent.Modify();
        end else begin
            Clear(BinContent);
            BinContent.Init();
            BinContent.Validate("Location Code", ScannerTrans."Location Code");
            BinContent.Validate("Bin Code", ScannerTrans."New Bin Code");
            BinContent.Validate("Item No.", ScannerTrans."Item No.");
            BinContent.Validate("Variant Code", ScannerTrans."Variant Code");
            BinContent.Validate(Default, true);
            BinContent.Insert(true);
        end;

        ScannerTrans.Status := ScannerTrans.Status::Processed;
        ScannerTrans."Processed At" := CurrentDateTime();
        ScannerTrans.Modify();
    end;
    #endregion

    #region Uplanlagt flyt
    local procedure PostUnplannedMove(var ScannerTrans: Record "JKF Scanner Transaction")
    var
        ItemJnlLine: Record "Item Journal Line";
    begin
        ScannerTrans.TestField("Item No.");
        if ScannerTrans.Quantity <= 0 then
            Error(QtyMustBePositiveErr);
        if ScannerTrans."New Location Code" = '' then
            ScannerTrans."New Location Code" := ScannerTrans."Location Code";
        CheckLocation(ScannerTrans."Location Code");
        CheckLocation(ScannerTrans."New Location Code");
        if (ScannerTrans."Location Code" = ScannerTrans."New Location Code") and (ScannerTrans."Bin Code" = ScannerTrans."New Bin Code") then
            Error(SameBinErr, ScannerTrans."Bin Code");

        ScannerTrans."Document No." := StrSubstNo(DocNoTok, ScannerTrans."Entry No.");

        EnsureReclassBatch();
        ItemJnlLine.SetRange("Journal Template Name", ReclassTemplateTok);
        ItemJnlLine.SetRange("Journal Batch Name", ReclassBatchTok);
        ItemJnlLine.DeleteAll(true);

        ItemJnlLine.Init();
        ItemJnlLine."Journal Template Name" := ReclassTemplateTok;
        ItemJnlLine."Journal Batch Name" := ReclassBatchTok;
        ItemJnlLine."Line No." := 10000;
        ItemJnlLine.Validate("Entry Type", ItemJnlLine."Entry Type"::Transfer);
        ItemJnlLine.Validate("Posting Date", WorkDate());
        ItemJnlLine.Validate("Document No.", ScannerTrans."Document No.");
        ItemJnlLine.Validate("Item No.", ScannerTrans."Item No.");
        if ScannerTrans."Variant Code" <> '' then
            ItemJnlLine.Validate("Variant Code", ScannerTrans."Variant Code");
        ItemJnlLine.Validate("Location Code", ScannerTrans."Location Code");
        if ScannerTrans."Bin Code" <> '' then
            ItemJnlLine.Validate("Bin Code", ScannerTrans."Bin Code");
        ItemJnlLine.Validate("New Location Code", ScannerTrans."New Location Code");
        if ScannerTrans."New Bin Code" <> '' then
            ItemJnlLine.Validate("New Bin Code", ScannerTrans."New Bin Code");
        if ScannerTrans."Unit of Measure Code" <> '' then
            ItemJnlLine.Validate("Unit of Measure Code", ScannerTrans."Unit of Measure Code");
        ItemJnlLine.Validate(Quantity, ScannerTrans.Quantity);
        ItemJnlLine.Insert(true);

        // Varesporing: serienumre (ét pr. stk.) og/eller lotnr. – samme nr. på fra og til.
        AddItemTracking(ItemJnlLine, ScannerTrans);

        // Standard-bogføring: laver både vareposter og lagerposter (placeringer).
        Codeunit.Run(Codeunit::"Item Jnl.-Post Batch", ItemJnlLine);

        ScannerTrans.Status := ScannerTrans.Status::Processed;
        ScannerTrans."Processed At" := CurrentDateTime();
        ScannerTrans.Modify();
    end;

    local procedure AddItemTracking(ItemJnlLine: Record "Item Journal Line"; ScannerTrans: Record "JKF Scanner Transaction")
    var
        ReservEntry: Record "Reservation Entry";
        SerialNos: List of [Code[50]];
        SerialNo: Code[50];
        Part: Text;
        LotNo: Code[50];
    begin
        foreach Part in ScannerTrans."Serial Nos.".Split('|') do
            if Part.Trim() <> '' then begin
                SerialNo := CopyStr(UpperCase(Part.Trim()), 1, MaxStrLen(SerialNo));
                if SerialNos.Contains(SerialNo) then
                    Error(SerialTwiceErr, SerialNo);
                SerialNos.Add(SerialNo);
            end;

        if SerialNos.Count() > 0 then begin
            if SerialNos.Count() <> ItemJnlLine."Quantity (Base)" then
                Error(SerialCountErr, SerialNos.Count(), ItemJnlLine."Quantity (Base)", ItemJnlLine."Item No.");
            foreach SerialNo in SerialNos do begin
                LotNo := ScannerTrans."Lot No.";
                if LotNo = '' then
                    LotNo := FindLotForSerial(ItemJnlLine, SerialNo);
                CreateTrackingEntry(ItemJnlLine, SerialNo, LotNo, 1);
            end;
        end else
            if ScannerTrans."Lot No." <> '' then
                CreateTrackingEntry(ItemJnlLine, '', ScannerTrans."Lot No.", ItemJnlLine."Quantity (Base)")
            else
                exit;

        // Omposteringskladde: nyt serie-/lotnr. = det gamle (vi flytter kun placering).
        ReservEntry.SetRange("Source Type", Database::"Item Journal Line");
        ReservEntry.SetRange("Source Subtype", ItemJnlLine."Entry Type".AsInteger());
        ReservEntry.SetRange("Source ID", ItemJnlLine."Journal Template Name");
        ReservEntry.SetRange("Source Batch Name", ItemJnlLine."Journal Batch Name");
        ReservEntry.SetRange("Source Ref. No.", ItemJnlLine."Line No.");
        if ReservEntry.FindSet(true) then
            repeat
                ReservEntry."New Serial No." := ReservEntry."Serial No.";
                ReservEntry."New Lot No." := ReservEntry."Lot No.";
                ReservEntry."Expiration Date" := FindExpirationDate(ItemJnlLine, ReservEntry."Serial No.", ReservEntry."Lot No.");
                ReservEntry."New Expiration Date" := ReservEntry."Expiration Date";
                ReservEntry.Modify();
            until ReservEntry.Next() = 0;
    end;

    local procedure CreateTrackingEntry(ItemJnlLine: Record "Item Journal Line"; SerialNo: Code[50]; LotNo: Code[50]; QtyBase: Decimal)
    var
        ForReservEntry: Record "Reservation Entry";
        CreateReservEntry: Codeunit "Create Reserv. Entry";
    begin
        ForReservEntry."Serial No." := SerialNo;
        ForReservEntry."Lot No." := LotNo;
        CreateReservEntry.CreateReservEntryFor(
            Database::"Item Journal Line", ItemJnlLine."Entry Type".AsInteger(),
            ItemJnlLine."Journal Template Name", ItemJnlLine."Journal Batch Name", 0, ItemJnlLine."Line No.",
            ItemJnlLine."Qty. per Unit of Measure", Round(QtyBase / ItemJnlLine."Qty. per Unit of Measure", 0.00001), QtyBase,
            ForReservEntry);
        CreateReservEntry.CreateEntry(
            ItemJnlLine."Item No.", ItemJnlLine."Variant Code", ItemJnlLine."Location Code",
            ItemJnlLine.Description, 0D, 0D, 0, ForReservEntry."Reservation Status"::Prospect);
    end;

    /// <summary>Lotnr. for et serienr. på fra-placeringen (varer med både serie- og lotnr.).</summary>
    local procedure FindLotForSerial(ItemJnlLine: Record "Item Journal Line"; SerialNo: Code[50]): Code[50]
    var
        WhseEntry: Record "Warehouse Entry";
        ItemLedgEntry: Record "Item Ledger Entry";
    begin
        WhseEntry.SetRange("Item No.", ItemJnlLine."Item No.");
        WhseEntry.SetRange("Variant Code", ItemJnlLine."Variant Code");
        WhseEntry.SetRange("Location Code", ItemJnlLine."Location Code");
        if ItemJnlLine."Bin Code" <> '' then
            WhseEntry.SetRange("Bin Code", ItemJnlLine."Bin Code");
        WhseEntry.SetRange("Serial No.", SerialNo);
        WhseEntry.SetFilter("Lot No.", '<>%1', '');
        if WhseEntry.FindLast() then
            exit(WhseEntry."Lot No.");

        ItemLedgEntry.SetRange("Item No.", ItemJnlLine."Item No.");
        ItemLedgEntry.SetRange("Variant Code", ItemJnlLine."Variant Code");
        ItemLedgEntry.SetRange("Location Code", ItemJnlLine."Location Code");
        ItemLedgEntry.SetRange("Serial No.", SerialNo);
        ItemLedgEntry.SetRange(Open, true);
        ItemLedgEntry.SetRange(Positive, true);
        if ItemLedgEntry.FindFirst() then
            exit(ItemLedgEntry."Lot No.");
        exit('');
    end;

    local procedure FindExpirationDate(ItemJnlLine: Record "Item Journal Line"; SerialNo: Code[50]; LotNo: Code[50]): Date
    var
        ItemLedgEntry: Record "Item Ledger Entry";
    begin
        ItemLedgEntry.SetRange("Item No.", ItemJnlLine."Item No.");
        ItemLedgEntry.SetRange("Variant Code", ItemJnlLine."Variant Code");
        ItemLedgEntry.SetRange("Location Code", ItemJnlLine."Location Code");
        ItemLedgEntry.SetRange(Open, true);
        ItemLedgEntry.SetRange(Positive, true);
        if SerialNo <> '' then
            ItemLedgEntry.SetRange("Serial No.", SerialNo);
        if LotNo <> '' then
            ItemLedgEntry.SetRange("Lot No.", LotNo);
        if ItemLedgEntry.FindFirst() then
            exit(ItemLedgEntry."Expiration Date");
        exit(0D);
    end;

    local procedure CheckLocation(LocationCode: Code[10])
    var
        Location: Record Location;
    begin
        if LocationCode = '' then
            exit;
        Location.Get(LocationCode);
        if Location."Directed Put-away and Pick" then
            Error(DirectedNotSupportedErr, LocationCode);
    end;

    local procedure EnsureReclassBatch()
    var
        ItemJnlTemplate: Record "Item Journal Template";
        ItemJnlBatch: Record "Item Journal Batch";
        SourceCodeSetup: Record "Source Code Setup";
    begin
        if not ItemJnlTemplate.Get(ReclassTemplateTok) then begin
            if SourceCodeSetup.Get() then;
            ItemJnlTemplate.Init();
            ItemJnlTemplate.Name := ReclassTemplateTok;
            ItemJnlTemplate.Description := ReclassTemplateDescTxt;
            ItemJnlTemplate.Validate(Type, ItemJnlTemplate.Type::Transfer);
            ItemJnlTemplate."Source Code" := SourceCodeSetup."Item Reclass. Journal";
            ItemJnlTemplate.Insert(true);
        end;
        if not ItemJnlBatch.Get(ReclassTemplateTok, ReclassBatchTok) then begin
            ItemJnlBatch.Init();
            ItemJnlBatch."Journal Template Name" := ReclassTemplateTok;
            ItemJnlBatch.Name := ReclassBatchTok;
            ItemJnlBatch.Description := ReclassTemplateDescTxt;
            ItemJnlBatch."No. Series" := '';
            ItemJnlBatch."Posting No. Series" := '';
            ItemJnlBatch.Insert(true);
        end;
    end;
    #endregion

    #region Uplanlagt optælling
    /// <summary>
    /// Som Tasklet: varen tælles på én placering, og forskellen til det beregnede antal bogføres
    /// straks via en lageropgørelseskladde (opreguleringer/nedreguleringer med placering).
    /// Quantity = optalt antal (i enheden), Result Text = besked til appen.
    /// </summary>
    local procedure PostUnplannedCount(var ScannerTrans: Record "JKF Scanner Transaction")
    var
        Item: Record Item;
        ItemJnlLine: Record "Item Journal Line";
        UnitOfMeasureCode: Code[10];
        QtyPerUoM: Decimal;
        CalcQty: Decimal;
    begin
        ScannerTrans.TestField("Item No.");
        ScannerTrans.TestField("Location Code");
        if ScannerTrans.Quantity < 0 then
            Error(QtyNegativeErr);
        CheckLocation(ScannerTrans."Location Code");
        Item.Get(ScannerTrans."Item No.");
        if IsItemTracked(Item) then
            Error(CountTrackedErr, Item."No.");

        UnitOfMeasureCode := ScannerTrans."Unit of Measure Code";
        if UnitOfMeasureCode = '' then
            UnitOfMeasureCode := Item."Base Unit of Measure";
        QtyPerUoM := GetQtyPerUoM(Item, UnitOfMeasureCode);
        CalcQty := Round(CalcQtyOnBinBase(ScannerTrans, UnitOfMeasureCode) / QtyPerUoM, 0.00001);

        ScannerTrans."Document No." := StrSubstNo(DocNoTok, ScannerTrans."Entry No.");
        ScannerTrans."Unit of Measure Code" := UnitOfMeasureCode;

        if CalcQty = ScannerTrans.Quantity then begin
            ScannerTrans."Result Text" := CopyStr(StrSubstNo(CountNoDiffTxt, Format(ScannerTrans.Quantity), UnitOfMeasureCode, ScannerTrans."Bin Code"), 1, MaxStrLen(ScannerTrans."Result Text"));
            ScannerTrans.Status := ScannerTrans.Status::Processed;
            ScannerTrans."Processed At" := CurrentDateTime();
            ScannerTrans.Modify();
            exit;
        end;

        EnsureCountBatch();
        ItemJnlLine.SetRange("Journal Template Name", CountTemplateTok);
        ItemJnlLine.SetRange("Journal Batch Name", ReclassBatchTok);
        ItemJnlLine.DeleteAll(true);

        ItemJnlLine.Init();
        ItemJnlLine."Journal Template Name" := CountTemplateTok;
        ItemJnlLine."Journal Batch Name" := ReclassBatchTok;
        ItemJnlLine."Line No." := 10000;
        ItemJnlLine.Validate("Posting Date", WorkDate());
        ItemJnlLine.Validate("Document No.", ScannerTrans."Document No.");
        ItemJnlLine.Validate("Item No.", ScannerTrans."Item No.");
        if ScannerTrans."Variant Code" <> '' then
            ItemJnlLine.Validate("Variant Code", ScannerTrans."Variant Code");
        ItemJnlLine.Validate("Location Code", ScannerTrans."Location Code");
        if ScannerTrans."Bin Code" <> '' then
            ItemJnlLine.Validate("Bin Code", ScannerTrans."Bin Code");
        ItemJnlLine.Validate("Unit of Measure Code", UnitOfMeasureCode);
        ItemJnlLine."Phys. Inventory" := true;
        ItemJnlLine.Validate("Qty. (Calculated)", CalcQty);
        ItemJnlLine.Validate("Qty. (Phys. Inventory)", ScannerTrans.Quantity);
        ItemJnlLine.Insert(true);

        Codeunit.Run(Codeunit::"Item Jnl.-Post Batch", ItemJnlLine);

        ScannerTrans."Result Text" := CopyStr(StrSubstNo(CountPostedTxt, Format(ScannerTrans.Quantity), UnitOfMeasureCode, ScannerTrans."Bin Code", Format(CalcQty), Format(ScannerTrans.Quantity - CalcQty)), 1, MaxStrLen(ScannerTrans."Result Text"));
        ScannerTrans.Status := ScannerTrans.Status::Processed;
        ScannerTrans."Processed At" := CurrentDateTime();
        ScannerTrans.Modify();
    end;

    /// <summary>Beholdning (basisenhed) for vare/variant/enhed på placeringen – eller på lokationen uden placeringer.</summary>
    local procedure CalcQtyOnBinBase(ScannerTrans: Record "JKF Scanner Transaction"; UnitOfMeasureCode: Code[10]): Decimal
    var
        WhseEntry: Record "Warehouse Entry";
        ItemLedgEntry: Record "Item Ledger Entry";
    begin
        if ScannerTrans."Bin Code" <> '' then begin
            WhseEntry.SetRange("Item No.", ScannerTrans."Item No.");
            WhseEntry.SetRange("Bin Code", ScannerTrans."Bin Code");
            WhseEntry.SetRange("Location Code", ScannerTrans."Location Code");
            WhseEntry.SetRange("Variant Code", ScannerTrans."Variant Code");
            WhseEntry.SetRange("Unit of Measure Code", UnitOfMeasureCode);
            WhseEntry.CalcSums("Qty. (Base)");
            exit(WhseEntry."Qty. (Base)");
        end;
        ItemLedgEntry.SetRange("Item No.", ScannerTrans."Item No.");
        ItemLedgEntry.SetRange("Location Code", ScannerTrans."Location Code");
        ItemLedgEntry.SetRange("Variant Code", ScannerTrans."Variant Code");
        ItemLedgEntry.CalcSums(Quantity);
        exit(ItemLedgEntry.Quantity);
    end;

    local procedure GetQtyPerUoM(Item: Record Item; UnitOfMeasureCode: Code[10]): Decimal
    var
        ItemUoM: Record "Item Unit of Measure";
    begin
        if ItemUoM.Get(Item."No.", UnitOfMeasureCode) then
            if ItemUoM."Qty. per Unit of Measure" <> 0 then
                exit(ItemUoM."Qty. per Unit of Measure");
        exit(1);
    end;

    local procedure IsItemTracked(Item: Record Item): Boolean
    var
        ItemTrackingCode: Record "Item Tracking Code";
    begin
        if Item."Item Tracking Code" = '' then
            exit(false);
        if not ItemTrackingCode.Get(Item."Item Tracking Code") then
            exit(false);
        exit(
            ItemTrackingCode."SN Specific Tracking" or ItemTrackingCode."SN Warehouse Tracking" or
            ItemTrackingCode."Lot Specific Tracking" or ItemTrackingCode."Lot Warehouse Tracking");
    end;

    local procedure EnsureCountBatch()
    var
        ItemJnlTemplate: Record "Item Journal Template";
        ItemJnlBatch: Record "Item Journal Batch";
        SourceCodeSetup: Record "Source Code Setup";
    begin
        if not ItemJnlTemplate.Get(CountTemplateTok) then begin
            if SourceCodeSetup.Get() then;
            ItemJnlTemplate.Init();
            ItemJnlTemplate.Name := CountTemplateTok;
            ItemJnlTemplate.Description := CountTemplateDescTxt;
            ItemJnlTemplate.Validate(Type, ItemJnlTemplate.Type::"Phys. Inventory");
            ItemJnlTemplate."Source Code" := SourceCodeSetup."Phys. Inventory Journal";
            ItemJnlTemplate.Insert(true);
        end;
        if not ItemJnlBatch.Get(CountTemplateTok, ReclassBatchTok) then begin
            ItemJnlBatch.Init();
            ItemJnlBatch."Journal Template Name" := CountTemplateTok;
            ItemJnlBatch.Name := ReclassBatchTok;
            ItemJnlBatch.Description := CountTemplateDescTxt;
            ItemJnlBatch."No. Series" := '';
            ItemJnlBatch."Posting No. Series" := '';
            ItemJnlBatch.Insert(true);
        end;
    end;
    #endregion

    #region Pluk
    local procedure ValidatePickLine(var ScannerTrans: Record "JKF Scanner Transaction")
    var
        TakeLine: Record "Warehouse Activity Line";
    begin
        if ScannerTrans.Quantity <= 0 then
            Error(QtyMustBePositiveErr);
        TakeLine.Get(TakeLine."Activity Type"::Pick, ScannerTrans."Activity No.", ScannerTrans."Activity Line No.");
        if TakeLine."Action Type" <> TakeLine."Action Type"::Take then
            Error(NotTakeLineErr, TakeLine."Line No.", TakeLine."No.");
        if ScannerTrans.Quantity > TakeLine."Qty. Outstanding" then
            Error(TooMuchErr, TakeLine."Qty. Outstanding", TakeLine."Item No.", TakeLine."Line No.");
        if ScannerTrans."Package No." <> '' then
            ScannerTrans."Package No." := CopyStr(UpperCase(ScannerTrans."Package No."), 1, MaxStrLen(ScannerTrans."Package No."));
        ScannerTrans."Item No." := TakeLine."Item No.";
        ScannerTrans."Location Code" := TakeLine."Location Code";
        if ScannerTrans."Bin Code" = '' then
            ScannerTrans."Bin Code" := TakeLine."Bin Code";
        ScannerTrans.Modify();
        // Linjen bliver stående som "Afventer" indtil appen sender PickRegister.
    end;

    local procedure RegisterPick(var ScannerTrans: Record "JKF Scanner Transaction")
    var
        WhseActivHeader: Record "Warehouse Activity Header";
        WhseActivLine: Record "Warehouse Activity Line";
        PendingTrans: Record "JKF Scanner Transaction";
        TakeLine: Record "Warehouse Activity Line";
        WhseActivRegister: Codeunit "Whse.-Activity-Register";
        OnlyLineNos: List of [Integer];
        UsedEntryNos: List of [Integer];
        EntryNo: Integer;
    begin
        WhseActivHeader.Get(WhseActivHeader.Type::Pick, ScannerTrans."Activity No.");
        if ScannerTrans."Line Nos." <> '' then
            ParseLineNos(ScannerTrans."Line Nos.", OnlyLineNos);
        ScannerTrans."Location Code" := WhseActivHeader."Location Code";

        // 1) Nulstil "Håndteringsantal" på alle linjer, så kun det scannede bliver registreret.
        WhseActivLine.SetRange("Activity Type", WhseActivLine."Activity Type"::Pick);
        WhseActivLine.SetRange("No.", WhseActivHeader."No.");
        if WhseActivLine.FindSet(true) then
            repeat
                if WhseActivLine."Qty. to Handle" <> 0 then begin
                    WhseActivLine.Validate("Qty. to Handle", 0);
                    WhseActivLine.Modify(true);
                end;
            until WhseActivLine.Next() = 0;

        // 2) Læg de scannede antal på tag- og læg-linjerne.
        PendingTrans.SetCurrentKey(Type, "Activity No.", Status);
        PendingTrans.SetRange(Type, PendingTrans.Type::PickLine);
        PendingTrans.SetRange("Activity No.", WhseActivHeader."No.");
        PendingTrans.SetRange(Status, PendingTrans.Status::Pending);
        // Nyere app: kun linjer fra dette tryk på Bogfør (rester fra fejlede forsøg tælles ikke med)
        if ScannerTrans."Register Id" <> '' then
            PendingTrans.SetRange("Register Id", ScannerTrans."Register Id");
        if PendingTrans.FindSet() then
            repeat
                if (OnlyLineNos.Count() = 0) or OnlyLineNos.Contains(PendingTrans."Activity Line No.") then begin
                    TakeLine.Get(TakeLine."Activity Type"::Pick, WhseActivHeader."No.", PendingTrans."Activity Line No.");
                    AddQtyToHandle(TakeLine, PendingTrans.Quantity, PendingTrans."Package No.");
                    UsedEntryNos.Add(PendingTrans."Entry No.");
                end;
            until PendingTrans.Next() = 0;

        // 3) Registrér med standard-codeunit.
        WhseActivLine.Reset();
        WhseActivLine.SetRange("Activity Type", WhseActivLine."Activity Type"::Pick);
        WhseActivLine.SetRange("No.", WhseActivHeader."No.");
        WhseActivLine.SetFilter("Qty. to Handle", '<>0');
        if WhseActivLine.IsEmpty() then
            Error(NothingToRegisterErr, WhseActivHeader."No.");
        WhseActivLine.SetRange("Qty. to Handle");
        WhseActivLine.FindFirst();
        WhseActivRegister.ShowHideDialog(true);
        WhseActivRegister.Run(WhseActivLine);

        foreach EntryNo in UsedEntryNos do begin
            PendingTrans.Get(EntryNo);
            PendingTrans.Status := PendingTrans.Status::Processed;
            PendingTrans."Processed At" := CurrentDateTime();
            PendingTrans.Modify();
        end;
        ScannerTrans.Status := ScannerTrans.Status::Processed;
        ScannerTrans."Processed At" := CurrentDateTime();
        ScannerTrans.Modify();
    end;

    local procedure AddQtyToHandle(var TakeLine: Record "Warehouse Activity Line"; Qty: Decimal; PackageNo: Code[20])
    var
        PlaceLine: Record "Warehouse Activity Line";
    begin
        if TakeLine."Qty. to Handle" + Qty > TakeLine."Qty. Outstanding" then
            Error(TooMuchErr, TakeLine."Qty. Outstanding", TakeLine."Item No.", TakeLine."Line No.");
        TakeLine.Validate("Qty. to Handle", TakeLine."Qty. to Handle" + Qty);
        // Pakkenr. (Tasklet-tilretning "Mobile WMS Pick Mgt_EVAS"): gemmes på pluklinjen
        if PackageNo <> '' then
            TakeLine.Validate("Package No._EVAS", PackageNo);
        TakeLine.Modify(true);

        if not FindPlaceLine(TakeLine, PlaceLine) then
            Error(NoPlaceLineErr, TakeLine."Line No.", TakeLine."No.");
        if PlaceLine."Qty. per Unit of Measure" = TakeLine."Qty. per Unit of Measure" then
            PlaceLine.Validate("Qty. to Handle", TakeLine."Qty. to Handle")
        else
            PlaceLine.Validate("Qty. to Handle", Round(TakeLine."Qty. to Handle (Base)" / PlaceLine."Qty. per Unit of Measure", 0.00001));
        if PackageNo <> '' then
            PlaceLine.Validate("Package No._EVAS", PackageNo);
        PlaceLine.Modify(true);
    end;

    /// <summary>Læg-linjen er den første efterfølgende læg-linje for samme kildelinje.</summary>
    local procedure FindPlaceLine(TakeLine: Record "Warehouse Activity Line"; var PlaceLine: Record "Warehouse Activity Line"): Boolean
    begin
        PlaceLine.Reset();
        PlaceLine.SetRange("Activity Type", TakeLine."Activity Type");
        PlaceLine.SetRange("No.", TakeLine."No.");
        PlaceLine.SetFilter("Line No.", '>%1', TakeLine."Line No.");
        PlaceLine.SetRange("Action Type", PlaceLine."Action Type"::Place);
        PlaceLine.SetRange("Source Type", TakeLine."Source Type");
        PlaceLine.SetRange("Source Subtype", TakeLine."Source Subtype");
        PlaceLine.SetRange("Source No.", TakeLine."Source No.");
        PlaceLine.SetRange("Source Line No.", TakeLine."Source Line No.");
        PlaceLine.SetRange("Whse. Document No.", TakeLine."Whse. Document No.");
        PlaceLine.SetRange("Whse. Document Line No.", TakeLine."Whse. Document Line No.");
        PlaceLine.SetRange("Breakbulk No.", TakeLine."Breakbulk No.");
        exit(PlaceLine.FindFirst());
    end;
    #endregion

    #region Opdater placeringer på pluk
    /// <summary>
    /// Plukket kan være oprettet dagen før, og varerne kan være flyttet siden. Tag-linjer, hvis
    /// placering ikke længere har nok tilgængeligt, får ny placering: først varens standardplacering
    /// (hvis den har nok), ellers den placering med mest tilgængeligt (hvis den har nok).
    /// Linjer der stadig kan plukkes hvor de står, røres ikke.
    /// Springes over: linjer appen allerede har scannet (Skip Line Nos.), delvist håndterede linjer,
    /// linjer med lot/serie/pakke og nedbrydningslinjer.
    /// Resultat: Quantity = antal ændrede linjer, Result Text = besked til appen.
    /// </summary>
    local procedure RefreshPickBins(var ScannerTrans: Record "JKF Scanner Transaction")
    var
        WhseActivHeader: Record "Warehouse Activity Header";
        Location: Record Location;
        TakeLine: Record "Warehouse Activity Line";
        LineNos: List of [Integer];
        SkipLineNos: List of [Integer];
        LineNo: Integer;
        NewBinCode: Code[20];
        Changed: Integer;
        NotCovered: Integer;
        NotCoveredItems: Text;
        Result: Text;
    begin
        WhseActivHeader.Get(WhseActivHeader.Type::Pick, ScannerTrans."Activity No.");
        ScannerTrans."Location Code" := WhseActivHeader."Location Code";
        Location.Get(WhseActivHeader."Location Code");

        if Location."Bin Mandatory" and not Location."Directed Put-away and Pick" then begin
            ParseLineNos(ScannerTrans."Skip Line Nos.", SkipLineNos);

            // Saml linjenumre først, så ændring af placering ikke forstyrrer løkken.
            TakeLine.SetRange("Activity Type", TakeLine."Activity Type"::Pick);
            TakeLine.SetRange("No.", WhseActivHeader."No.");
            TakeLine.SetRange("Action Type", TakeLine."Action Type"::Take);
            TakeLine.SetFilter("Qty. Outstanding", '>0');
            if TakeLine.FindSet() then
                repeat
                    if not SkipLineNos.Contains(TakeLine."Line No.") then
                        LineNos.Add(TakeLine."Line No.");
                until TakeLine.Next() = 0;

            foreach LineNo in LineNos do begin
                TakeLine.Get(TakeLine."Activity Type"::Pick, WhseActivHeader."No.", LineNo);
                if CanChangeBin(TakeLine) then
                    if AvailToTake(TakeLine, TakeLine."Bin Code") < TakeLine."Qty. Outstanding (Base)" then
                        if FindBetterBin(TakeLine, Location, NewBinCode) then begin
                            TakeLine.Validate("Bin Code", NewBinCode);
                            TakeLine.Modify(true);
                            Changed += 1;
                        end else begin
                            NotCovered += 1;
                            if StrPos(NotCoveredItems, TakeLine."Item No.") = 0 then begin
                                if NotCoveredItems <> '' then
                                    NotCoveredItems += ', ';
                                NotCoveredItems += TakeLine."Item No.";
                            end;
                        end;
            end;
        end;

        if Changed = 1 then
            Result := OneLineChangedTxt
        else
            if Changed > 1 then
                Result := StrSubstNo(LinesChangedTxt, Changed);
        if NotCovered > 0 then begin
            if Result <> '' then
                Result += ' ';
            Result += StrSubstNo(NotCoveredTxt, NotCoveredItems);
        end;

        ScannerTrans.Quantity := Changed;
        ScannerTrans."Result Text" := CopyStr(Result, 1, MaxStrLen(ScannerTrans."Result Text"));
        ScannerTrans.Status := ScannerTrans.Status::Processed;
        ScannerTrans."Processed At" := CurrentDateTime();
        ScannerTrans.Modify();
    end;

    local procedure CanChangeBin(TakeLine: Record "Warehouse Activity Line"): Boolean
    begin
        exit(
            (TakeLine."Item No." <> '') and
            (TakeLine."Qty. Handled (Base)" = 0) and
            (TakeLine."Breakbulk No." = 0) and
            (TakeLine."Lot No." = '') and
            (TakeLine."Serial No." = '') and
            (TakeLine."Package No." = ''));
    end;

    /// <summary>
    /// Hvad der kan tages fra placeringen (basisenhed) for linjens vare/variant/enhed:
    /// lagerposter minus andre åbne tag-linjer på placeringen. Linjen selv tæller ikke med.
    /// </summary>
    local procedure AvailToTake(TakeLine: Record "Warehouse Activity Line"; BinCode: Code[20]): Decimal
    var
        WhseEntry: Record "Warehouse Entry";
        OtherTake: Record "Warehouse Activity Line";
        Qty: Decimal;
    begin
        if BinCode = '' then
            exit(0);
        WhseEntry.SetRange("Item No.", TakeLine."Item No.");
        WhseEntry.SetRange("Bin Code", BinCode);
        WhseEntry.SetRange("Location Code", TakeLine."Location Code");
        WhseEntry.SetRange("Variant Code", TakeLine."Variant Code");
        WhseEntry.SetRange("Unit of Measure Code", TakeLine."Unit of Measure Code");
        WhseEntry.CalcSums("Qty. (Base)");
        Qty := WhseEntry."Qty. (Base)";

        OtherTake.SetRange("Item No.", TakeLine."Item No.");
        OtherTake.SetRange("Bin Code", BinCode);
        OtherTake.SetRange("Location Code", TakeLine."Location Code");
        OtherTake.SetRange("Action Type", OtherTake."Action Type"::Take);
        OtherTake.SetRange("Variant Code", TakeLine."Variant Code");
        OtherTake.SetRange("Unit of Measure Code", TakeLine."Unit of Measure Code");
        OtherTake.CalcSums("Qty. Outstanding (Base)");
        Qty -= OtherTake."Qty. Outstanding (Base)";

        if TakeLine."Bin Code" = BinCode then
            Qty += TakeLine."Qty. Outstanding (Base)";
        exit(Qty);
    end;

    local procedure FindBetterBin(TakeLine: Record "Warehouse Activity Line"; Location: Record Location; var NewBinCode: Code[20]): Boolean
    var
        BinContent: Record "Bin Content";
        PlaceLine: Record "Warehouse Activity Line";
        PlaceBinCode: Code[20];
        Avail: Decimal;
        BestAvail: Decimal;
        BestBinCode: Code[20];
    begin
        NewBinCode := '';
        if FindPlaceLine(TakeLine, PlaceLine) then
            PlaceBinCode := PlaceLine."Bin Code";

        BinContent.SetRange("Location Code", TakeLine."Location Code");
        BinContent.SetRange("Item No.", TakeLine."Item No.");
        BinContent.SetRange("Variant Code", TakeLine."Variant Code");
        BinContent.SetRange("Unit of Measure Code", TakeLine."Unit of Measure Code");
        BinContent.SetFilter("Bin Code", '<>%1', TakeLine."Bin Code");
        if not BinContent.FindSet() then
            exit(false);
        repeat
            if IsPickableBin(BinContent, Location, PlaceBinCode) then begin
                Avail := AvailToTake(TakeLine, BinContent."Bin Code");
                if Avail >= TakeLine."Qty. Outstanding (Base)" then begin
                    if BinContent.Default then begin
                        NewBinCode := BinContent."Bin Code";
                        exit(true);
                    end;
                    if Avail > BestAvail then begin
                        BestAvail := Avail;
                        BestBinCode := BinContent."Bin Code";
                    end;
                end;
            end;
        until BinContent.Next() = 0;

        NewBinCode := BestBinCode;
        exit(NewBinCode <> '');
    end;

    local procedure IsPickableBin(BinContent: Record "Bin Content"; Location: Record Location; PlaceBinCode: Code[20]): Boolean
    var
        Bin: Record Bin;
        BinType: Record "Bin Type";
    begin
        if BinContent."Bin Code" in ['', PlaceBinCode, Location."Shipment Bin Code", Location."Receipt Bin Code"] then
            exit(false);
        if BinContent.Dedicated then
            exit(false);
        if BinContent."Block Movement" in [BinContent."Block Movement"::Outbound, BinContent."Block Movement"::All] then
            exit(false);
        if not Bin.Get(BinContent."Location Code", BinContent."Bin Code") then
            exit(false);
        if Bin."Block Movement" in [Bin."Block Movement"::Outbound, Bin."Block Movement"::All] then
            exit(false);
        if Bin."Bin Type Code" <> '' then
            if BinType.Get(Bin."Bin Type Code") then
                if not BinType.Pick then
                    exit(false);
        exit(true);
    end;

    local procedure ParseLineNos(LineNosText: Text; var LineNos: List of [Integer])
    var
        Part: Text;
        LineNo: Integer;
    begin
        foreach Part in LineNosText.Split(',') do
            if Evaluate(LineNo, Part.Trim()) then
                LineNos.Add(LineNo);
    end;
    #endregion
}
