namespace JKF.CustomAPIs;

using Microsoft.Inventory.Item;
using Microsoft.Inventory.Ledger;
using Microsoft.Sales.Document;
using Microsoft.Sales.History;
using Microsoft.Warehouse.History;

// Read-only item lines of a posted sales shipment, with the customs data the
// JKF-Software "told" app needs to build a DMS export declaration.
page 50226 "JKF Customs Lines API"
{
    PageType = API;
    Caption = 'JKF Customs Lines API';
    APIPublisher = 'jkf';
    APIGroup = 'customs';
    APIVersion = 'v1.0';
    EntityName = 'customsShipmentLine';
    EntitySetName = 'customsShipmentLines';
    SourceTable = "Sales Shipment Line";
    SourceTableView = where(Type = const(Item), Quantity = filter(<> 0));
    ODataKeyFields = SystemId;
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
                field(id; Rec.SystemId)
                {
                    Caption = 'Id';
                    Editable = false;
                }
                field(shipmentNumber; Rec."Document No.")
                {
                    Caption = 'Shipment Number';
                    Editable = false;
                }
                field(lineNumber; Rec."Line No.")
                {
                    Caption = 'Line Number';
                    Editable = false;
                }
                field(itemNumber; Rec."No.")
                {
                    Caption = 'Item Number';
                    Editable = false;
                }
                field(description; Rec.Description)
                {
                    Caption = 'Description';
                    Editable = false;
                }
                field(quantity; Rec.Quantity)
                {
                    Caption = 'Quantity';
                    Editable = false;
                }
                field(unitOfMeasureCode; Rec."Unit of Measure Code")
                {
                    Caption = 'Unit of Measure Code';
                    Editable = false;
                }
                field(netWeight; Rec."Net Weight")
                {
                    Caption = 'Net Weight per Unit';
                    Editable = false;
                }
                field(grossWeight; Rec."Gross Weight")
                {
                    Caption = 'Gross Weight per Unit';
                    Editable = false;
                }
                field(tariffNumber; TariffNumber)
                {
                    Caption = 'Tariff Number';
                    Editable = false;
                }
                field(countryOfOriginCode; CountryOfOriginCode)
                {
                    Caption = 'Country of Origin Code';
                    Editable = false;
                }
                field(currencyCode; CurrencyCode)
                {
                    Caption = 'Currency Code';
                    Editable = false;
                }
                field(invoiceNumber; InvoiceNumber)
                {
                    Caption = 'Invoice Number';
                    Editable = false;
                }
                field(lineAmount; LineAmount)
                {
                    Caption = 'Line Amount';
                    Editable = false;
                }
                field(lineAmountLCY; LineAmountLCY)
                {
                    Caption = 'Line Amount (LCY)';
                    Editable = false;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.ReadIsolation := IsolationLevel::ReadCommitted;
    end;

    trigger OnAfterGetRecord()
    begin
        GetItemValues();
        GetAmounts();
    end;

    local procedure GetItemValues()
    var
        Item: Record Item;
    begin
        Clear(TariffNumber);
        Clear(CountryOfOriginCode);
        if Item.Get(Rec."No.") then begin
            TariffNumber := Item."Tariff No.";
            CountryOfOriginCode := Item."Country/Region of Origin Code";
        end;
    end;

    local procedure GetAmounts()
    var
        SalesShipmentHeader: Record "Sales Shipment Header";
        TempSalesInvoiceLine: Record "Sales Invoice Line" temporary;
        InvoicedAmount: Decimal;
        InvoicedQuantity: Decimal;
        CurrencyFactor: Decimal;
    begin
        Clear(CurrencyCode);
        Clear(InvoiceNumber);
        if SalesShipmentHeader.Get(Rec."Document No.") then begin
            CurrencyCode := SalesShipmentHeader."Currency Code";
            CurrencyFactor := SalesShipmentHeader."Currency Factor";
        end;

        // One invoice line can cover more than one shipment line. Use the
        // invoiced amount per unit and multiply by the shipped quantity.
        Rec.GetSalesInvLines(TempSalesInvoiceLine);
        if TempSalesInvoiceLine.FindSet() then begin
            InvoiceNumber := TempSalesInvoiceLine."Document No.";
            repeat
                InvoicedAmount += TempSalesInvoiceLine.Amount;
                InvoicedQuantity += TempSalesInvoiceLine.Quantity;
            until TempSalesInvoiceLine.Next() = 0;
        end;

        if InvoicedQuantity <> 0 then
            LineAmount := Round(InvoicedAmount / InvoicedQuantity * Rec.Quantity, 0.01)
        else
            // Not invoiced yet: use the price on the shipment line.
            LineAmount := Round(Rec.Quantity * Rec."Unit Price" * (1 - Rec."Line Discount %" / 100), 0.01);

        if CurrencyFactor <> 0 then
            LineAmountLCY := Round(LineAmount / CurrencyFactor, 0.01)
        else
            LineAmountLCY := LineAmount;
    end;

    var
        TariffNumber: Code[20];
        CountryOfOriginCode: Code[10];
        CurrencyCode: Code[10];
        InvoiceNumber: Code[20];
        LineAmount: Decimal;
        LineAmountLCY: Decimal;
}

// Read-only posted sales shipment header for the "told" app. The item lines
// are included with $expand=customsShipmentLines.
page 50228 "JKF Customs Shipments API"
{
    PageType = API;
    Caption = 'JKF Customs Shipments API';
    APIPublisher = 'jkf';
    APIGroup = 'customs';
    APIVersion = 'v1.0';
    EntityName = 'customsShipment';
    EntitySetName = 'customsShipments';
    SourceTable = "Sales Shipment Header";
    ODataKeyFields = SystemId;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Shipments)
            {
                field(id; Rec.SystemId)
                {
                    Caption = 'Id';
                    Editable = false;
                }
                field(shipmentNumber; Rec."No.")
                {
                    Caption = 'Shipment Number';
                    Editable = false;
                }
                field(orderNumber; Rec."Order No.")
                {
                    Caption = 'Order Number';
                    Editable = false;
                }
                field(customerName; Rec."Sell-to Customer Name")
                {
                    Caption = 'Customer Name';
                    Editable = false;
                }
                field(customerName2; Rec."Sell-to Customer Name 2")
                {
                    Caption = 'Customer Name 2';
                    Editable = false;
                }
                field(customerAddress; Rec."Sell-to Address")
                {
                    Caption = 'Customer Address';
                    Editable = false;
                }
                field(customerAddress2; Rec."Sell-to Address 2")
                {
                    Caption = 'Customer Address 2';
                    Editable = false;
                }
                field(customerPostCode; Rec."Sell-to Post Code")
                {
                    Caption = 'Customer Post Code';
                    Editable = false;
                }
                field(customerCity; Rec."Sell-to City")
                {
                    Caption = 'Customer City';
                    Editable = false;
                }
                field(customerCountryRegionCode; Rec."Sell-to Country/Region Code")
                {
                    Caption = 'Customer Country/Region Code';
                    Editable = false;
                }
                field(shipToName; Rec."Ship-to Name")
                {
                    Caption = 'Ship-to Name';
                    Editable = false;
                }
                field(shipToName2; Rec."Ship-to Name 2")
                {
                    Caption = 'Ship-to Name 2';
                    Editable = false;
                }
                field(shipToAddress; Rec."Ship-to Address")
                {
                    Caption = 'Ship-to Address';
                    Editable = false;
                }
                field(shipToAddress2; Rec."Ship-to Address 2")
                {
                    Caption = 'Ship-to Address 2';
                    Editable = false;
                }
                field(shipToPostCode; Rec."Ship-to Post Code")
                {
                    Caption = 'Ship-to Post Code';
                    Editable = false;
                }
                field(shipToCity; Rec."Ship-to City")
                {
                    Caption = 'Ship-to City';
                    Editable = false;
                }
                field(shipToCountryRegionCode; Rec."Ship-to Country/Region Code")
                {
                    Caption = 'Ship-to Country/Region Code';
                    Editable = false;
                }
                field(shipmentMethodCode; Rec."Shipment Method Code")
                {
                    Caption = 'Shipment Method Code';
                    Editable = false;
                }
                field(actualPackageCount; ActualPackageCount)
                {
                    Caption = 'Actual Package Count';
                    Editable = false;
                }
                field(actualWeight; ActualWeight)
                {
                    Caption = 'Actual Weight';
                    Editable = false;
                }
                part(customsShipmentLines; "JKF Customs Lines API")
                {
                    Caption = 'Lines';
                    EntityName = 'customsShipmentLine';
                    EntitySetName = 'customsShipmentLines';
                    SubPageLink = "Document No." = field("No.");
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.ReadIsolation := IsolationLevel::ReadCommitted;
    end;

    trigger OnAfterGetRecord()
    begin
        CalculateActualShipmentValues();
    end;

    // Same source as the CMR API: package count (field 60005) and weight
    // (field 60003) on the posted warehouse shipments of this sales shipment.
    local procedure CalculateActualShipmentValues()
    var
        PostedWhseShipmentLine: Record "Posted Whse. Shipment Line";
        PostedWhseShipmentHeader: Record "Posted Whse. Shipment Header";
        ProcessedShipmentNumbers: List of [Code[20]];
    begin
        Clear(ActualPackageCount);
        Clear(ActualWeight);

        PostedWhseShipmentLine.SetRange("Source Type", Database::"Sales Line");
        PostedWhseShipmentLine.SetRange("Posted Source No.", Rec."No.");
        if PostedWhseShipmentLine.FindSet() then
            repeat
                if not ProcessedShipmentNumbers.Contains(PostedWhseShipmentLine."No.") then begin
                    ProcessedShipmentNumbers.Add(PostedWhseShipmentLine."No.");
                    if PostedWhseShipmentHeader.Get(PostedWhseShipmentLine."No.") then begin
                        ActualPackageCount += GetDecimalFieldValue(PostedWhseShipmentHeader, 60005);
                        ActualWeight += GetDecimalFieldValue(PostedWhseShipmentHeader, 60003);
                    end;
                end;
            until PostedWhseShipmentLine.Next() = 0;
    end;

    local procedure GetDecimalFieldValue(RecordVariant: Variant; FieldNo: Integer): Decimal
    var
        RecordReference: RecordRef;
        FieldReference: FieldRef;
        DecimalValue: Decimal;
    begin
        RecordReference.GetTable(RecordVariant);
        if not RecordReference.FieldExist(FieldNo) then
            exit(0);
        FieldReference := RecordReference.Field(FieldNo);
        if Evaluate(DecimalValue, Format(FieldReference)) then
            exit(DecimalValue);
    end;

    var
        ActualPackageCount: Decimal;
        ActualWeight: Decimal;
}

permissionset 50227 "JKF Customs API"
{
    Assignable = true;
    Caption = 'JKF Customs API';

    Permissions =
        tabledata "Sales Shipment Header" = R,
        tabledata "Sales Shipment Line" = R,
        tabledata "Sales Invoice Line" = R,
        tabledata "Item Ledger Entry" = R,
        tabledata "Value Entry" = R,
        tabledata Item = R,
        tabledata "Posted Whse. Shipment Header" = R,
        tabledata "Posted Whse. Shipment Line" = R,
        // BC checks Execute on the table object separately from tabledata.
        table "Sales Shipment Header" = X,
        table "Sales Shipment Line" = X,
        table "Sales Invoice Line" = X,
        table "Item Ledger Entry" = X,
        table "Value Entry" = X,
        table Item = X,
        table "Posted Whse. Shipment Header" = X,
        table "Posted Whse. Shipment Line" = X,
        // Used by "Sales Shipment Line".GetSalesInvLines.
        query "Value Item Ledger Entries" = X,
        page "JKF Customs Lines API" = X,
        page "JKF Customs Shipments API" = X;
}
