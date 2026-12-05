# Windows Security Log Investigation

A small, hands-on investigation of the **Windows Security event log** on a personal Windows 11 workstation (`RANJINI`). The project uses both the **Event Viewer GUI** and **PowerShell** (`Get-WinEvent`) to collect, filter, export, and interpret key authentication and process-creation events.

> **Goal:** Learn how to read Windows authentication telemetry, tell normal system noise apart from suspicious activity, and automate evidence collection with PowerShell.

---

## Table of Contents

- [Event IDs Covered](#event-ids-covered)
- [Repository Structure](#repository-structure)
- [Tools & Environment](#tools--environment)
- [How to Reproduce](#how-to-reproduce)
- [Script Overview](#script-overview)
- [Key Results](#key-results)
- [Limitations](#limitations)
- [Privacy Note](#privacy-note)
- [Documents](#documents)

---

## Event IDs Covered

| Event ID | Description | Collected via |
|---------:|-------------|---------------|
| **4624** | An account was successfully logged on | Script + Event Viewer |
| **4625** | An account failed to log on | Script + Event Viewer |
| **4634** | An account was logged off | Event Viewer |
| **4672** | Special privileges assigned to new logon | Script + Event Viewer |
| **4688** | A new process was created | Event Viewer |
| **4798** | A user's local group membership was enumerated | Event Viewer (observed) |

---

## Repository Structure

```
Windows-Security-Log-Investigation/
├── README.md                 # Project overview (this file)
├── Investigation_Report.md   # Detailed findings and analysis
├── Findings_Summary.md       # Short summary of collected events
├── Script  
│   ├── analyze_logs.ps1       # PowerShell collection script
├── Logs/
│   ├── successful_logins.csv # Event ID 4624 (latest 100)
│   ├── failed_logins.csv     # Event ID 4625 (all that matched)
│   └── privileged_logins.csv # Event ID 4672 (latest 100)
└── screenshots/
    ├── 01_security_event_viewer.png
    ├── 02_successful_login_4624.png
    ├── 03_failed_login_4625.png
    ├── 04_account_logged_off_4634.png
    ├── 05_Event_ID_4672_Special_Privileges_Assigned.png
    ├── 06_Event_ID_4688_New_Process_Created.png
    └── 07_powershell_log_analysis.png
```

---

## Tools & Environment

- Windows 11 (standalone workstation, `WORKGROUP`)
- Windows PowerShell 5.1 (run as **Administrator**)
- Windows Event Viewer (`eventvwr.msc`)

> Reading the Security log requires an elevated (Administrator) session.

---

## How to Reproduce

1. Open **PowerShell as Administrator**.
2. Clone the repository and move into it:
   ```powershell
   git clone https://github.com/<your-username>/Windows-Security-Log-Investigation.git
   cd Windows-Security-Log-Investigation
   ```
3. Allow the script to run for this session only:
   ```powershell
   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
   ```
4. Run the script:
   ```powershell
   .\analyze_logs.ps1
   ```
5. The CSV files are written to a `Logs` folder next to the script.

To view the events in the GUI, open **Event Viewer → Windows Logs → Security**, then use **Filter Current Log…** and enter an Event ID.

---

## Script Overview

`analyze_logs.ps1` creates a `Logs` output folder (if missing) and exports three event types to CSV, using `Get-WinEvent -FilterHashtable` for efficient filtering:

| Output file | Event ID | Max events |
|-------------|---------:|-----------:|
| `successful_logins.csv` | 4624 | 100 |
| `failed_logins.csv` | 4625 | 100 |
| `privileged_logins.csv` | 4672 | 100 |

Each row contains `TimeCreated`, `Id`, and the full `Message` text.

Quick ad-hoc counts used during the investigation:

```powershell
# Latest 20 successful logons
Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4624} -MaxEvents 20 |
    Format-Table TimeCreated, Id, ProviderName

# Total number of failed logons
(Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4625} -ErrorAction SilentlyContinue).Count
```

![PowerShell log analysis](screenshots/07_powershell_log_analysis.png)

---

## Key Results

- **No clear evidence of brute-force or malicious activity** was identified in the examined event samples.
- Only **2 failed logons** (4625) in total, both local interactive attempts seconds before a successful sign-in.
- The vast majority of successful logons (**92 of 100**) are **Type 5 service logons** by `SYSTEM`, which is normal Windows behaviour.
- All privileged logons (4672) belong to `SYSTEM` or the local user account, which is expected.

See [`Investigation_Report.md`](Investigation_Report.md) for the full analysis and [`Findings_Summary.md`](Findings_Summary.md) for a short version.

---

## Limitations

- The script uses `-MaxEvents 100`, so the CSVs show only the **most recent 100** events per type (the log held 579 × 4624 and 556 × 4672 events).
- Event ID **4688** command-line data was empty, meaning *process command-line auditing* is not enabled.
- This investigation was conducted on a standalone Windows 11 workstation in a WORKGROUP environment. The collected sample did not contain Type 3 or Type 10 successful logon events. Domain-specific authentication activity was outside the scope of this investigation.

---

## Privacy Note

The personal Microsoft account e-mail address that appears in the raw event messages has been redacted in the documentation. If you publish the raw CSV files, review them first and remove any personal information.

---

## Documents

| Document | Purpose |
|----------|---------|
| [Investigation_Report.md](Investigation_Report.md) | Methodology, evidence, analysis, recommendations |
| [Findings_Summary.md](Findings_Summary.md) | Short table-based summary of the events |
