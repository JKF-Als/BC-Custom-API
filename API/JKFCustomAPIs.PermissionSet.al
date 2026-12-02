permissionset 50399 "JKF CUSTOM APIS"
{
    Assignable = true;
    Caption = 'JKF Custom APIs';

    Permissions =
        tabledata Item = R,
        tabledata "Item Variant" = R,
        page "Custom Item API" = X,
        page "JKF Item Variant API" = X,
        tabledata "Buhler Source Document Buffer" = RIMD,
        tabledata "Buhler Create Pick Buffer" = RIMD,
        tabledata "Buhler Register Pick Buffer" = RIMD,
        tabledata "JKF Requisition Line Count" = RIMD,

        tabledata "Buhler Create Packing Note Buf" = RIMD,
        tabledata "Buhler Verify Packing Note Buf" = RIMD,
        tabledata "Buhler Update Whse Shpt Buf" = RIMD,
        tabledata "JKF Customer Contact Buffer" = RIMD,

        tabledata "Purch. Inv. Header" = R,
        tabledata "Purch. Inv. Line" = R,
        tabledata "Posted Deferral Header" = R,
        tabledata "Posted Deferral Line" = R,
        tabledata "Incoming Document" = R,
        tabledata "Incoming Document Attachment" = R,
        tabledata "Document Attachment" = R,
        page "JKF License Invoices API" = X,
        page "JKF License Invoice Lines API" = X,
        page "JKF License Inc Doc Files API" = X,
        page "JKF License Attachments API" = X,
        codeunit "JKF License Period" = X;
}
