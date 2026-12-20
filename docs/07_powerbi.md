# Step 7 — Semantic model and Power BI report

**Goal:** a Direct Lake semantic model on the star schema and a one-page report.
**Time:** 2 h.

## 7.1 Semantic model

1. Open `wh_course` → **Reporting** → **New semantic model** → name `sm_sales`.
2. Select only `gold.FactSales`, `gold.DimDate`, `gold.DimEmployee`, `gold.DimCustomer` (not Bronze, not Silver).
3. Open the model → **Manage relationships**:

| From (many) | To (one) | Active |
|---|---|---|
| FactSales[OrderDateKey] | DimDate[DateKey] | yes |
| FactSales[ShipDateKey] | DimDate[DateKey] | **no** (role-playing: activated with `USERELATIONSHIP`) |
| FactSales[EmployeeKey] | DimEmployee[EmployeeKey] | yes |
| FactSales[CustomerKey] | DimCustomer[CustomerKey] | yes |

4. Mark `DimDate` as a date table (column `Date`). Sort `MonthName` by `Month`.
5. Hide the keys in the report view.

## 7.2 Measures

```DAX
Sales = SUM ( FactSales[SubTotal] )
Cost = SUM ( FactSales[TotalCost] )
Margin = [Sales] - [Cost]
Margin % = DIVIDE ( [Margin], [Sales] )
Orders = COUNTROWS ( FactSales )
Avg Days To Ship = AVERAGE ( FactSales[DaysToShip] )
Sales by Ship Date = CALCULATE ( [Sales], USERELATIONSHIP ( FactSales[ShipDateKey], DimDate[DateKey] ) )
Sales Unknown Employee = CALCULATE ( [Sales], DimEmployee[EmployeeKey] = -1 )
```

## 7.3 Report

One page with:

- Cards: Sales, Margin %, Orders, Avg Days To Ship.
- Line chart: Sales by `DimDate[YearMonth]`.
- Bar chart: Sales by `DimEmployee[FullName]`. The bar "Unknown" = the sales of E-288.
- Map or bar chart: Sales by `DimCustomer[CountryName]`.
- Slicer: `DimDate[Year]`.

## Class discussion

- What does the "Unknown" employee mean for a sales manager, and who must fix it?
- Why is the ship-date relationship inactive?
