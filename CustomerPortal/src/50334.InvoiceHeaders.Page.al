namespace JKF.CustomerPortal;

using Microsoft.Sales.History;

// Customer portal (myJKF): posted sales invoices.
// Read-only. The OCT filters on orderNumber or customerNumber.
// remainingAmount can change after posting (payments), so the OCT may refresh it.
page 50334 "JKF Portal Invoice Headers"
{
    PageType = API;
    APIPublisher = 'jkf';
    APIGroup = 'portal';
    APIVersion = 'v1.0';
    EntityName = 'portalInvoiceHeader';
    EntitySetName = 'portalInvoiceHeaders';
    SourceTable = "Sales Invoice Header";
    ODataKeyFields = SystemId;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Editable = false;
    Extensible = false;
    DataAccessIntent = ReadOnly;

    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field(id; Rec.SystemId) { }
                field(lastModifiedAt; Rec.SystemModifiedAt) { }
                field(number; Rec."No.") { }
                field(orderNumber; Rec."Order No.") { }
                field(customerNumber; Rec."Sell-to Customer No.") { }
                field(yourReference; Rec."Your Reference") { }
                field(externalDocumentNumber; Rec."External Document No.") { }
                field(postingDate; Rec."Posting Date") { }
                field(dueDate; Rec."Due Date") { }
                field(currencyCode; Rec."Currency Code") { }
                field(amount; Rec.Amount) { }
                field(amountIncludingVat; Rec."Amount Including VAT") { }
                field(remainingAmount; Rec."Remaining Amount") { }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        // Amounts are FlowFields. Calculate them so the API returns real values.
        Rec.CalcFields(Amount, "Amount Including VAT", "Remaining Amount");
    end;
}
