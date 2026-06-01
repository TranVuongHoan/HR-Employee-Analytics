# 1. Data Preparation

## Dataset Overview

The dataset `05_HR_Employee_Payroll.xlsx` contains **500 employee records** across **10 departments** with **9 job levels**, covering the full payroll and performance cycle for one fiscal year.

## Data Fields

| Field | Type | Description |
|-------|------|-------------|
| `Employee_ID` | String | Unique identifier for each employee (e.g., EMP-0001) |
| `Full_Name` | String | Employee full name |
| `Gender` | String | Employee gender (Male / Female — with variants) |
| `Age` | Integer | Employee age in years |
| `Department` | String | Department name (52 raw variants → 10 actual) |
| `Job_Level` | String | Seniority level: Intern, Junior, Senior, Lead, Manager, Sr. Manager, Director, VP, C-Level |
| `Employment_Type` | String | Full-time, Part-time, Contract, Intern |
| `Employment_Status` | String | Active, Resigned, Terminated, On Leave, Probation |
| `Education_Level` | String | Highest education attained |
| `Gross_Salary_VND` | Float | Total gross salary in Vietnamese Dong |
| `Net_Salary_VND` | Float | Take-home pay after deductions |
| `Base_Salary_VND` | Float | Base salary before bonuses |
| `Performance_Score` | Float | Score from 0–10 scale |
| `Attendance_Rate` | Float | Percentage of working days attended |
| `Perf_Bonus_VND` | Float | Performance-based bonus |
| `Tet_Bonus_VND` | Float | Lunar New Year bonus |
| `Start_Date` | Date | Employee hire date |
| `Exit_Date` | Date | Resignation/termination date (if applicable) |

## Dataset Size

- **Rows:** 500 employee records
- **Columns:** 18 fields
- **Period:** 1 fiscal year
- **Departments:** 10 (after normalization)
- **Job Levels:** 9

## Initial Observations

- Department field has **52 unique raw values** due to free-text entry
- Gender field has **6 raw variants** (M, Male, F, Female, Nam, Nữ)
- Employment Status has **14 raw variants**
- 8 records have **negative salary values**
- 14 employees have **age below 18** (likely data entry errors)
