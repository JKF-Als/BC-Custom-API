permissionset 50358 "JKF NESTING API"
{
    Assignable = true;
    Caption = 'JKF Nesting API (read)';
    Permissions =
        tabledata Item = R,
        tabledata "Prod. Order Line" = R,
        tabledata "Prod. Order Component" = R,
        tabledata "Production BOM Header" = R,
        tabledata "Production BOM Line" = R,
        tabledata "Item Ledger Entry" = R,
        tabledata "Value Entry" = R,
        tabledata "Sales Line" = R,
        tabledata "Purchase Line" = R,
        tabledata "Prod. Order Routing Line" = R,
        tabledata "Item Cutting Machine Part_EVAS" = R,
        tabledata "CM Material Type_EVAS" = R,
        tabledata "CM Material Thickness_EVAS" = R,
        page "JKF Nesting Items API" = X,
        page "JKF Nesting Prod Order Lines" = X,
        page "JKF Nesting Prod Order Comps" = X,
        query "JKF Nesting Part Materials" = X,
        page "JKF Nesting CM Parts" = X,
        page "JKF Nesting CM Material Types" = X,
        page "JKF Nesting CM Thicknesses" = X,
        page "JKF Nesting Prod Order Routing" = X;
}
