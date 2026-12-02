// Emne -> råplade fra stamdata: varens produktionsstykliste (uden version)
// joinet med komponentvaren. Giver materiale og tykkelse for varer UDEN åben
// produktionsordre (fx emner der kun laves til sikkerhedslager).
//
// GET .../api/jkf/nesting/v1.0/companies({id})/nestingPartMaterials?$filter=startswith(componentNo,'80')
// GET .../nestingPartMaterials?$filter=itemNo eq '0739-239681-001'
//
// Bemærk: aktive stykliste-versioner (Version Code <> '') er ikke med.
query 50357 "JKF Nesting Part Materials"
{
    QueryType = API;
    APIPublisher = 'jkf';
    APIGroup = 'nesting';
    APIVersion = 'v1.0';
    EntityName = 'nestingPartMaterial';
    EntitySetName = 'nestingPartMaterials';
    Caption = 'Nesting - emne til råplade';
    DataAccessIntent = ReadOnly;

    elements
    {
        dataitem(Part; Item)
        {
            DataItemTableFilter = "Production BOM No." = filter(<> '');
            column(itemNo; "No.") { }
            column(itemDescription; Description) { }
            column(itemBlocked; Blocked) { }
            column(productionBOMNo; "Production BOM No.") { }
            column(routingNo; "Routing No.") { }
            column(safetyStockQuantity; "Safety Stock Quantity") { }
            dataitem(BOMLine; "Production BOM Line")
            {
                DataItemLink = "Production BOM No." = Part."Production BOM No.";
                DataItemTableFilter = Type = const(Item), "Version Code" = const('');
                SqlJoinType = InnerJoin;
                column(bomLineNo; "Line No.") { }
                column(quantityPer; "Quantity per") { }
                column(bomUnitOfMeasureCode; "Unit of Measure Code") { }
                column(routingLinkCode; "Routing Link Code") { }
                dataitem(Component; Item)
                {
                    DataItemLink = "No." = BOMLine."No.";
                    SqlJoinType = InnerJoin;
                    column(componentNo; "No.") { }
                    column(componentDescription; Description) { }
                    column(componentDescription2; "Description 2") { }
                    column(componentBaseUnitOfMeasure; "Base Unit of Measure") { }
                    column(componentItemCategoryCode; "Item Category Code") { }
                    column(componentUnitCost; "Unit Cost") { }
                }
            }
        }
    }
}
