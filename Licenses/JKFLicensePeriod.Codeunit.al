codeunit 50350 "JKF License Period"
{
    Access = Internal;

    /// Reads the posted deferral schedule for a posted purchase invoice line.
    /// Start = deferral start date, End = last day of the final deferral period.
    procedure GetLinePeriod(PurchInvLine: Record "Purch. Inv. Line"; var StartDate: Date; var EndDate: Date): Boolean
    var
        PostedDeferralHeader: Record "Posted Deferral Header";
        PostedDeferralLine: Record "Posted Deferral Line";
    begin
        StartDate := 0D;
        EndDate := 0D;
        if not FindDeferralHeader(PurchInvLine, PostedDeferralHeader) then
            exit(false);

        StartDate := PostedDeferralHeader."Start Date";
        if PostedDeferralHeader."No. of Periods" > 0 then
            EndDate := CalcDate(StrSubstNo('<+%1M-1D>', PostedDeferralHeader."No. of Periods"), StartDate);

        // Prefer the actual schedule when available: end of the month of the last posted deferral line.
        PostedDeferralLine.SetRange("Deferral Doc. Type", PostedDeferralHeader."Deferral Doc. Type");
        PostedDeferralLine.SetRange("Gen. Jnl. Document No.", PostedDeferralHeader."Gen. Jnl. Document No.");
        PostedDeferralLine.SetRange("Account No.", PostedDeferralHeader."Account No.");
        PostedDeferralLine.SetRange("Document Type", PostedDeferralHeader."Document Type");
        PostedDeferralLine.SetRange("Document No.", PostedDeferralHeader."Document No.");
        PostedDeferralLine.SetRange("Line No.", PostedDeferralHeader."Line No.");
        PostedDeferralLine.SetCurrentKey("Deferral Doc. Type", "Gen. Jnl. Document No.", "Account No.", "Document Type", "Document No.", "Line No.", "Posting Date");
        if PostedDeferralLine.FindLast() then
            if CalcDate('<CM>', PostedDeferralLine."Posting Date") > EndDate then
                EndDate := CalcDate('<CM>', PostedDeferralLine."Posting Date");

        exit(StartDate <> 0D);
    end;

    procedure GetNoOfPeriods(PurchInvLine: Record "Purch. Inv. Line"): Integer
    var
        PostedDeferralHeader: Record "Posted Deferral Header";
    begin
        if FindDeferralHeader(PurchInvLine, PostedDeferralHeader) then
            exit(PostedDeferralHeader."No. of Periods");
    end;

    procedure DaysRemaining(EndDate: Date): Integer
    begin
        if (EndDate = 0D) or (EndDate < Today()) then
            exit(0);
        exit(EndDate - Today());
    end;

    local procedure FindDeferralHeader(PurchInvLine: Record "Purch. Inv. Line"; var PostedDeferralHeader: Record "Posted Deferral Header"): Boolean
    begin
        if PurchInvLine."Deferral Code" = '' then
            exit(false);
        PostedDeferralHeader.SetRange("Deferral Doc. Type", PostedDeferralHeader."Deferral Doc. Type"::Purchase);
        PostedDeferralHeader.SetRange("Gen. Jnl. Document No.", '');
        PostedDeferralHeader.SetRange("Account No.", '');
        PostedDeferralHeader.SetRange("Document No.", PurchInvLine."Document No.");
        PostedDeferralHeader.SetRange("Line No.", PurchInvLine."Line No.");
        exit(PostedDeferralHeader.FindFirst());
    end;
}
