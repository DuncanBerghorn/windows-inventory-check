# Windows inventory reconciliation in PowerShell

During my IT internship I compared Active Directory computer records with a workstation inventory. I recreated the comparison with fictional exports so I could show a problem a simple lookup misses.

**LAB-04 appears on both lists.** There are two directory rows and one inventory row. Calling that a match would hide a record that needs review.

[Try the comparison in your browser](https://duncan.coastalritechhelp.com/#inventory) · [PowerShell script](Compare-Inventory.ps1) · [Tests](Test-Inventory.ps1)

## What I’d check next

| Name | Directory | Inventory | Result | Follow-up |
| --- | ---: | ---: | --- | --- |
| LAB-01 | 1 | 1 | Both lists | Spacing and case differ. Confirm the device identifier if identity matters. |
| LAB-02 | 1 | 0 | Directory only | Check the inventory export date against recent changes. |
| LAB-03 | 0 | 1 | Inventory only | Check for a rename or retirement. |
| LAB-04 | 2 | 1 | Duplicate | Compare both directory records with a stable device ID and the inventory owner’s records. |

## Run locally

Use PowerShell 7 from the repository root. The default inputs are [directory.csv](directory.csv) and [inventory.csv](inventory.csv). The comparison reads CSV files and returns objects without contacting Active Directory or changing devices.

```powershell
./Compare-Inventory.ps1
./Test-Inventory.ps1
```

The script trims spaces, normalizes case and counts each name on each side. A duplicate takes precedence over every other result. The tests reverse the inputs to catch mislabeled columns and reject empty exports, missing headers and blank names. They also check that three variants of one name count as three records.

A name match alone cannot verify ownership or patch status. Keep real exports outside this public repository.
