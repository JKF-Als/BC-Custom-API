// Rettigheder til Vera (OB-kontrol). Tildeles Veras bruger sammen med standardrettigheder til indkøb
// (fx D365 PURCH DOC, EDIT), så valideringen af købsordrer kan køre.
permissionset 50237 "JKF VERA API"
{
    Assignable = true;
    Caption = 'JKF Vera API (OB-kontrol)';

    Permissions =
        tabledata "Purchase Header" = RM,
        tabledata "Purchase Line" = RM,
        page "Vera Purchase Headers API" = X,
        page "Vera Purchase Lines API" = X;
}
