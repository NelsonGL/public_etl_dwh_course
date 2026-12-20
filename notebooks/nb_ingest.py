# Fabric notebook: nb_ingest
# Step 9 (alternative to the Copy activities of pl_End_to_End).
# Reads the landing files in lh_landing/Files/raw and (re)writes the three
# lakehouse tables read by the Bronze procedures.
#
# How to use it:
#   1. Workspace -> + New item -> Notebook -> name: nb_ingest
#   2. Left panel -> Lakehouses -> Add -> lh_landing (it becomes the default lakehouse)
#   3. Paste this file in one cell and run it, or call it from pl_End_to_End
#      with a "Notebook" activity.
#
# Design choice: every run OVERWRITES the tables from ALL the files in raw/.
# Running it twice gives the same result (idempotent), and a new file
# (Sales_2025.csv...) is picked up automatically by the Sales*.csv pattern.

ENCODING = "UTF-8"   # use "ISO-8859-1" to read the files in data/original (Latin-1)

SOURCES = [
    {"table": "employees", "path": "Files/raw/Employees.txt", "sep": ";"},
    {"table": "geography", "path": "Files/raw/Geography.txt", "sep": "|"},
    {"table": "sales",     "path": "Files/raw/Sales*.csv",    "sep": ";"},
]

for src in SOURCES:
    df = (
        spark.read
        .option("header", True)
        .option("sep", src["sep"])
        .option("encoding", ENCODING)
        .option("inferSchema", False)     # everything as string: typing happens in Silver
        .csv(src["path"])
    )
    (
        df.write
        .mode("overwrite")
        .option("overwriteSchema", "true")
        .format("delta")
        .saveAsTable(src["table"])
    )
    print(f"{src['table']}: {df.count()} rows")

# Expected: employees 17, geography 6, sales 3759
# (sales 5109 once Sales_2022/2023/2024.csv are in Files/raw)
