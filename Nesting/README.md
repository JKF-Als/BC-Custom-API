# Nesting API (pladenest)

API'er, som pladenest (C:\Udvikling\pladenest) bruger til at erstatte nesting i Libellula. Næsten alt er
skrivebeskyttet. Undtagelsen er tilbagemeldingen fra skæremaskinen (se nederst), som kun laver kladdelinjer.

Base-URL: `.../api/jkf/nesting/v1.0/companies({id})/`
Permission set: **JKF NESTING API** (50358), som tildeles integrationsbrugeren.

| Endpoint | Kilde | Bruges til |
|---|---|---|
| `nestingProdOrderLines` | Prod. Order Line (Planned, Firm Planned, Released) | Hvad der skal skæres: frigivne ordrer skal med, planlagte og fastlagte kigger frem i tid |
| `nestingProdOrderComponents` | Prod. Order Component | Hvilken råplade (80*) ordren forbruger, og dermed materiale og tykkelse |
| `nestingItems` | Item | Sikkerhedslager, beholdning og behov (fyldemner) samt stamdata for råplader |
| `nestingPartMaterials` | Item → Production BOM Line → Item | Kobling fra emne til råplade for varer uden åben ordre |
| `nestingCuttingMachineParts` | Item Cutting Machine Part_EVAS | Skæremaskinedele pr. vare (DXF-navn, antal, materialetype, tykkelse) |
| `nestingCMMaterialTypes` | CM Material Type_EVAS | Materialetyper til skæremaskinen |
| `nestingCMThicknesses` | CM Material Thickness_EVAS | Tykkelser til skæremaskinen |
| `nestingProdOrderRoutingLines` | Prod. Order Routing Line | Laseremner kendes på arbejdscenter 207, 307 og 410 |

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
## Tilbagemelding fra skæremaskinen (første version, ikke afprøvet i BC)

Operatøren melder en plade skåret i pladenest. pladenest sender pladen og dens emner, og BC laver afgang og
pladeforbrug i kladden **PLADENEST** (afgangskladde og forbrugskladde). Planlæggeren ser kladden igennem og
bogfører. Der bogføres ikke fra API'et.

| Objekt | Id | Indhold |
|---|---|---|
| Tabel `JKF Nesting Sheet Report` | 50363 | Én post pr. skåret plade. `Sheet Id` er entydig, så en plade kun kan meldes én gang |
| Tabel `JKF Nesting Sheet Report Line` | 50364 | Emnelinjer: ordre, vare, del (DXF), antal, emnevægt, prioritet |
| Enum `JKF Nesting Report Status` / `Rep. Line Status` | 50363 / 50364 | Modtaget, Behandlet, Delvist, Fejl / Afventer, I kladde, Ordren er fastlagt, Fejl |
| API `nestingSheetReports` (+ `nestingSheetReportLines`) | 50363 / 50364 | POST pladen med linjer, derefter handlingen `process` |
| Side `Nesting-tilbagemeldinger` | 50365 / 50366 | Planlæggerens oversigt med status pr. linje og **Behandl igen** |
| Codeunit `JKF Nesting Feedback Mgt.` / `Post` | 50363 / 50364 | Behandling. Fejler den, rulles alt tilbage, og fejlen gemmes på pladen |
| Permission set **JKF NESTING FEEDBACK** | 50363 | Til pladenests integrationsbruger (inkluderer JKF NESTING API) |

```
POST nestingSheetReports
{ "sheetId": "plan_261217_207_DOMEX240_2-3", "workCenterNo": "207", "plateItemNo": "8035203",
  "consumedWeightKg": 70.65, "reportedBy": "operatør",
  "nestingSheetReportLines": [
    { "prodOrderNo": "9347788", "itemNo": "1039-096134", "partNo": "1039-096134",
      "quantity": 1, "partWeightKg": 22.49, "priority": 1 } ] }

POST nestingSheetReports({id})/Microsoft.NAV.process
```

Behandling pr. linje:
1. Finder den **frigivne** ordrelinje (ud fra ordrelinjenr., ellers varenr.) og dens skæreoperation
   (arbejdscenteret fra pladen, ellers 207/307/410). En **fastlagt** ordre giver status "Ordren er fastlagt":
   frigiv ordren, og tryk Behandl igen.
2. **Afgang** på skæreoperationen = hele stk af varen, som alle de meldte dele rækker til. En vare kan bestå af
   flere skæremaskinedele (`Item Cutting Machine Part_EVAS`), måske skåret på forskellige plader. Derfor regnes
   der på alt, der er meldt til ordrelinjen indtil nu, minus det, der allerede er lagt i kladden.
3. **Forbrug:** pladens forbrugte vægt fordeles på linjerne efter emnevægt og lægges på ordrens
   pladekomponent. Afløftes komponenten automatisk, lægges der ikke forbrug herfra.

Åbne punkter, før det tages i brug:
- Afprøv i en sandkasse: deep insert af linjer, rettighederne og valideringen af kladdelinjerne.
- Bruger produktionen afløsning (flushing) på pladekomponenterne? Så skal forbruget håndteres anderledes.
- Er pladerne lot-sporede? Så skal forbruget have lot-numre.
- Kørselstid sendes (`cuttingTimeMin`), men bogføres ikke endnu.
- Restplader og automatisk frigivelse af fastlagte ordrer kommer i en senere version.
- Slettes en linje i kladden PLADENEST, ved tilbagemeldingen det ikke. Afgangen regnes ud fra tilbagemeldingerne.
