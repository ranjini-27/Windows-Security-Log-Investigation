# Findings Summary

**Host:** `RANJINI` · **Date:** 05-12-2026 · **Window:** 14:25 – 16:35 · **Verdict**: No clear suspicious activity identified in the examined event samples

---

## Events Collected

| Event ID | Description | Events in log | Exported to CSV | Result |
|---------:|-------------|--------------:|----------------:|--------|
| 4624 | Successful logon | 579 | 100 | Normal: 92 service (Type 5), 8 user sign-ins |
| 4625 | Failed logon | 2 | 2 | Benign: local PIN-type failures, 15:53:54 and 15:54:02 |
| 4634 | Logoff | 20 | n/a | Normal interactive logoff at 15:54:06 |
| 4672 | Special privileges | 556 | 100 | Expected: `SYSTEM` (96) and owner account (4) |
| 4688 | Process created | 52 | n/a | Normal boot chain (`wininit.exe → lsass.exe`) |
| 4798 | Group enumeration | n/a | n/a | Routine `SYSTEM` activity |

---

## Logon Type Breakdown (4624, latest 100)

| Logon Type | Meaning | Count |
|-----------:|---------|------:|
| 5 | Service | 92 |
| 7 | Unlock | 4 |
| 11 | Cached interactive | 4 |

---

## Key Takeaways

- **Only 2 failed logons**, both local (`127.0.0.1`), Type 2, status `0xC000006D` / `0xC0000380`, followed by a successful sign-in within seconds.
- **No Type 3 or Type 10 logon** events were identified in the exported sample of 100 successful logon events. This does not establish that no remote logons occurred outside the examined sample.
- **Special privileges** went only to `SYSTEM` and the machine owner's account.
- **Command-line auditing is off**: 4688 events show an empty *Process Command Line*.
- The CSV exports are capped at **100 events** per type.

---

## Next Steps

1. Enable command-line auditing for process creation.
2. Remove the `-MaxEvents` cap or filter by time range.
3. Add 4634 and 4688 to `analyze_logs.ps1`.

Full details: [Investigation_Report.md](Investigation_Report.md)
