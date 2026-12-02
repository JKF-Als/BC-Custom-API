# Nesting API (pladenest)

Skrivebeskyttede API'er, som pladenest (C:\Udvikling\pladenest) bruger til at erstatte nesting i Libellula.

Base-URL: `.../api/jkf/nesting/v1.0/companies({id})/`
Permission set: **JKF NESTING API** (50358), som tildeles integrationsbrugeren.

| Endpoint | Kilde | Bruges til |
|---|---|---|
| `nestingProdOrderLines` | Prod. Order Line (Planned, Firm Planned, Released) | Hvad der skal skæres: frigivne ordrer skal med, planlagte og fastlagte kigger frem i tid |
| `nestingProdOrderComponents` | Prod. Order Component | Hvilken råplade (80*) ordren forbruger, og dermed materiale og tykkelse |
| `nestingItems` | Item | Sikkerhedslager, beholdning og behov (fyldemner) samt stamdata for råplader |
| `nestingPartMaterials` | Item → Production BOM Line → Item | Kobling fra emne til råplade for varer uden åben ordre |

Eksempler:

```
GET nestingProdOrderLines?$filter=remainingQuantity gt 0&$expand=nestingProdOrderComponents
GET nestingProdOrderComponents?$filter=startswith(itemNo,'80') and remainingQuantity gt 0
GET nestingItems?$filter=safetyStockQuantity gt 0
GET nestingItems?$filter=startswith(number,'80')
GET nestingPartMaterials?$filter=startswith(componentNo,'80')
```

Eksisterende API'er, som også bruges:
- `manufacturing/v1.0/routings` og `routingLines`: hvilke emner der har en laseroperation.
- `JKF Planning Lines API` (50213): planlægningsforslag længere frem i tid.

Bemærk:
- `inventory` og `qtyOn*` på `nestingItems` er FlowFields. Filtrér altid kaldet, ellers bliver det langsomt.
- `nestingPartMaterials` tager kun stykliste-linjer uden version (Version Code = '').
- Intet skrives tilbage til BC endnu. Oprettelse af produktionsordrer til fyldemner kommer i en senere version.
