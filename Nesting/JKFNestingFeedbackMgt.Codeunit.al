/// <summary>
/// Indgang til behandling af nesting-tilbagemeldinger: fra API'ets handling "process" og fra
/// siden "Nesting-tilbagemeldinger" (Behandl igen). Fejler behandlingen, rulles kladdelinjerne
/// tilbage, og fejlteksten gemmes på tilbagemeldingen, så både pladenest og planlæggeren kan se den.
/// </summary>
codeunit 50363 "JKF Nesting Feedback Mgt."
{
    Permissions = tabledata "JKF Nesting Sheet Report" = rm;

    procedure Process(var SheetReport: Record "JKF Nesting Sheet Report")
    begin
        Commit();
        ClearLastError();
        if not Codeunit.Run(Codeunit::"JKF Nesting Feedback Post", SheetReport) then begin
            SheetReport.Get(SheetReport."Entry No.");
            SheetReport.Status := SheetReport.Status::Error;
            SheetReport."Result Text" := CopyStr(GetLastErrorText(), 1, MaxStrLen(SheetReport."Result Text"));
            SheetReport."Processed At" := CurrentDateTime();
            SheetReport.Modify();
        end;
        SheetReport.Get(SheetReport."Entry No.");
    end;
}
