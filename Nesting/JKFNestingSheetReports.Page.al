/// <summary>
/// Planlæggerens oversigt over tilbagemeldinger fra pladenest. Viser, hvad der er lagt i kladden
/// PLADENEST, og hvad der fejlede (fx fastlagte ordrer, der skal frigives først).
/// </summary>
page 50365 "JKF Nesting Sheet Reports"
{
    PageType = List;
    Caption = 'Nesting-tilbagemeldinger';
    SourceTable = "JKF Nesting Sheet Report";
    SourceTableView = sorting("Entry No.") order(descending);
    UsageCategory = Lists;
    ApplicationArea = All;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Reports)
            {
                field("Entry No."; Rec."Entry No.") { }
                field("Reported At"; Rec."Reported At") { }
                field(Status; Rec.Status)
                {
                    StyleExpr = StatusStyle;
                }
                field("Sheet Id"; Rec."Sheet Id") { }
                field("Work Center No."; Rec."Work Center No.") { }
                field("Plate Item No."; Rec."Plate Item No.") { }
                field("Consumed Weight (kg)"; Rec."Consumed Weight (kg)") { }
                field("No. of Lines"; Rec."No. of Lines") { }
                field("Document No."; Rec."Document No.") { }
                field("Reported By"; Rec."Reported By") { }
                field("Result Text"; Rec."Result Text") { }
            }
            part(Lines; "JKF Nesting Sheet Rep. Subform")
            {
                Caption = 'Emner';
                SubPageLink = "Report Entry No." = field("Entry No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ProcessAgain)
            {
                Caption = 'Behandl igen';
                ToolTip = 'Behandl de linjer, der ikke er lagt i kladden endnu, fx når en fastlagt ordre er frigivet.';
                Image = Refresh;

                trigger OnAction()
                var
                    FeedbackMgt: Codeunit "JKF Nesting Feedback Mgt.";
                begin
                    FeedbackMgt.Process(Rec);
                    CurrPage.Update(false);
                end;
            }
        }
        area(Promoted)
        {
            actionref(ProcessAgain_Promoted; ProcessAgain) { }
        }
    }

    var
        StatusStyle: Text;

    trigger OnAfterGetRecord()
    begin
        case Rec.Status of
            Rec.Status::Processed:
                StatusStyle := 'Favorable';
            Rec.Status::Partly:
                StatusStyle := 'Ambiguous';
            Rec.Status::Error:
                StatusStyle := 'Unfavorable';
            else
                StatusStyle := 'Standard';
        end;
    end;
}

page 50366 "JKF Nesting Sheet Rep. Subform"
{
    PageType = ListPart;
    Caption = 'Emner';
    SourceTable = "JKF Nesting Sheet Report Line";
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Prod. Order No."; Rec."Prod. Order No.") { ApplicationArea = All; }
                field("Prod. Order Line No."; Rec."Prod. Order Line No.") { ApplicationArea = All; }
                field("Item No."; Rec."Item No.") { ApplicationArea = All; }
                field("Part No."; Rec."Part No.") { ApplicationArea = All; }
                field(Quantity; Rec.Quantity) { ApplicationArea = All; }
                field(Priority; Rec.Priority) { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field("Output Quantity"; Rec."Output Quantity") { ApplicationArea = All; }
                field("Consumption (kg)"; Rec."Consumption (kg)") { ApplicationArea = All; }
                field("Result Text"; Rec."Result Text") { ApplicationArea = All; }
            }
        }
    }
}
