/// <summary>
/// Tilbagemelding fra pladenest: én post pr. skåret plade. Operatøren melder pladen skåret i pladenest,
/// og pladenest POST'er pladen med emnelinjer. "JKF Nesting Feedback Mgt." laver afgangs- og
/// forbrugslinjer i kladden PLADENEST, som planlæggeren ser igennem og bogfører.
/// "Sheet Id" er entydig, så den samme plade ikke kan meldes to gange.
/// </summary>
table 50363 "JKF Nesting Sheet Report"
{
    Caption = 'Nesting-tilbagemelding';
    DataClassification = CustomerContent;
    LookupPageId = "JKF Nesting Sheet Reports";
    DrillDownPageId = "JKF Nesting Sheet Reports";

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Løbenr.';
            AutoIncrement = true;
        }
        field(2; "Sheet Id"; Text[100])
        {
            Caption = 'Plade-id';
            ToolTip = 'Entydigt id fra pladenest, fx kørsel + pladenummer. Samme plade kan kun meldes én gang.';
            NotBlank = true;
        }
        field(3; Status; Enum "JKF Nesting Report Status")
        {
            Caption = 'Status';
            Editable = false;
        }
        field(4; "Run Name"; Text[100])
        {
            Caption = 'Kørsel';
        }
        field(5; "Sheet Index"; Integer)
        {
            Caption = 'Pladenr. i kørslen';
        }
        field(10; "Work Center No."; Code[20])
        {
            Caption = 'Arbejdscenter';
            ToolTip = 'Skæreoperationens arbejdscenter (207 laser, 307 plasma, 410). Tom = det første af dem på ordren.';
            TableRelation = "Work Center";
        }
        field(11; Machine; Text[50])
        {
            Caption = 'Maskine';
        }
        field(12; "NC File"; Text[100])
        {
            Caption = 'NC-fil';
        }
        field(20; "Plate Item No."; Code[20])
        {
            Caption = 'Pladevare';
            TableRelation = Item;
        }
        field(21; "Plate Length (mm)"; Decimal)
        {
            Caption = 'Pladelængde (mm)';
            DecimalPlaces = 0 : 1;
        }
        field(22; "Plate Width (mm)"; Decimal)
        {
            Caption = 'Pladebredde (mm)';
            DecimalPlaces = 0 : 1;
        }
        field(23; "Used Length (mm)"; Decimal)
        {
            Caption = 'Brugt længde (mm)';
            DecimalPlaces = 0 : 1;
        }
        field(24; "Consumed Weight (kg)"; Decimal)
        {
            Caption = 'Forbrugt pladevægt (kg)';
            ToolTip = 'Det, pladen har brugt. Fordeles på ordrerne efter emnernes vægt.';
            DecimalPlaces = 0 : 3;
        }
        field(25; "Cutting Time (min)"; Decimal)
        {
            Caption = 'Skæretid (min)';
            DecimalPlaces = 0 : 2;
        }
        field(30; "Posting Date"; Date)
        {
            Caption = 'Bogføringsdato';
        }
        field(31; "Reported By"; Text[50])
        {
            Caption = 'Meldt af';
        }
        field(32; "Reported At"; DateTime)
        {
            Caption = 'Meldt';
        }
        field(40; "Document No."; Code[20])
        {
            Caption = 'Bilagsnr.';
            Editable = false;
        }
        field(41; "Processed At"; DateTime)
        {
            Caption = 'Behandlet';
            Editable = false;
        }
        field(42; "Result Text"; Text[2048])
        {
            Caption = 'Resultat';
            Editable = false;
        }
        field(50; "No. of Lines"; Integer)
        {
            Caption = 'Antal linjer';
            FieldClass = FlowField;
            CalcFormula = count("JKF Nesting Sheet Report Line" where("Report Entry No." = field("Entry No.")));
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
        key(Sheet; "Sheet Id") { Unique = true; }
    }

    trigger OnInsert()
    begin
        if "Reported At" = 0DT then
            "Reported At" := CurrentDateTime();
        if "Posting Date" = 0D then
            "Posting Date" := Today();
    end;

    trigger OnDelete()
    var
        ReportLine: Record "JKF Nesting Sheet Report Line";
    begin
        ReportLine.SetRange("Report Entry No.", "Entry No.");
        ReportLine.DeleteAll();
    end;
}
