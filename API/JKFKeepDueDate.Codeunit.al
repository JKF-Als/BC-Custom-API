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
}
