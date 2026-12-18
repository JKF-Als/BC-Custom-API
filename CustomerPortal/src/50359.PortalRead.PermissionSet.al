namespace JKF.CustomerPortal;

using Microsoft.Foundation.Reporting;
using Microsoft.Inventory.Ledger;
using Microsoft.Sales.Archive;
using Microsoft.Sales.Customer;
using Microsoft.Sales.Document;
using Microsoft.Sales.History;
using Microsoft.Warehouse.History;

// Permission set for the Entra app registration that the Online Configuration Tool uses.
// Read access only. Assign it only to that service user, not to normal BC users.
// Note: reports can read more tables than listed here (for example company information).
// If a PDF fails with a permission error, add the missing table with R.
permissionset 50359 "JKF PORTAL READ"
{
    Assignable = true;
    Caption = 'JKF customer portal read';
    Permissions =
        page "JKF Portal Sales Headers" = X,
        page "JKF Portal Sales Lines" = X,
        page "JKF Portal Archive Headers" = X,
        page "JKF Portal Archive Lines" = X,
        page "JKF Portal Shipment Headers" = X,
        page "JKF Portal Shipment Lines" = X,
        page "JKF Portal Invoice Headers" = X,
        page "JKF Portal Packing Notes" = X,
        page "JKF Portal Document Pdfs" = X,
        codeunit "JKF Portal Pdf Builder" = X,
        table "JKF Portal Pdf Request" = X,
        tabledata "JKF Portal Pdf Request" = RIMD,
        tabledata "Sales Header" = R,
        tabledata "Sales Line" = R,
        tabledata "Sales Header Archive" = R,
        tabledata "Sales Line Archive" = R,
        tabledata "Sales Shipment Header" = R,
        tabledata "Sales Shipment Line" = R,
        tabledata "Sales Invoice Header" = R,
        tabledata "Sales Invoice Line" = R,
        tabledata "Packing Note Header_EVAS" = R,
        // Read by report 60016 "Packing List_EVAS" and by page "JKF Portal Packing Notes".
        tabledata "Packing Note Line_EVAS" = R,
        // Read by page "JKF Portal Packing Notes" to find the delivery note of a packing note.
        tabledata "Posted Whse. Shipment Header" = R,
        tabledata "Posted Whse. Shipment Line" = R,
        // Read by page "JKF Portal Shipment Headers" (hasSparePartList) and report 60003 "Spare Part List_EVAS".
        tabledata "Item Ledger Entry" = R,
        tabledata "Customer" = R,
        tabledata "Report Selections" = R;
}
