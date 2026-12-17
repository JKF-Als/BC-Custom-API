/// <summary>
/// Emnelinjer til nesting-tilbagemeldinger. Bruges som del af nestingSheetReports (deep insert)
/// eller alene med reportEntryNumber. Linjer kan kun tilføjes, mens pladen har status Modtaget.
/// </summary>
page 50364 "JKF Nesting Sheet Rep Lines"
{
    PageType = API;
    APIPublisher = 'jkf';
    APIGroup = 'nesting';
    APIVersion = 'v1.0';
    EntityName = 'nestingSheetReportLine';
    EntitySetName = 'nestingSheetReportLines';
    EntityCaption = 'Nesting-tilbagemeldingslinje';
    EntitySetCaption = 'Nesting-tilbagemeldingslinjer';
    SourceTable = "JKF Nesting Sheet Report Line";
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
                field(reportEntryNumber; Rec."Report Entry No.") { }
                field(lineNumber; Rec."Line No.") { }
                field(prodOrderNo; Rec."Prod. Order No.") { }
                field(prodOrderLineNo; Rec."Prod. Order Line No.") { }
                field(itemNo; Rec."Item No.") { }
                field(partNo; Rec."Part No.") { }
                field(quantity; Rec.Quantity) { }
                field(partWeightKg; Rec."Part Weight (kg)") { }
                field(priority; Rec.Priority) { }
                field(status; Rec.Status) { Editable = false; }
                field(outputQuantity; Rec."Output Quantity") { Editable = false; }
                field(consumptionKg; Rec."Consumption (kg)") { Editable = false; }
                field(resultText; Rec."Result Text") { Editable = false; }
            }
        }
    }
}
