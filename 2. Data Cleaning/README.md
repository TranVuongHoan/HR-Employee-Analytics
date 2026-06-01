# 2. Data Cleaning

## Data Quality Issues Found

### Issue 1 — Department Name Variants (Critical)
- **Problem:** 52 different raw department name strings for 10 actual departments
- **Examples:** "CNTT", "IT", "Cong nghe", "it", "Information Technology" all refer to the same IT department
- **Fix:** Applied normalization dictionary mapping all variants to standard names
- **Impact:** Without this fix, department-level analysis would be completely skewed

### Issue 2 — Negative Salary Values
- **Problem:** 8 records with negative `Gross_Salary_VND` (lowest: -79M VND)
- **Likely cause:** Deduction amounts accidentally entered in the salary column
- **Fix:** Applied `clip(lower=0)` — flagged for manual audit
- **Impact:** Average salary calculations and payroll totals would be inflated

### Issue 3 — Age Errors
- **Problem:** 14 employees with age < 18 (minimum found: age 5)
- **Likely cause:** Wrong birth year entered (e.g., 2019 instead of 1999)
- **Fix:** Flagged as invalid; excluded from age-group analysis
- **Impact:** Age-band attrition analysis would be misleading

### Issue 4 — Gender Standardization
- **Problem:** 6 raw gender variants: "M", "Male", "F", "Female", "Nam", "Nữ"
- **Fix:** Mapped all to "Male" / "Female"
- **Impact:** Gender pay gap analysis requires consistent grouping

### Issue 5 — Employment Status Variants
- **Problem:** 14 raw variants for 5 actual statuses
- **Examples:** "Dang Lam", "Working", "Active" all mean Active
- **Fix:** Applied status normalization dictionary

### Issue 6 — Missing Performance Scores
- **Problem:** 42 records (8.4%) have no Performance_Score
- **Fix:** Excluded from performance analysis; flagged for HR follow-up

## Cleaning Summary

| Issue | Records Affected | Action Taken |
|-------|-----------------|--------------|
| Dept name variants | 500 (all) | Normalized to 10 standard names |
| Negative salaries | 8 | Clipped to 0, flagged |
| Age < 18 | 14 | Flagged, excluded from age analysis |
| Gender variants | ~50 | Mapped to Male/Female |
| Status variants | ~100 | Mapped to 5 standard statuses |
| Missing perf score | 42 | Excluded from perf analysis |
