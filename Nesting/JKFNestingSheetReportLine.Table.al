/// <summary>
/// Emnelinje i en nesting-tilbagemelding: så mange stk af en skæremaskinedel (eller vare) er skåret
/// til en produktionsordre på pladen. Afgangen på ordren beregnes af BC ud fra alle de dele,
/// varen består af (se "JKF Nesting Feedback Post").
/// </summary>
table 50364 "JKF Nesting Sheet Report Line"
{
    Caption = 'Nesting-tilbagemeldingslinje';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Report Entry No."; Integer)
        {
            Caption = 'Tilbagemelding';
            TableRelation = "JKF Nesting Sheet Report";
        }
        field(2; "Line No."; Integer)
        {
            Caption = 'Linjenr.';
        }
        field(10; "Prod. Order No."; Code[20])
        {
            Caption = 'Produktionsordre';
        }
        field(11; "Prod. Order Line No."; Integer)
        {
            Caption = 'Ordrelinje';
            ToolTip = 'Kan være 0. Så findes ordrelinjen ud fra varenummeret.';
        }
        field(12; "Item No."; Code[20])
        {
            Caption = 'Varenr.';
            ToolTip = 'Varen på ordrelinjen (forælder til skæremaskinedelen).';
            TableRelation = Item;
        }
        field(13; "Part No."; Code[50])
        {
            Caption = 'Del (DXF)';
            ToolTip = 'Skæremaskinedelens nr. (= DXF-navn). For varer uden dele er det varenummeret.';
        }
        field(14; Quantity; Decimal)
        {
            Caption = 'Antal skåret';
            DecimalPlaces = 0 : 5;
        }
        field(15; "Part Weight (kg)"; Decimal)
        {
            Caption = 'Emnevægt i alt (kg)';
            DecimalPlaces = 0 : 3;
        }
        field(16; Priority; Integer)
        {
            Caption = 'Prioritet';
            ToolTip = '1 = frigivet, 2 = fastlagt inden for horisonten, 3 = fastlagt senere (rykket frem).';
        }
        field(20; Status; Enum "JKF Nesting Rep. Line Status")
        {
            Caption = 'Status';
            Editable = false;
        }
        field(21; "Output Quantity"; Decimal)
        {
            Caption = 'Afgang (vare)';
            ToolTip = 'Afgang af varen på skæreoperationen, som denne tilbagemelding har lagt i kladden.';
            DecimalPlaces = 0 : 5;
            Editable = false;
        }
        field(22; "Consumption (kg)"; Decimal)
        {
            Caption = 'Forbrug (kg)';
            DecimalPlaces = 0 : 3;
            Editable = false;
        }
        field(23; "Result Text"; Text[250])
        {
            Caption = 'Resultat';
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Report Entry No.", "Line No.") { Clustered = true; }
        key(OrderPart; "Prod. Order No.", "Prod. Order Line No.", "Part No.", Status)
        {
            SumIndexFields = Quantity, "Output Quantity";
        }
    }

    trigger OnInsert()
    var
        SheetReport: Record "JKF Nesting Sheet Report";
        LastLine: Record "JKF Nesting Sheet Report Line";
    begin
        SheetReport.Get("Report Entry No.");
        if SheetReport.Status <> SheetReport.Status::Received then
            Error(AlreadyProcessedErr, SheetReport."Sheet Id");
        if "Line No." = 0 then begin
            LastLine.SetRange("Report Entry No.", "Report Entry No.");
            if LastLine.FindLast() then
                "Line No." := LastLine."Line No." + 10000
            else
                "Line No." := 10000;
        end;
    end;

    var
        AlreadyProcessedErr: Label 'Pladen %1 er allerede behandlet. Der kan ikke tilføjes flere linjer.', Comment = '%1 = Plade-id';
}
