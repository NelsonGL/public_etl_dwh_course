# Data dictionary

The files in this folder are the course sources, converted to **UTF-8**.
The untouched originals are in `original/` (see "Encoding" below).

| File | Rows | Delimiter | Content |
|---|---|---|---|
| `Employees.txt` | 17 | `;` | Sales employees |
| `Geography.txt` | 6 | `\|` | Country code → country name and continent |
| `Sales.csv` | 3 759 | `;` | Orders May 2018 – May 2021 (initial load) |
| `incremental/Sales_2022.csv` | 400 | `;` | Orders 2022 (Step 8) |
| `incremental/Sales_2023.csv` | 500 | `;` | Orders 2023 (Step 8) |
| `incremental/Sales_2024.csv` | 450 | `;` | Orders 2024 (Step 8) |

Three files, three different delimiters: that is on purpose.

## Employees.txt

| Column | Example | Format / rule | Silver type |
|---|---|---|---|
| EmployeeID | E-274 | business key | VARCHAR(10) |
| FirstName | Stephen | | VARCHAR(50) |
| LastName | Jiang | | VARCHAR(50) |
| AddressLine | 2427 Notre Dame Ave. | | VARCHAR(100) |
| City | Redmond | | VARCHAR(50) |
| CountryCode | US | joins Geography.CountryCode | VARCHAR(2) |
| BirthDate | 15/01/1980 | dd/mm/yyyy | DATE |
| Salary | $92.000 | "$" + "." as thousands separator | DECIMAL(18,2) |

New attribute in Silver: `EmailAddress` = firstname.lastname@adventure-works.com (lower case, no accents).

## Geography.txt

| Column | Example | Silver use |
|---|---|---|
| CountryCode | FR | lookup key |
| CountryName | France | enriches employees and customers |
| Continent | Europe | enriches employees and customers |

Only 6 countries: AU, CA, DE, FR, GB, US.

## Sales*.csv

One row per order. Employee and customer attributes are repeated on every order (the file is denormalised): customers are built from this file.

| Column | Example | Format / rule | Silver type |
|---|---|---|---|
| OrderNumber | O-1001 | business key, unique across all files | VARCHAR(10) |
| OrderDate | 01/05/2018 | dd/mm/yyyy | DATE |
| ShipDate | 03/05/2018 | dd/mm/yyyy | DATE |
| EmployeeIdentifier | E-282 | = Employees.EmployeeID | VARCHAR(10) |
| EmployeeFirstName, EmployeeLastName | José, Saraiva | redundant, not used | — |
| CustomerAccountNumber | C-29614 | customer business key | VARCHAR(10) |
| CustomerFirstName, CustomerLastName | Ryan, Calafato | | VARCHAR(50) |
| CustomerAddr | 254480 River Rd | | VARCHAR(100) |
| CustomerCity | Richmond | | VARCHAR(50) |
| CustomerCountry | CA | joins Geography.CountryCode | VARCHAR(2) |
| SubTotal | 35944,1562 | decimal comma, 4 decimals | DECIMAL(18,4) |
| TotalCost | 29794,11 | decimal comma | DECIMAL(18,4) |
| TaxAmount | 3461,7654 | decimal comma | DECIMAL(18,4) |
| FreightAmount | 1081,8017 | decimal comma | DECIMAL(18,4) |

New attribute in Silver: `DaysToShip` = days between OrderDate and ShipDate.

## Dirty data (planted on purpose)

| File | Key | Column | Value | What happens |
|---|---|---|---|---|
| Employees.txt | E-288 (Rachel Valdez) | BirthDate | 36/03/1978 | technical reject in Silver → not in DimEmployee → her 130 sales (216 after Step 8) get EmployeeKey -1 and a functional reject |
| Sales.csv | O-1283 | OrderDate | 36/10/2018 | technical reject |
| Sales.csv | O-3009 | SubTotal | x4805,5328 | technical reject |
| Sales.csv | O-4739 | SubTotal | 3539,874e | technical reject |
| Sales_2022/23/24 | 7 customers | CustomerCountry | IE, ES, IT | not in Geography → CountryName 'Unknown' |

## Encoding

`original/Sales*.csv` are in **Latin-1 (ISO-8859-1)** and `original/Employees.txt` is UTF-8 with a BOM.
Fabric expects UTF-8: with the originals, "José" and "Hélène" come out as `Jos�` and `H�l�ne`, and the BOM can rename the first column to `\ufeffEmployeeID`.
Use the converted files for the course. The originals are kept to show the problem in class (optional demo).
