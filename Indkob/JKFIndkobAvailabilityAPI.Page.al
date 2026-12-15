// NEU-JKF Indkøb: mankoliste-API – rapport 707 "Lager – Tilgængelighedsplan" som API (kun læs).
// Én række pr. vare og periode (1–8). Parametre gives som $filter med eq, fx
//   GET .../availability?$filter=vendorFilter eq '5083|5201' and startDate eq 2026-12-15
// Se Indkob/README.md for alle parametre.
page 50295 "JKF Indkob Availability API"
{
    PageType = API;
    Caption = 'JKF Indkob Availability API';
    APIPublisher = 'jkf';
    APIGroup = 'indkob';
    APIVersion = 'v1.0';
    EntityName = 'availability';
    EntitySetName = 'availability';
    SourceTable = "JKF Indkob Avail. Buffer";
    SourceTableTemporary = true;
    ODataKeyFields = "Item No.", "Period No.";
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
            repeater(Periods)
            {
                field(itemNo; Rec."Item No.") { }
                field(periodNo; Rec."Period No.") { }
                field(periodStart; Rec."Period Start") { }
                field(periodEnd; Rec."Period End") { }
                field(grossRequirement; Rec."Gross Requirement") { }
                field(scheduledReceipt; Rec."Scheduled Receipt") { }
                field(plannedReceipt; Rec."Planned Receipt") { }
                field(projectedBalance; Rec."Projected Balance") { }
                field(description; Rec.Description) { }
                field(vendorNo; Rec."Vendor No.") { }
                field(vendorName; Rec."Vendor Name") { }
                field(leadTimeCalculation; Rec."Lead Time Calculation") { }
                field(planner; Rec.Planner) { }
                field(itemCategoryCode; Rec."Item Category Code") { }
                field(baseUnitOfMeasure; Rec."Base Unit of Measure") { }
                field(inventory; Rec.Inventory) { }
                field(reorderPoint; Rec."Reorder Point") { }
                field(safetyStockQuantity; Rec."Safety Stock Quantity") { }
                field(lowestBalance; Rec."Lowest Balance") { }
                field(firstShortagePeriod; Rec."First Shortage Period") { }
                field(nextPurchOrderNo; Rec."Next Purch. Order No.") { }
                field(nextPurchLineNo; Rec."Next Purch. Line No.") { }
                field(nextPurchExpectedDate; Rec."Next Purch. Expected Date") { }
                field(nextPurchConfirmedDate; Rec."Next Purch. Confirmed Date") { }
                field(nextPurchOutstandingQty; Rec."Next Purch. Outstanding Qty.") { }
                field(openPurchLines; Rec."Open Purch. Lines") { }
                // Parametre
                field(vendorFilter; Rec."Vendor Filter") { }
                field(itemFilter; Rec."Item Filter") { }
                field(startDate; Rec."Start Date") { }
                field(periodLength; Rec."Period Length") { }
                field(locationFilter; Rec."Location Filter") { }
                field(onlyShortage; Rec."Only Shortage") { }
            }
        }
    }

    var
        Loaded: Boolean;

    trigger OnFindRecord(Which: Text): Boolean
    var
        AvailabilityMgt: Codeunit "JKF Indkob Availability Mgt.";
    begin
        if not Loaded then begin
            Loaded := true;
            AvailabilityMgt.Fill(Rec);
        end;
        exit(Rec.Find(Which));
    end;
}
