codeunit 50276 "JKF Keep Due Date"
{
    // Keeps the Due Date of production orders and their lines unchanged while
    // ROB-EX reschedules operations through the API.
    //
    // Standard BC recalculates the Due Date from the new Ending Date whenever
    // a routing line is rescheduled (Calculate Prod. Order ->
    // CalculateProdOrderDates and Production Order -> AdjustStartEndingDate).
    // That would hide delays: the Due Date must stay the promised date, so an
    // Ending Date after the Due Date shows that the order is late.
    // It also lets reservations against sales orders follow the reschedule
    // instead of blocking it (see SkipProdOrderLineDateConflict).
    //
    // Manual binding: only active while an API call has bound an instance
    // (BindSubscription). Normal users in BC keep the standard behavior.
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Calculate Prod. Order", 'OnCalculateProdOrderDatesOnSetBeforeDueDate', '', false, false)]
    local procedure KeepProdOrderLineDueDate(var ProdOrderLine: Record "Prod. Order Line"; var IsHandled: Boolean)
    begin
        IsHandled := true;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Production Order", 'OnAdjustStartEndingDateOnBeforeSetDueDate', '', false, false)]
    local procedure KeepProductionOrderDueDate(var ProductionOrder: Record "Production Order"; var ProdOrderLine: Record "Prod. Order Line"; var IsHandled: Boolean)
    begin
        IsHandled := true;
    end;

    // When the production order line is reserved against a sales order line,
    // BC rejects the reschedule with "The change leads to a date conflict with
    // existing reservations" if the sales line ships before the line's Due Date.
    // ROB-EX's plan wins: skip the error, and BC then moves the reservation to
    // the production order line's date (Mfg. ReservCheckDateConfl ->
    // ProdOrderLineCheck -> UpdateDate) and re-runs order tracking.
    // The sales line's own Shipment Date is not changed.
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Mfg. ReservCheckDateConfl", 'OnBeforeCheckProdOrderLineDateConflict', '', false, false)]
    local procedure SkipProdOrderLineDateConflict(DueDate: Date; var ForceRequest: Boolean; var ReservationEntry: Record "Reservation Entry"; var IsHandled: Boolean)
    begin
        IsHandled := true;
    end;
}
