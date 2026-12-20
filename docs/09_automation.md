# Step 9 — Automate end to end

**Goal:** no more manual clicks. A file dropped in a folder is loaded all the way to Power BI.
**Time:** 1 h 30.
**Files:** `notebooks/nb_ingest.py` (alternative to the Copy activities).

```
CSV dropped in a local folder ──(OneLake file explorer)──▶ lh_landing/Files/raw
        │  event "file created" (or daily schedule)
        ▼
pl_End_to_End
   ├─ Copy Employees ─┐
   ├─ Copy Geography ─┼──▶ Invoke pipeline pl_Load_All (bronze → silver → gold)
   └─ Copy Sales*    ─┘
        ▼
Semantic model (Direct Lake) → Power BI report, up to date
```

In Steps 2 and 8 the students did each step by hand (upload, Load to Tables, run the pipeline). This step automates the same chain, so they understand what each automated piece replaces.

## 9.1 Landing: OneLake file explorer

1. Install **OneLake file explorer** (Windows) from the Microsoft Store or the Microsoft download page, and sign in with the school account.
2. In Windows Explorer, a **OneLake** folder appears: `OneLake - <tenant>\DWH-ETL-<your name>\lh_landing.Lakehouse\Files\raw`.
3. Copy a file into this folder: it is uploaded to the lakehouse. No browser needed.

Alternatives when the files come from a system, not from a person: a **Copy** activity from SharePoint, Azure Blob Storage, S3, SFTP… into `Files/raw`, or a **OneLake shortcut** to the external storage (no copy at all).

## 9.2 Pipeline pl_End_to_End

Workspace → **+ New item** → **Data pipeline** → `pl_End_to_End`.

### Three Copy activities (replace "Load to Tables")

For each one: **Activities** → **Copy data**.

| Setting | Copy Employees | Copy Geography | Copy Sales |
|---|---|---|---|
| Source: connection | Lakehouse `lh_landing` | Lakehouse `lh_landing` | Lakehouse `lh_landing` |
| Source: root folder | Files | Files | Files |
| Source: file path type | File path | File path | **Wildcard file path** |
| Source: path | `raw` / `Employees.txt` | `raw` / `Geography.txt` | `raw` / `Sales*.csv` |
| File format | DelimitedText | DelimitedText | DelimitedText |
| Column delimiter | Semicolon `;` | Pipe `\|` | Semicolon `;` |
| First row as header | yes | yes | yes |
| Encoding | UTF-8 | UTF-8 | UTF-8 |
| Destination | Lakehouse `lh_landing`, Tables | same | same |
| Table name | `employees` | `geography` | `sales` |
| Table action | **Overwrite** | **Overwrite** | **Overwrite** |

The three activities have no arrows between them: they run in parallel.

**Why Overwrite with `Sales*.csv`, and not Append?**
Every run reloads all the Sales files (history + 2022 + 2023 + …). Running the pipeline twice gives the same result, and a new yearly file is picked up without changing anything.
With Append, every file would have to be loaded only once: you would need to move it to a `processed/` folder after the copy (Copy + Delete activities). That is the real-life pattern for big volumes; for this course, Overwrite is simpler and safe.

The Encoding setting also solves the problem of Step 2: with **ISO-8859-1** you can read the Latin-1 files of `data/original/` directly.

### Then the warehouse load

1. **Activities** → **Invoke pipeline** → pipeline `pl_Load_All`, **Wait on completion** = on.
2. Connect each Copy activity to it with the green **On success** arrow.

Alternative to the three Copy activities: one **Notebook** activity running `nb_ingest` (see `notebooks/nb_ingest.py`). Same result, in PySpark.

## 9.3 Trigger

**Option A — schedule:** **Schedule** → daily at 06:00. Simple and reliable.

**Option B — when a file arrives:**

1. In `pl_End_to_End`: **Trigger** (ribbon) or **Add rule**.
2. Source: **OneLake events** → workspace `DWH-ETL-<your name>` → `lh_landing`.
3. Event type: **Microsoft.Fabric.OneLake.FileCreated**.
4. Filter: subject contains `/Files/raw/`.
5. Action: run `pl_End_to_End`. Save the rule (it is stored as an Activator item).

OneLake emits the event; nothing polls the folder. The pipeline does not need the name of the file that triggered it, because it reloads all the files: this avoids the known difficulty of passing the file name from the event to the pipeline.

Note: dropping three files fires three runs. With Overwrite, the last run gives the right result anyway. If your workspace offers a concurrency setting on the pipeline, set it to 1.

## 9.4 Test it (demo for the class)

1. Remove `Sales_2022.csv`, `Sales_2023.csv`, `Sales_2024.csv` from `Files/raw` if they are there, and run `pl_End_to_End` once: 3756 rows in `gold.FactSales`.
2. Drop `data/incremental/Sales_2022.csv` in the OneLake folder on your PC.
3. Watch the **Monitor** hub: `pl_End_to_End` starts by itself, then `pl_Load_All`.
4. Refresh the Power BI report: 2022 appears.
5. Drop 2023 and 2024, then run `sql/05_tests/01_validation.sql`: the "AfterIncremental" column.

## Class discussion

- What did each manual step of the course become?
- Overwrite vs Append: when does a full reload stop being acceptable?
- What happens if someone drops a file with the wrong delimiter? Where do we see it?
