# Step 1 — Set up Fabric

**Goal:** a workspace with one Lakehouse (`lh_landing`) and one Warehouse (`wh_course`).
**Time:** 30–45 min. Replaces "Install Visual Studio and SSIS".

## 1.1 Capacity

1. Go to <https://app.fabric.microsoft.com> and sign in with your school account.
2. If you have no capacity: profile picture (top right) → **Free trial** → **Activate**. The trial lasts 60 days.
3. If the button is missing, your tenant blocks trials: ask the teacher (plan B is a shared workspace on the teacher's trial).

## 1.2 Workspace

1. Left menu → **Workspaces** → **+ New workspace**.
2. Name: `DWH-ETL-<your name>`.
3. **Advanced** → License mode: **Trial** (or **Fabric capacity**) → **Apply**.

## 1.3 Lakehouse

1. In the workspace: **+ New item** → **Lakehouse**.
2. Name: `lh_landing` (no spaces; the SQL scripts use this name).

The Lakehouse is the landing zone: the CSV files go into its **Files** area and become Delta **Tables**.

## 1.4 Warehouse

1. **+ New item** → **Warehouse**.
2. Name: `wh_course`.

The Warehouse holds the three layers as schemas: `bronze`, `silver`, `gold` (plus `audit`).

## Check

The workspace shows `lh_landing` (with its SQL analytics endpoint and semantic model) and `wh_course`.
