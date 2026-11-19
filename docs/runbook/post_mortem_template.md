# Blameless Post-Mortem Template

## Incident Overview

| Field | Value |
|---|---|
| **Incident Title** | [Brief descriptive summary] |
| **Date & Time** | YYYY-MM-DD HH:MM (UTC / IST) |
| **Severity Level** | Low / Medium / High / Critical |
| **Incident Lead** | [Name / Role] |
| **Impacted Services** | Code Orbit Mobile App / Web Preview / Reminders / DB |
| **Total Duration** | XX minutes / hours |

---

## 1. Executive Summary
*A 2-3 sentence overview describing what happened, who was affected, and how normal service was restored.*

---

## 2. User & System Impact
- **User Experience**: (e.g. Daily reminders failed to trigger; CSV export crashed with timeout)
- **Data Integrity**: (e.g. 0 records lost; SQLite transaction safely rolled back)
- **Availability / Error Rate**: (e.g. Web preview returned 502 for 8 minutes; 12 error spikes logged)

---

## 3. Incident Timeline (UTC / Local)
- **HH:MM** - Anomaly detected via [HealthService / Diagnostics / User report].
- **HH:MM** - Incident triage began; logs inspected via Diagnostics log exporter.
- **HH:MM** - Root cause identified as [Description].
- **HH:MM** - Mitigation deployed via [`make rollback TAG=...` / Hotfix].
- **HH:MM** - Recovery verified across CI and Diagnostics health checks.

---

## 4. Root Cause Analysis (5 Whys)
1. **Why did the failure occur?**
2. **Why was that condition present?**
3. **Why did the automated safeguards not prevent it?**
4. **Why was the degradation not flagged sooner?**
5. **Why was our testing unable to catch this before release?**

---

## 5. What Went Well vs. What Went Wrong

### What Went Well
- Branded `AppRecoveryScreen` prevented application white screens.
- SQLite atomic transactions prevented corrupt database states.
- Circuit breaker tripped to protect downstream resources.

### Where We Got Lucky
- Anomaly was detected early before broad distribution.

### Where We Need Improvement
- Better pre-flight validation on platform channel edges.

---

## 6. Action Items & Preventive Measures

| Action Item | Owner | Priority | Target Date |
|---|---|---|---|
| Add automated test reproducing edge case | Engineer | P1 | YYYY-MM-DD |
| Update `docs/RUNBOOK.md` with new remediation steps | Tech Lead | P2 | YYYY-MM-DD |
| Adjust circuit breaker / timeout thresholds | DevOps | P2 | YYYY-MM-DD |
