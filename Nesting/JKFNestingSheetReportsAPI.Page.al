/// <summary>
/// Skrive-API til tilbagemelding fra pladenest. Én post pr. skåret plade, med emnelinjer.
///
/// 1. POST .../api/jkf/nesting/v1.0/companies({id})/nestingSheetReports
///    { "sheetId": "plan_261217_207_DOMEX240_2-3", "workCenterNo": "207", "plateItemNo": "8035203",
///      "consumedWeightKg": 70.65, "reportedBy": "operatør",
///      "nestingSheetReportLines": [ { "prodOrderNo": "9347788", "itemNo": "1039-096134",
///          "partNo": "1039-096134", "quantity": 1, "partWeightKg": 22.49, "priority": 1 } ] }
///    (linjerne kan også POST'es bagefter til nestingSheetReportLines med reportEntryNumber)
/// 2. POST .../nestingSheetReports({id})/Microsoft.NAV.process
///    -> status, resultText og linjernes status. Afgang og forbrug ligger i kladden PLADENEST.
/// Samme sheetId kan kun oprettes én gang.
/// </summary>
page 50363 "JKF Nesting Sheet Reports API"
{
    PageType = API;
    APIPublisher = 'jkf';
    APIGroup = 'nesting';
    APIVersion = 'v1.0';
    EntityName = 'nestingSheetReport';
    EntitySetName = 'nestingSheetReports';
    EntityCaption = 'Nesting-tilbagemelding';
    EntitySetCaption = 'Nesting-tilbagemeldinger';
    SourceTable = "JKF Nesting Sheet Report";
    ODataKeyFields = SystemId;
    DelayedInsert = true;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Records)
            {
                field(id; Rec.SystemId) { Editable = false; }
                field(entryNumber; Rec."Entry No.") { Editable = false; }
                field(sheetId; Rec."Sheet Id") { }
                field(status; Rec.Status) { Editable = false; }
                field(runName; Rec."Run Name") { }
                field(sheetIndex; Rec."Sheet Index") { }
                field(workCenterNo; Rec."Work Center No.") { }
                field(machine; Rec.Machine) { }
                field(ncFile; Rec."NC File") { }
                field(plateItemNo; Rec."Plate Item No.") { }
                field(plateLengthMm; Rec."Plate Length (mm)") { }
                field(plateWidthMm; Rec."Plate Width (mm)") { }
                field(usedLengthMm; Rec."Used Length (mm)") { }
                field(consumedWeightKg; Rec."Consumed Weight (kg)") { }
                field(cuttingTimeMin; Rec."Cutting Time (min)") { }
                field(postingDate; Rec."Posting Date") { }
                field(reportedBy; Rec."Reported By") { }
                field(reportedAt; Rec."Reported At") { }
                field(documentNo; Rec."Document No.") { Editable = false; }
                field(processedAt; Rec."Processed At") { Editable = false; }
                field(resultText; Rec."Result Text") { Editable = false; }
                part(nestingSheetReportLines; "JKF Nesting Sheet Rep Lines")
                {
                    Caption = 'Linjer';
                    EntityName = 'nestingSheetReportLine';
                    EntitySetName = 'nestingSheetReportLines';
                    SubPageLink = "Report Entry No." = field("Entry No.");
                }
            }
        }
    }

    [ServiceEnabled]
    procedure process(var ActionContext: WebServiceActionContext)
    var
        FeedbackMgt: Codeunit "JKF Nesting Feedback Mgt.";
    begin
        FeedbackMgt.Process(Rec);
        ActionContext.SetObjectType(ObjectType::Page);
        ActionContext.SetObjectId(Page::"JKF Nesting Sheet Reports API");
        ActionContext.AddEntityKey(Rec.FieldNo(SystemId), Rec.SystemId);
        ActionContext.SetResultCode(WebServiceActionResultCode::Updated);
    end;
}
