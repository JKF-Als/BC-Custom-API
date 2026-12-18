namespace JKF.CustomerPortal;

using Microsoft.Warehouse.History;

// Customer portal (myJKF): packing notes (one per colli/pallet) for a sales order.
// The table comes from the "JKF Customizations" partner app, the same table the Bühler flow uses.
// One warehouse shipment can have several packing notes, because one shipment can have several pallets.
// Read-only. The OCT filters on customerNumber (and lastModifiedAt for the nightly job).
// The PDF of one packing note is report 60016 "Packing List_EVAS" (see codeunit "JKF Portal Pdf Builder").
page 50335 "JKF Portal Packing Notes"
{
    PageType = API;
    APIPublisher = 'jkf';
    APIGroup = 'portal';
    APIVersion = 'v1.0';
    EntityName = 'portalPackingNote';
    EntitySetName = 'portalPackingNotes';
    SourceTable = "Packing Note Header_EVAS";
    ODataKeyFields = SystemId;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Editable = false;
    Extensible = false;
    DataAccessIntent = ReadOnly;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(id; Rec.SystemId) { }
                field(lastModifiedAt; Rec.SystemModifiedAt) { }
                field(number; Rec."No.") { }
                // The customer that owns the packing note. The OCT filters on it, and the PDF builder checks it.
                field(customerNumber; Rec."Sell-to Customer No.") { }
                field(salesOrderNumber; Rec."Sales Order No.") { }
                // The posted delivery note (Sales Shipment Header) the packing note belongs to.
                // Found through the posted warehouse shipment, because the partner app leaves
                // "Sales Shipment No." empty (see FindSalesShipment). Empty when not posted yet or unclear.
                field(salesShipmentNumber; SalesShipmentNo) { }
                // True when the warehouse shipment of this packing note is posted (fully or partly).
                // Can be true while salesShipmentNumber is empty: see FindSalesShipment.
                field(isShipped; IsShipped) { }
                // Source No. is a Warehouse Shipment (7320) no. or a Posted Whse. Shipment (7322) no., see "Source Type".
                field(sourceType; Rec."Source Type") { }
                field(warehouseShipmentNumber; Rec."Source No.") { }
                field(documentDate; Rec."Document Date") { }
                field(colliNumber; Rec."Colli No.") { }
                field(totalNetWeightKg; Rec."Total Net Weight (Kg)") { }
                field(totalWeightKg; Rec."Total Weight (Kg)") { }
                field(length; Rec.Length) { }
                field(width; Rec.Width) { }
                field(height; Rec.Height) { }
            }
        }
    }

    var
        SalesShipmentNo: Code[20];
        IsShipped: Boolean;

    trigger OnAfterGetRecord()
    begin
        FindSalesShipment();
    end;

    // Sets SalesShipmentNo and IsShipped for the current packing note.
    // 1. If the partner app filled "Sales Shipment No.", use it.
    // 2. Otherwise go through the posted warehouse shipment(s) (7322/7323): its lines for this sales order
    //    carry the posted delivery note no. ("Posted Source No.").
    // A warehouse shipment can be posted in parts, giving several delivery notes. Then only the
    // delivery notes that contain the sales lines on this packing note are kept. If still more than
    // one is left, the colli cannot be placed: SalesShipmentNo stays empty, but IsShipped is true.
    local procedure FindSalesShipment()
    var
        PostedWhseShptHeader: Record "Posted Whse. Shipment Header";
        Candidates: List of [Code[20]];
        Matching: List of [Code[20]];
        Candidate: Code[20];
    begin
        SalesShipmentNo := Rec."Sales Shipment No.";
        IsShipped := SalesShipmentNo <> '';
        if IsShipped then
            exit;

        case Rec."Source Type" of
            Rec."Source Type"::"Warehouse Shipment":
                PostedWhseShptHeader.SetRange("Whse. Shipment No.", Rec."Source No.");
            Rec."Source Type"::"Posted Warehouse Shipment":
                PostedWhseShptHeader.SetRange("No.", Rec."Source No.");
            else
                exit;
        end;
        if Rec."Source No." = '' then
            exit;
        if not PostedWhseShptHeader.FindSet() then
            exit;

        IsShipped := true;
        repeat
            AddDeliveryNotes(PostedWhseShptHeader."No.", Candidates);
        until PostedWhseShptHeader.Next() = 0;

        if Candidates.Count() = 1 then begin
            SalesShipmentNo := Candidates.Get(1);
            exit;
        end;

        // Posted in parts: keep the delivery notes that contain one of this packing note's sales lines.
        foreach Candidate in Candidates do
            if HasPackedLine(Candidate) then
                Matching.Add(Candidate);
        if Matching.Count() = 1 then
            SalesShipmentNo := Matching.Get(1);
    end;

    // Adds the distinct delivery notes (posted sales shipments) of this sales order in one posted warehouse shipment.
    local procedure AddDeliveryNotes(PostedWhseShipmentNo: Code[20]; var Candidates: List of [Code[20]])
    var
        PostedWhseShptLine: Record "Posted Whse. Shipment Line";
    begin
        PostedWhseShptLine.SetRange("No.", PostedWhseShipmentNo);
        PostedWhseShptLine.SetRange("Source Document", PostedWhseShptLine."Source Document"::"Sales Order");
        PostedWhseShptLine.SetRange("Source No.", Rec."Sales Order No.");
        PostedWhseShptLine.SetRange("Posted Source Document", PostedWhseShptLine."Posted Source Document"::"Posted Shipment");
        PostedWhseShptLine.SetFilter("Posted Source No.", '<>%1', '');
        if PostedWhseShptLine.FindSet() then
            repeat
                if not Candidates.Contains(PostedWhseShptLine."Posted Source No.") then
                    Candidates.Add(PostedWhseShptLine."Posted Source No.");
            until PostedWhseShptLine.Next() = 0;
    end;

    // True when the delivery note has a line for one of the sales lines on this packing note.
    // Packing Note Line_EVAS."Source Line No." is the sales line no. (the Bühler flow matches it the same way).
    local procedure HasPackedLine(DeliveryNoteNo: Code[20]): Boolean
    var
        PackingNoteLine: Record "Packing Note Line_EVAS";
        PostedWhseShptLine: Record "Posted Whse. Shipment Line";
    begin
        PackingNoteLine.SetRange("Document No.", Rec."No.");
        PackingNoteLine.SetFilter("Source Line No.", '<>0');
        if not PackingNoteLine.FindSet() then
            exit(false);
        PostedWhseShptLine.SetRange("Source Document", PostedWhseShptLine."Source Document"::"Sales Order");
        PostedWhseShptLine.SetRange("Source No.", Rec."Sales Order No.");
        PostedWhseShptLine.SetRange("Posted Source No.", DeliveryNoteNo);
        repeat
            PostedWhseShptLine.SetRange("Source Line No.", PackingNoteLine."Source Line No.");
            if not PostedWhseShptLine.IsEmpty() then
                exit(true);
        until PackingNoteLine.Next() = 0;
        exit(false);
    end;
}
