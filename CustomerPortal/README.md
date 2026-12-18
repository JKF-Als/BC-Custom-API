# Customer portal APIs (myJKF)

Read-only APIs for the customer document portal in the Online Configuration Tool (OCT).
Customers see their own quotes, orders and documents in myJKF.

- APIGroup: `portal`
- Permission set: `JKF PORTAL READ` (assign only to the OCT's Entra service user)
- Base URL: `https://api.businesscentral.dynamics.com/v2.0/{tenant}/{environment}/api/jkf/portal/v1.0/companies({companyId})/`

## Rules

- BC is the only source. The portal does not use the quote tool (PQT).
- The OCT asks BC **once per document** and caches the result. Posted shipments and invoices never change.
- Open quotes and orders are refreshed by a nightly job in the OCT. It uses `$filter=lastModifiedAt gt <last run>`, so BC returns only what changed.
- Every list call must filter on the customer number. The OCT checks that the logged-in user's company owns the document.

## Endpoints

| Entity set | Object | Source table | Used for |
|---|---|---|---|
| `portalSalesHeaders` | page 50358 | Sales Header (Quote, Order) | Order list, status, dates |
| `portalSalesLines` | page 50359 | Sales Line | Order lines, quantity shipped and invoiced (progress bar) |
| `portalArchiveHeaders` | page 50360 | Sales Header Archive | Delivered orders (BC deletes fully invoiced orders) |
| `portalArchiveLines` | page 50366 | Sales Line Archive | Lines of delivered orders |
| `portalShipmentHeaders` | page 50361 | Sales Shipment Header | Delivery notes, "Shipped" step. `hasSparePartList` = the shipment has serial numbers |
| `portalShipmentLines` | page 50362 | Sales Shipment Line | Lines per delivery note |
| `portalInvoiceHeaders` | page 50363 | Sales Invoice Header | Invoices, "Invoiced" step |
| `portalPackingNotes` | page 50364 | Packing Note Header_EVAS | Packing lists: one per colli (pallet). Linked to the order, the warehouse shipment (7320) and the posted delivery note |
| `portalDocumentPdfs` | page 50365 + codeunit 50358 | temporary table 50358 | POST returns one document as base64 PDF |

CMR documents use the existing `cmr/cmrShipments` API (`CMR/JKF_CMR_API.al`).

## PDF rendering

`portalDocumentPdfs` uses the report set up in **Report Selections** for the usage:

| documentType | Report Selection Usage |
|---|---|
| `Quote` | S.Quote |
| `OrderConfirmation` | S.Order |
| `Shipment` | S.Shipment |
| `Invoice` | S.Invoice |

Two partner (Elbek & Vejrup) reports are not in Report Selections. Their IDs are fixed in codeunit 50358:

| documentType | Report | documentNumber |
|---|---|---|
| `PackingList` | 60016 Packing List_EVAS | Packing Note Header_EVAS `No.` (one colli) |
| `SparePartList` | 60003 Spare Part List_EVAS | Sales Shipment Header `No.` (serial numbers shipped) |

BC checks that `customerNumber` owns the document before it renders it.
A `Quote` or `OrderConfirmation` must also have status Released. The OCT shows only released quotes and orders.

## Open points

- **Partner reports in an API call:** 60016 and 60003 are not tested inside an API call yet. Test both in `DK_Test` (see below).
- **Packing note → delivery note:** the partner app leaves `Sales Shipment No.` empty (0 of 242 packing notes in DK_Test,
  2026-12-15). Page 50364 finds the delivery note itself: `Source No.` (warehouse shipment, or posted warehouse shipment)
  → Posted Whse. Shipment Header (7322) → its lines (7323) for the sales order → `Posted Source No.`.
  If the warehouse shipment was posted in parts, only the delivery notes with the packing note's sales lines
  (`Packing Note Line_EVAS."Source Line No."`) are kept. If more than one is left, `salesShipmentNumber` is empty
  and `isShipped` is true. Check the result in `DK_Test` for an order that was shipped in parts.
- **Report subscribers:** partner apps can show a dialog during report rendering. That fails inside an API call. Test every document type in `DK_Test`.
- **Report permissions:** reports may read more tables than the permission set lists. Add them if a PDF fails.

## Test

Install in `DK_Test` first. Use `CustomerPortal.http` with a real token (never commit a token).
