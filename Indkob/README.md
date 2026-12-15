# JKF Indkøb API (NEU-JKF Indkøb)

Læse-API'er til Django-appen **NEU-JKF Indkøb** (Lone og Lisa på Linux-serveren hos NWT).
Erstatter Chrome-kørslerne og de 21 Excel-udtræk af rapport 707.

**Kun læsning.** Ingen side kan oprette, rette eller slette. Skrivning (bekræftet dato,
kreditors ordrenr., købspris) sker fortsat kun via Vera-siderne (50236/50237) og kun efter
godkendelse på siden.

Base: `/api/jkf/indkob/v1.0/companies({companyId})/`

| Side | ID | Endpoint | Kilde | Bruges til |
|---|---|---|---|---|
| JKF Indkob Items API | 50284 | `items` | Vare (27) | Disponent, leveringstid, genbestillingspunkt, kreditor |
| JKF Indkob Vendors API | 50285 | `vendors` | Kreditor (23) | Mail, sprogkode, land (sprog på mails) |
| JKF Indkob Purch. Headers API | 50286 | `purchaseHeaders` | Købshoved (38), ordre + rammeordre | Rammeaftaler, OB-kontrol |
| JKF Indkob Purch. Lines API | 50287 | `purchaseLines` | Købslinje (39), ordre + rammeordre | Ryk KO, forsinkede købslinjer |
| JKF Indkob Purch. Inv. Lines | 50288 | `postedPurchaseInvoiceLines` | Bogf. købsfakturalinje (123) | Forbrug, prisudvikling |
| JKF Indkob Prod. Comp. API | 50289 | `prodOrderComponents` | Prod.ordrekomponent (5407), Fastlagt + Frigivet | Mails til planlægning |
| JKF Indkob Prod. Orders API | 50290 | `productionOrders` | Produktionsordre (5405), Fastlagt + Frigivet | Beskrivelse i mails til planlægning |
| JKF Indkob Sales Lines API | 50292 | `salesLines` | Salgslinje (37), ordrer | Mails til salg ("Oprettet af") |
| JKF Indkob Item Ledger API | 50293 | `itemLedgerEntries` | Varepost (32) | Forbrug og årskøb |
| JKF Indkob Value Entries API | 50294 | `valueEntries` | Værdipost (5802) | Forbrug og årskøb |
| JKF Indkob Availability API | 50295 | `availability` | Beregnet (rapport 707) | **Mankolisten** |

Øvrige objekter: tabel 50284 `JKF Indkob Avail. Buffer` (midlertidig), codeunit 50284
`JKF Indkob Availability Mgt.`, tilladelsessæt 50284 `JKF INDKOB API`.

## Mankoliste-API (`availability`)

Samme beregning som rapport 707 *Lager – Tilgængelighedsplan* (som er markeret forældet i BC 28):
8 perioder pr. vare. Periode 1 er alt før startdatoen, periode 2–7 er perioderne fra startdatoen,
periode 8 er alt derefter. For hver periode:

- `grossRequirementN` = bruttobehov (komponentlinjer, salgsordrer, planlagt afgang, overførsler, …)
- `scheduledReceiptN` = fastlagt tilgang (købsordrer, produktionsordrer, overførsler, …)
- `plannedReceiptN` = planlagt tilgang (planlægningskladder, planlagte prod.ordrer)
- `projectedBalanceN` = forventet disponibel saldo = forrige saldo − behov + tilgang (periode 1: lager − behov + tilgang)

Pr. vare desuden: lager, leveringstid, disponent, kreditor, genbestillingspunkt, sikkerhedslager og
**næste åbne købsordrelinje** (KO-nr., linje, bekræftet og forventet modtagelsesdato, restantal).

### Parametre (OData `$filter` med `eq`)

| Parameter | Krævet | Standard | Eksempel |
|---|---|---|---|
| `vendorFilter` | ja, eller `itemFilter` | | `'5083\|5201\|5322'` (kun numre adskilt af `\|`, højst 80) |
| `itemFilter` | | | `'63223007\|8021123'` (højst 200) |
| `startDate` | | dags dato | `2026-12-15` |
| `periodLength` | | `1W` | `1W`, `2W`, `1M`, `5D` |
| `locationFilter` | | alle | `'JKF'` |
| `onlyShortage` | | `true` | `false` = alle varer med bevægelser |

```
GET .../availability?$filter=vendorFilter eq '5083|5201' and startDate eq 2026-12-15
```

Med `onlyShortage = true` returneres kun varer, hvis forventede saldo går under 0 i en af
perioderne – præcis de varer, Lone sætter på mankolisten. Spærrede varer springes over.

Ét kald med 20–40 kreditorer svarer til én af Lones gamle Excel-kørsler, men uden
pausetilstand, filer og browser.

## Kreditor- og salgsfelter, der kommer fra andre apps

- `planner` (Disponent) er feltet `Planner_EVM` fra *EV Manovo – Features* på varekortet.
  **Tjek** i BC, at det er det felt, der vises som "Disponent" på varekortet (side 30).
- `createdByInitials` på salgslinjer er `ITI IIC Created By` (felt 20020770) på salgshovedet fra
  *Advanced Intercompany* – samme opslag som siden 50272.
- `confirmedShipmentDate` er `Promised Shipment Date_EVAS` fra *JKF Customizations*.

## Opsætning

1. Udgiv appen i **DK_Test / Robex_test** og afprøv (se `Indkob.http`).
2. Opret Entra-appen til NEU-JKF Indkøb under *Microsoft Entra-programmer* og tildel
   tilladelsessættet **JKF INDKOB API** (kun læs) – ikke SUPER.
3. Godkendelse fra Indkøb, derefter DK_Production.

## Ydelse

Alle sider har `DataAccessIntent = ReadOnly` (læser fra replika, når det er muligt).
Brug altid `$filter` (fx `postingDate gt 2025-12-01`) på poster og fakturalinjer, og `$select`
på de felter, der skal bruges. Mankoliste-API'en kræver kreditor- eller varefilter, så den aldrig
regner på alle 156.000 varer.
