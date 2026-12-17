/// <summary>
/// Til pladenests integrationsbruger: oprette tilbagemeldinger og starte behandlingen.
/// Behandlingen opretter kun kladdelinjer i kladden PLADENEST. Den bogfører ikke.
/// Tildeles sammen med "JKF NESTING API" (læsning).
/// </summary>
permissionset 50363 "JKF NESTING FEEDBACK"
{
    Assignable = true;
    Caption = 'JKF Nesting tilbagemelding (kladde)';
    IncludedPermissionSets = "JKF NESTING API";
    Permissions =
        tabledata "JKF Nesting Sheet Report" = RIM,
        tabledata "JKF Nesting Sheet Report Line" = RIM,
        tabledata "Item Journal Template" = R,
        tabledata "Item Journal Batch" = RI,
        tabledata "Item Journal Line" = RIM,
        tabledata "Production Order" = R,
        tabledata "Prod. Order Line" = R,
        tabledata "Prod. Order Component" = R,
        tabledata "Prod. Order Routing Line" = R,
        tabledata "Item Unit of Measure" = R,
        tabledata "Unit of Measure" = R,
        tabledata Location = R,
        tabledata Bin = R,
        tabledata "Work Center" = R,
        tabledata "Machine Center" = R,
        tabledata "Manufacturing Setup" = R,
        tabledata "Inventory Setup" = R,
        tabledata "Source Code Setup" = R,
        table "Item Journal Template" = X,
        table "Item Journal Batch" = X,
        table "Item Journal Line" = X,
        table "Production Order" = X,
        table "Prod. Order Line" = X,
        table "Prod. Order Component" = X,
        table "Prod. Order Routing Line" = X,
        table "Item Unit of Measure" = X,
        table "Unit of Measure" = X,
        table Location = X,
        table Bin = X,
        table "Work Center" = X,
        table "Machine Center" = X,
        table "Manufacturing Setup" = X,
        table "Inventory Setup" = X,
        table "Source Code Setup" = X,
        table "JKF Nesting Sheet Report" = X,
        table "JKF Nesting Sheet Report Line" = X,
        page "JKF Nesting Sheet Reports API" = X,
        page "JKF Nesting Sheet Rep Lines" = X,
        page "JKF Nesting Sheet Reports" = X,
        page "JKF Nesting Sheet Rep. Subform" = X,
        codeunit "JKF Nesting Feedback Mgt." = X,
        codeunit "JKF Nesting Feedback Post" = X;
}
