// Midlertidig tabel til mankoliste-API'en (side 50295). Én række pr. vare og periode (1–8).
// Felterne 100–105 er parametre: de læses fra $filter og gentages på hver række.
table 50284 "JKF Indkob Avail. Buffer"
{
    Caption = 'JKF Indkob Availability Buffer';
    TableType = Temporary;
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Item No."; Code[20]) { Caption = 'Item No.'; }
        field(2; "Period No."; Integer) { Caption = 'Period No.'; }
        field(3; "Period Start"; Date) { Caption = 'Period Start'; }      // 0D for periode 1 (alt før startdatoen)
        field(4; "Period End"; Date) { Caption = 'Period End'; }          // 0D for periode 8 (alt efter)
        field(5; "Gross Requirement"; Decimal) { Caption = 'Gross Requirement'; DecimalPlaces = 0 : 5; }
        field(6; "Scheduled Receipt"; Decimal) { Caption = 'Scheduled Receipt'; DecimalPlaces = 0 : 5; }
        field(7; "Planned Receipt"; Decimal) { Caption = 'Planned Receipt'; DecimalPlaces = 0 : 5; }
        field(8; "Projected Balance"; Decimal) { Caption = 'Projected Available Balance'; DecimalPlaces = 0 : 5; }

        // Varen (samme på alle 8 rækker)
        field(20; Description; Text[100]) { Caption = 'Description'; }
        field(21; "Vendor No."; Code[20]) { Caption = 'Vendor No.'; }
        field(22; "Vendor Name"; Text[100]) { Caption = 'Vendor Name'; }
        field(23; "Lead Time Calculation"; Text[30]) { Caption = 'Lead Time Calculation'; }
        field(24; Planner; Code[50]) { Caption = 'Planner'; }
        field(25; "Item Category Code"; Code[20]) { Caption = 'Item Category Code'; }
        field(26; "Base Unit of Measure"; Code[10]) { Caption = 'Base Unit of Measure'; }
        field(27; Inventory; Decimal) { Caption = 'Inventory'; DecimalPlaces = 0 : 5; }
        field(28; "Reorder Point"; Decimal) { Caption = 'Reorder Point'; DecimalPlaces = 0 : 5; }
        field(29; "Safety Stock Quantity"; Decimal) { Caption = 'Safety Stock Quantity'; DecimalPlaces = 0 : 5; }
        field(30; "Lowest Balance"; Decimal) { Caption = 'Lowest Balance'; DecimalPlaces = 0 : 5; }
        field(31; "First Shortage Period"; Integer) { Caption = 'First Shortage Period'; }  // 0 = ingen manko

        // Næste åbne købsordrelinje (tidligste forventede modtagelse)
        field(40; "Next Purch. Order No."; Code[20]) { Caption = 'Next Purchase Order No.'; }
        field(41; "Next Purch. Line No."; Integer) { Caption = 'Next Purchase Line No.'; }
        field(42; "Next Purch. Expected Date"; Date) { Caption = 'Next Purchase Expected Receipt Date'; }
        field(43; "Next Purch. Confirmed Date"; Date) { Caption = 'Next Purchase Confirmed Receipt Date'; }
        field(44; "Next Purch. Outstanding Qty."; Decimal) { Caption = 'Next Purchase Outstanding Qty.'; DecimalPlaces = 0 : 5; }
        field(45; "Open Purch. Lines"; Integer) { Caption = 'Open Purchase Lines'; }

        // Parametre
        field(100; "Vendor Filter"; Text[2048]) { Caption = 'Vendor Filter'; }
        field(101; "Item Filter"; Text[2048]) { Caption = 'Item Filter'; }
        field(102; "Start Date"; Date) { Caption = 'Start Date'; }
        field(103; "Period Length"; Text[10]) { Caption = 'Period Length'; }
        field(104; "Location Filter"; Text[250]) { Caption = 'Location Filter'; }
        field(105; "Only Shortage"; Boolean) { Caption = 'Only Shortage'; }
    }

    keys
    {
        key(PK; "Item No.", "Period No.") { Clustered = true; }
    }
}
