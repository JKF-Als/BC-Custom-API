// Tildeles Entra-appen for NEU-JKF Indkøb (Linux-serveren hos NWT). Kun læs.
// Ingen ret til at oprette, rette, frigive eller bogføre noget.
// Skrivning (bekræftet dato, kreditors ordrenr., købspris) er et senere trin og sker via "JKF VERA API".
permissionset 50284 "JKF INDKOB API"
{
    Assignable = true;
    Caption = 'JKF Indkøb API (kun læs)';

    Permissions =
        tabledata Item = R,
        tabledata Vendor = R,
        tabledata "Purchase Header" = R,
        tabledata "Purchase Line" = R,
        tabledata "Purch. Inv. Header" = R,
        tabledata "Purch. Inv. Line" = R,
        tabledata "Production Order" = R,
        tabledata "Prod. Order Line" = R,
        tabledata "Prod. Order Component" = R,
        tabledata "Sales Header" = R,
        tabledata "Sales Line" = R,
        tabledata "Item Ledger Entry" = R,
        tabledata "Value Entry" = R,
        // FlowFields og beregning i "Available to Promise"
        tabledata "Requisition Line" = R,
        tabledata "Transfer Line" = R,
        tabledata "Job Planning Line" = R,
        tabledata "Assembly Header" = R,
        tabledata "Assembly Line" = R,
        tabledata "Planning Component" = R,
        tabledata "Reservation Entry" = R,
        tabledata "Stockkeeping Unit" = R,
        tabledata "Item Unit of Measure" = R,
        tabledata Location = R,
        page "JKF Indkob Items API" = X,
        page "JKF Indkob Vendors API" = X,
        page "JKF Indkob Purch. Headers API" = X,
        page "JKF Indkob Purch. Lines API" = X,
        page "JKF Indkob Purch. Inv. Lines" = X,
        page "JKF Indkob Prod. Comp. API" = X,
        page "JKF Indkob Prod. Orders API" = X,
        page "JKF Indkob Sales Lines API" = X,
        page "JKF Indkob Item Ledger API" = X,
        page "JKF Indkob Value Entries API" = X,
        page "JKF Indkob Availability API" = X,
        codeunit "JKF Indkob Availability Mgt." = X;
}
