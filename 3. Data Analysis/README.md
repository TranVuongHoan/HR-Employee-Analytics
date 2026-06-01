# 3. Data Analysis

## Analysis Overview

20 SQL queries and 7 Python EDA charts covering workforce demographics, attrition, compensation, and performance.

---

## 1. Workforce Overview

- **Total Employees:** 500
- **Active:** 277 (55.4%)
- **Resigned:** 76 (15.2%)
- **On Leave:** 68 (13.6%)
- **Probation:** 50 (10.0%)
- **Terminated:** 29 (5.8%)

---

## 2. Attrition Analysis

- **Overall Attrition Rate:** 21.0% (76 voluntary + 29 terminations)
- **Highest Risk Age Group:** 31–35 years → **30.6% attrition** (employees with 5–10 years experience at peak employability)
- **Highest Risk Department:** IT → **25.3% attrition** (intense tech talent competition)
- **Lowest Attrition:** HR department → **13.3%** (benchmark for best practices)
- **Intern Attrition:** 26.6% — poor intern-to-hire conversion

**Attrition by Department:**

| Department | Attrition Rate |
|------------|---------------|
| IT | 25.3% |
| Customer Service | 23.1% |
| Finance | 23.3% |
| R&D | 22.0% |
| Legal | 22.2% |
| Logistics | 20.0% |
| Operations | 18.9% |
| Sales | 18.3% |
| Marketing | 19.6% |
| HR | 13.3% |

---

## 3. Compensation Structure

**Median Gross Salary by Department (M VND):**

| Department | Median Salary |
|------------|--------------|
| R&D | 55.4M |
| Legal | 43.8M |
| IT | 42.2M |
| Finance | 36.6M |
| Sales | 28.4M |
| HR | 27.5M |
| Marketing | 22.0M |
| Operations | 21.7M |
| Logistics | 20.6M |
| Customer Service | 16.2M |

**Salary by Job Level:**

| Level | Median Base (M VND) | Avg Tet Bonus (M VND) |
|-------|--------------------|-----------------------|
| Intern | 6.2 | 12.3 |
| Junior | 12.0 | 25.4 |
| Senior | 22.0 | 42.3 |
| Lead | 27.5 | 58.8 |
| Manager | 42.0 | 82.6 |
| Sr. Manager | 54.0 | 109.8 |
| Director | 62.8 | 119.4 |
| VP | 77.5 | 140.8 |
| C-Level | 124.0 | 218.2 |

---

## 4. Gender Pay Gap

- **Male median salary:** 33.0M VND
- **Female median salary:** 29.2M VND
- **Gap:** 13% — with nearly identical performance scores (Male: 3.36 vs Female: 3.35)
- **Gap exists across all levels** — requires department × level audit

---

## 5. Performance Analysis

- **69% of employees** (320/458 with scores) have Performance Score ≤ 4 (Below Average)
- **Only 10 employees** score above 6/10
- **C-Level avg: 2.60/10** — lower than Intern (3.56/10) — evaluation methodology issue
- **Best performing dept:** Finance (3.61 avg)
- **Lowest performing dept:** Legal (3.10 avg)

**Score Distribution:**

| Band | Count |
|------|-------|
| 1–2 (Poor) | 69 |
| 2–4 (Below Avg) | 251 |
| 4–6 (Average) | 128 |
| 6–8 (Good) | 6 |
| 8–10 (Excellent) | 4 |

---

## Further Exploration

- **Tenure vs. Attrition:** Does longer tenure reduce attrition risk?
- **Salary vs. Performance:** Are high performers being paid competitively?
- **Succession Planning:** Identify high-performers at risk of leaving
- **Department Equity:** Deep-dive gender pay gap at each dept × level combination
- **Seasonal Attrition:** Are resignations concentrated post-bonus (after Tet)?
