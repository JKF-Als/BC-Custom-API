/// <summary>Status på en tilbagemelding fra pladenest (én skåret plade).</summary>
enum 50363 "JKF Nesting Report Status"
{
    Extensible = false;
    Caption = 'Status på nesting-tilbagemelding';

    value(0; Received) { Caption = 'Modtaget'; }
    value(1; Processed) { Caption = 'Behandlet'; }
    value(2; Partly) { Caption = 'Delvist behandlet'; }
    value(3; Error) { Caption = 'Fejl'; }
}

/// <summary>Status på en emnelinje i en tilbagemelding.</summary>
enum 50364 "JKF Nesting Rep. Line Status"
{
    Extensible = false;
    Caption = 'Status på tilbagemeldingslinje';

    value(0; Pending) { Caption = 'Afventer'; }
    value(1; InJournal) { Caption = 'I kladde'; }
    value(2; NeedsRelease) { Caption = 'Ordren er fastlagt'; }
    value(3; Error) { Caption = 'Fejl'; }
}
