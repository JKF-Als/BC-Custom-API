namespace JKF.ProductionOrders;

using Microsoft.Manufacturing.Document;
using Microsoft.Inventory.Tracking;
using Microsoft.Sales.Document;

/// Shows the sales order a released production order is made for.
/// The link is found through reservations: when a production order is
/// created from a sales order (order-to-order), BC reserves the sales line
/// against the production order line. For sub-assemblies the production
/// order is reserved against a component of a parent production order, so
/// the parent is followed up until a sales line is reached.
pageextension 50216 "Rel. Prod. Orders Sales Order" extends "Released Production Orders"
{
    layout
    {
        addafter("Source No.")
        {
            field(SalesOrderNo_JKF; SalesOrderNo)
            {
                ApplicationArea = Manufacturing;
                Caption = 'Salgsordrenr.';
                ToolTip = 'Viser den salgsordre, produktionsordren er reserveret til. Findes via reservationer, også gennem overliggende produktionsordrer.';
                Editable = false;

                trigger OnDrillDown()
                var
                    SalesHeader: Record "Sales Header";
                begin
                    if FirstSalesOrderNo = '' then
                        exit;
                    if SalesHeader.Get(SalesHeader."Document Type"::Order, FirstSalesOrderNo) then
                        Page.Run(Page::"Sales Order", SalesHeader);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        SalesOrderNo := '';
        FirstSalesOrderNo := '';
        CollectSalesOrders(Rec.Status, Rec."No.", 0);
    end;

    local procedure CollectSalesOrders(ProdOrderStatus: Enum "Production Order Status"; ProdOrderNo: Code[20]; Depth: Integer)
    var
        SupplyEntry: Record "Reservation Entry";
        DemandEntry: Record "Reservation Entry";
        ParentStatus: Enum "Production Order Status";
    begin
        if Depth > 5 then
            exit;

        SupplyEntry.SetCurrentKey("Source ID", "Source Ref. No.", "Source Type", "Source Subtype", "Source Batch Name", "Source Prod. Order Line");
        SupplyEntry.SetRange("Source ID", ProdOrderNo);
        SupplyEntry.SetRange("Source Type", Database::"Prod. Order Line");
        SupplyEntry.SetRange("Source Subtype", ProdOrderStatus.AsInteger());
        SupplyEntry.SetRange("Reservation Status", SupplyEntry."Reservation Status"::Reservation);
        SupplyEntry.SetRange(Positive, true);
        if not SupplyEntry.FindSet() then
            exit;

        repeat
            if DemandEntry.Get(SupplyEntry."Entry No.", false) then
                case DemandEntry."Source Type" of
                    Database::"Sales Line":
                        if DemandEntry."Source Subtype" = DemandEntry."Source Subtype"::"1" then
                            AddSalesOrder(DemandEntry."Source ID");
                    Database::"Prod. Order Component":
                        begin
                            ParentStatus := Enum::"Production Order Status".FromInteger(DemandEntry."Source Subtype");
                            CollectSalesOrders(ParentStatus, DemandEntry."Source ID", Depth + 1);
                        end;
                end;
        until SupplyEntry.Next() = 0;
    end;

    local procedure AddSalesOrder(SalesOrderNoToAdd: Code[20])
    begin
        if SalesOrderNoToAdd = '' then
            exit;
        if FirstSalesOrderNo = '' then
            FirstSalesOrderNo := SalesOrderNoToAdd;
        if StrPos(', ' + SalesOrderNo + ',', ', ' + SalesOrderNoToAdd + ',') > 0 then
            exit;
        if SalesOrderNo = '' then
            SalesOrderNo := SalesOrderNoToAdd
        else
            SalesOrderNo := CopyStr(SalesOrderNo + ', ' + SalesOrderNoToAdd, 1, MaxStrLen(SalesOrderNo));
    end;

    var
        SalesOrderNo: Text[250];
        FirstSalesOrderNo: Code[20];
}
