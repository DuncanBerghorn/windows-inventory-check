# Windows inventory reconciliation

[Portfolio](https://duncan.coastalritechhelp.com/) · [Duncan Berghorn](https://www.linkedin.com/in/duncanberghorn/)

During my IT internship, I compared Active Directory computer records with a Windows inventory spreadsheet. One question behind that work was simple. If a workstation appears on only one list, which record should someone check?

This is a new, AI-assisted PowerShell demonstration of that comparison. All data is fictional. It runs offline and makes no changes to Active Directory, files or devices.

**[Run the fictional comparison in your browser](https://duncan.coastalritechhelp.com/#inventory)** or use the script below. Both examples use the same seven rows.

## Try it in PowerShell

From this directory, run the following commands.

```powershell
./Compare-Inventory.ps1
./Test-Inventory.ps1
```

The first command reads two CSV exports and prints the differences. The second checks the results against the sample data. PowerShell 7 is recommended.

| Computer | Result | What I would check |
| --- | --- | --- |
| LAB-01 | Both lists | Spacing and capitalization differ, but the names match. |
| LAB-02 | Directory only | Was the inventory updated after a recent change? |
| LAB-03 | Inventory only | Was the computer renamed or retired? |
| LAB-04 | Duplicate | Review both rows before trusting the match. |

## How it works

The script trims whitespace, normalizes case and counts occurrences on each side. Duplicate names take priority over a match. Blank computer names stop the comparison so incomplete data can be corrected.

A matching name alone cannot establish device identity or prove a computer has been patched. For a real review, I’d check a stable device identifier, the export dates and the owner’s records before suggesting a change. Keep real exports outside this public project.
