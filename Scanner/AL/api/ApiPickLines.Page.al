page 50344 "JKF API Pick Lines"
{
    PageType = API;
    APIPublisher = 'jkf';
    APIGroup = 'scanner';
    APIVersion = 'v1.0';
    EntityName = 'pickLine';
    EntitySetName = 'pickLines';
    EntityCaption = 'Pluklinje';
    EntitySetCaption = 'Pluklinjer';
    SourceTable = "Warehouse Activity Line";
    SourceTableView = sorting("Activity Type", "No.", "Sorting Sequence No.") where("Activity Type" = const(Pick));
    ODataKeyFields = SystemId;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    // ReadWrite: appen henter plukket igen lige efter bogføring, og den skrivebeskyttede kopi kan være bagud.
    DataAccessIntent = ReadWrite;

    layout
    {
        area(Content)
        {
            repeater(Records)
            {
                field(id; Rec.SystemId) { }
                field(pickNumber; Rec."No.") { }
                field(lineNumber; Rec."Line No.") { }
                field(actionType; Rec."Action Type") { }
                field(locationCode; Rec."Location Code") { }
                field(itemNumber; Rec."Item No.") { }
                field(variantCode; Rec."Variant Code") { }
                field(description; Rec.Description) { }
                field(description2; Rec."Description 2") { }
                field(binCode; Rec."Bin Code") { }
                field(zoneCode; Rec."Zone Code") { }
                field(quantity; Rec.Quantity) { }
                field(quantityOutstanding; Rec."Qty. Outstanding") { }
                field(quantityToHandle; Rec."Qty. to Handle") { }
                field(unitOfMeasureCode; Rec."Unit of Measure Code") { }
                field(qtyPerUnitOfMeasure; Rec."Qty. per Unit of Measure") { }
                field(sourceNumber; Rec."Source No.") { }
                field(sourceLineNumber; Rec."Source Line No.") { }
                field(lotNumber; Rec."Lot No.") { }
                field(serialNumber; Rec."Serial No.") { }
                field(breakbulkNumber; Rec."Breakbulk No.") { }
                field(sortingSequenceNumber; Rec."Sorting Sequence No.") { }

                // --- Tasklet-tilretninger fra Elbek & Vejrup (JKF Customizations) ---
                field(placeBinCode; Rec."MOB Place Line Bin Code_EVAS") { }      // vises som "fra --> til"
                field(marking; Rec.Marking_EVAS) { }                              // [M]
                field(hasComments; HasComments) { }                               // [C]
                field(packageNumber; Rec."Package No._EVAS") { }
                field(packageNumberRequired; PackageNoRequired) { }               // kunde bruger pakkeliste
                field(itemTracked; ItemTracked) { }                               // sammenlægges ikke
                field(sourceDocument; SourceDocument) { }
                field(billToName; BillToName) { }
                field(externalDocumentNumber; ExternalDocNo) { }
                field(shipToName; ShipToName) { }
                field(shipToAddress; ShipToAddress) { }
                field(shipToAddress2; ShipToAddress2) { }
                field(shipToPostCode; ShipToPostCode) { }
                field(shipToCity; ShipToCity) { }
            }
        }
    }

    var
        HasComments: Boolean;
        PackageNoRequired: Boolean;
        ItemTracked: Boolean;
        SourceDocument: Text[50];
        BillToName: Text[100];
        ExternalDocNo: Code[35];
        ShipToName: Text[100];
        ShipToAddress: Text[100];
        ShipToAddress2: Text[50];
        ShipToPostCode: Code[20];
        ShipToCity: Text[30];
        CachedSourceKey: Text;
        CachedPickNo: Code[20];
        CachedPackageNoRequired: Boolean;

    trigger OnAfterGetRecord()
    var
        Item: Record Item;
        WhseShptLineComment: Record "Whse Shpmt Line Comment_EVAS";
    begin
        Rec.CalcFields("MOB Place Line Bin Code_EVAS", Marking_EVAS);

        HasComments := false;
        if Rec."Whse. Document Type" = Rec."Whse. Document Type"::Shipment then begin
            WhseShptLineComment.SetRange("Document No.", Rec."Whse. Document No.");
            WhseShptLineComment.SetRange("Document Line No.", Rec."Whse. Document Line No.");
            HasComments := not WhseShptLineComment.IsEmpty();
        end;

        ItemTracked := false;
        if Item.Get(Rec."Item No.") then
            ItemTracked := Item."Item Tracking Code" <> '';

        PackageNoRequired := GetPackageNoRequired();
        SourceDocument := Format(Rec."Source Document");
        LoadSourceHeader();
    end;

    /// Samme regel som "PackageNoIsAllowed" i Mobile WMS Pick Mgt_EVAS.
    local procedure GetPackageNoRequired(): Boolean
    var
        WhseActivHeader: Record "Warehouse Activity Header";
        Customer: Record Customer;
    begin
        if (Rec."Activity Type" <> Rec."Activity Type"::Pick) or (Rec."Whse. Document Type" <> Rec."Whse. Document Type"::Shipment) then
            exit(false);
        if Rec."No." = CachedPickNo then
            exit(CachedPackageNoRequired);
        CachedPickNo := Rec."No.";
        CachedPackageNoRequired := false;
        WhseActivHeader.SetAutoCalcFields("Customer No._EVAS");
        if WhseActivHeader.Get(Rec."Activity Type", Rec."No.") then
            if WhseActivHeader."Customer No._EVAS" <> '' then
                if Customer.Get(WhseActivHeader."Customer No._EVAS") then
                    CachedPackageNoRequired := Customer."Use Packing List_EVAS";
        exit(CachedPackageNoRequired);
    end;

    /// Kildedokumentets oplysninger (Mobile WMS Pick Mgt_EVAS + MobileWmsAdditionalInfo_EVAS).
    local procedure LoadSourceHeader()
    var
        SalesHeader: Record "Sales Header";
        PurchaseHeader: Record "Purchase Header";
        SourceKey: Text;
    begin
        SourceKey := Format(Rec."Source Document") + '|' + Rec."Source No.";
        if SourceKey = CachedSourceKey then
            exit;
        CachedSourceKey := SourceKey;
        Clear(BillToName);
        Clear(ExternalDocNo);
        Clear(ShipToName);
        Clear(ShipToAddress);
        Clear(ShipToAddress2);
        Clear(ShipToPostCode);
        Clear(ShipToCity);

        case Rec."Source Document" of
            Rec."Source Document"::"Sales Order":
                if SalesHeader.Get(SalesHeader."Document Type"::Order, Rec."Source No.") then begin
                    BillToName := SalesHeader."Bill-to Name";
                    ExternalDocNo := SalesHeader."External Document No.";
                    ShipToName := SalesHeader."Ship-to Name";
                    ShipToAddress := SalesHeader."Ship-to Address";
                    ShipToAddress2 := SalesHeader."Ship-to Address 2";
                    ShipToPostCode := SalesHeader."Ship-to Post Code";
                    ShipToCity := SalesHeader."Ship-to City";
                end;
            Rec."Source Document"::"Purchase Return Order":
                if PurchaseHeader.Get(PurchaseHeader."Document Type"::"Return Order", Rec."Source No.") then begin
                    BillToName := PurchaseHeader."Pay-to Name";
                    ShipToName := PurchaseHeader."Ship-to Name";
                    ShipToAddress := PurchaseHeader."Ship-to Address";
                    ShipToAddress2 := PurchaseHeader."Ship-to Address 2";
                    ShipToPostCode := PurchaseHeader."Ship-to Post Code";
                    ShipToCity := PurchaseHeader."Ship-to City";
                end;
        end;
    end;
}
