namespace JKF.CustomerPortal;

// Document types the portal can ask BC to render as PDF.
// Codeunit "JKF Portal Pdf Builder" maps each value to a report:
// - Quote, OrderConfirmation, Shipment, Invoice: the report in "Report Selections".
// - PackingList, SparePartList: fixed partner (EV) reports. They are not in Report Selections.
enum 50358 "JKF Portal Document Type"
{
    Extensible = false;

    value(0; Quote) { Caption = 'Quote'; }
    value(1; OrderConfirmation) { Caption = 'Order confirmation'; }
    value(2; Shipment) { Caption = 'Delivery note'; }
    value(3; Invoice) { Caption = 'Invoice'; }
    // One packing note (one colli/pallet). Document No. = Packing Note Header_EVAS."No.".
    value(4; PackingList) { Caption = 'Packing list'; }
    // Spare parts list (serial numbers) of one posted delivery note. Document No. = Sales Shipment Header."No.".
    value(5; SparePartList) { Caption = 'Spare parts list'; }
}
