# 👥 HR & Employee Payroll Analytics

This repository contains an in-depth analysis of HR and employee payroll data extracted from `05_HR_Employee_Payroll.xlsx`. The analysis covers workforce demographics, attrition risk, compensation structure, and performance evaluation across 500 employees and 10 departments.

---

## 📁 Repository Structure

| Folder | Contents |
|--------|----------|
| `1. Data Preparation/` | Dataset overview, field descriptions, raw data profile |
| `2. Data Cleaning/` | Data quality issues found and normalization applied |
| `3. Data Analysis/` | 20 SQL queries + 7 Python EDA charts |
| `4. Report Creation/` | Interactive HTML dashboard (open in browser) |

---

## 🔑 Key Findings

- **21% attrition rate** — 105/500 employees resigned or terminated
- **Age group 31–35 is highest risk** with 30.6% attrition
- **13% gender pay gap** — Male median 33M vs Female 29.2M VND despite equal performance scores
- **52 raw department name variants** normalized to 10 actual departments
- **69% of employees** score ≤4/10 on performance (below average)
- **C-Level avg performance: 2.60/10** — lower than Intern (3.56/10)

---

## 🛠️ Tools Used

- **Python** — pandas, matplotlib (EDA & visualization)
- **SQL** — DuckDB/PostgreSQL compatible (20 analytical queries)
- **HTML/JS/Chart.js** — Interactive storytelling dashboard
