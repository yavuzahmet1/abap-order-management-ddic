# SAP ABAP Customer & Order Management (DDIC & Open SQL)

A modular Customer and Order Management module built on **SAP NetWeaver AS ABAP 7.52 (NPL)**, demonstrating end-to-end **ABAP Data Dictionary (DDIC)** architecture, referential integrity via Foreign Keys, global reusable types, and modern **Open SQL** reporting.

## Business Scenario

This project implements a standalone customer and order tracking database enforcing four core business rules:

1. **Master Data Validation:** Each customer has a unique ID, name, city, and a restricted status (`A` = Active, `I` = Inactive).
2. **Transactional Integrity:** Each order tracks a unique ID, date, currency-linked amount, and restricted status (`N` = New, `P` = Processing, `C` = Completed).
3. **Referential Integrity:** Orders cannot be created for non-existent customers (enforced via DDIC Foreign Key relationship).
4. **Analytical Reporting:** Combined reporting for active order details (`INNER JOIN`) and all-customer spending summaries including zero-order customers (`LEFT OUTER JOIN` + `GROUP BY`).

## Architecture Overview

```mermaid
flowchart TD
    D1[Domain: ZDO_CUSTOMER_STATUS] --> DE1[Data Element: ZDE_CUSTOMER_STATUS]
    D2[Domain: ZDO_ORDER_STATUS] --> DE2[Data Element: ZDE_ORDER_STATUS]
    DE1 --> T1[Master Table: ZCUSTOMER_01]
    DE2 --> T2[Transactional Table: ZORDER_01]
    T2 -- "Foreign Key (CUSTOMER_ID)" --> T1
    DE1 --> ST[Structure: ZST_CUSTOMER_ORDER]
    DE2 --> ST
    ST --> TT[Table Type: ZTT_CUSTOMER_ORDER]
    T1 --> P1[Program: Z_POPULATE_CUSTOMERS]
    T1 --> P2[Program: Z_ORDER_REPORT]
    T2 --> P2
```

## SAP Package & Object Inventory (`$ZABAP_TRAINING`)

| Layer | Object Name | Type | Purpose |
| --- | --- | --- | --- |
| **Domains** | `ZDO_CUSTOMER_STATUS` | Domain | Fixed values (`A`, `I`) for customer status |
| **Domains** | `ZDO_ORDER_STATUS` | Domain | Fixed values (`N`, `P`, `C`) for order status |
| **Data Elements** | `ZDE_CUSTOMER_ID`, `ZDE_CUSTOMER_NAME`, `ZDE_CUSTOMER_STATUS` | Data Element | Semantic labels and types for customer fields |
| **Data Elements** | `ZDE_ORDER_ID`, `ZDE_ORDER_STATUS` | Data Element | Semantic labels and types for order fields |
| **Tables** | `ZCUSTOMER_01` | Transparent Table | Customer Master Data |
| **Tables** | `ZORDER_01` | Transparent Table | Order Transactional Data (FK → `ZCUSTOMER_01`, Currency Reference) |
| **Structures** | `ZST_CUSTOMER_ORDER` | DDIC Structure | Global line structure for joined customer & order details |
| **Table Types** | `ZTT_CUSTOMER_ORDER` | DDIC Table Type | Global internal table type based on `ZST_CUSTOMER_ORDER` for OOP method returns |
| **Programs** | `Z_POPULATE_CUSTOMERS` | ABAP Report | Inserts/updates sample customer master records (`MODIFY`) |
| **Programs** | `Z_ORDER_REPORT` | ABAP Report | Loads sample orders and runs `INNER JOIN` & `LEFT OUTER JOIN + GROUP BY` analytics |

## Documentation

- Architectural DDIC & Open SQL Guide (Turkish): [`docs/ddic-and-open-sql-guide.pdf`](docs/ddic-and-open-sql-guide.pdf)
- Zero-to-Advanced SAP ABAP Study Roadmap (Turkish): [`docs/abap-study-roadmap.pdf`](docs/abap-study-roadmap.pdf)

## Roadmap

- [x] DDIC Foundations: Package, Domains, Data Elements
- [x] Relational Tables with Foreign Key & Currency Semantics
- [x] Modern Open SQL Reporting (`INNER JOIN`, `LEFT OUTER JOIN`, `GROUP BY`, `COUNT( DISTINCT )`)
- [x] Reusable DDIC Structures (`ZST_CUSTOMER_ORDER`) & Table Types (`ZTT_CUSTOMER_ORDER`)
- [ ] Object-Oriented ABAP (`ZCL_ORDER_MANAGER` Global Class & Exception Handling)
- [ ] Selection Screen & ALV Grid Reporting (`CL_SALV_TABLE`)
- [ ] Live SAP-to-GitHub Synchronization via `abapGit` (`src/`)
