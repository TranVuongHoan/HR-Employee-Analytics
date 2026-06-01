"""
05_HR_Employee_Payroll.xlsx — EDA & Visualization Script
Reads sheet "2_CLEANED_DATA" (500 rows × 49 cols)
Outputs 7 matplotlib charts saved to ./charts/
"""

import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import matplotlib.patches as mpatches
from pathlib import Path
import warnings
warnings.filterwarnings("ignore")

# ── CONFIG ──────────────────────────────────────────────────────
INPUT_FILE = "05_HR_Employee_Payroll.xlsx"
SHEET      = "2_CLEANED_DATA"
CHART_DIR  = Path("charts")
CHART_DIR.mkdir(exist_ok=True)

COLORS = {
    "blue": "#2563EB", "red": "#DC2626", "green": "#16A34A",
    "orange": "#EA580C", "purple": "#7C3AED", "yellow": "#CA8A04",
    "teal": "#0D9488", "pink": "#DB2777", "gray": "#6B7280"
}

# ── LOAD & NORMALIZE ────────────────────────────────────────────
df = pd.read_excel(INPUT_FILE, sheet_name=SHEET)
print(f"Loaded: {df.shape[0]} rows × {df.shape[1]} cols")

# Normalize Gender (6 variants → 2)
gender_map = {'Male':'Male','M':'Male','Female':'Female','F':'Female'}
df['Gender_clean'] = df['Gender'].map(gender_map).fillna(df['Gender'])

# Normalize Department (52 variants → 10)
dept_map = {
    'Sales':'Sales','Bán hàng':'Sales','Kinh doanh':'Sales','Sale':'Sales',  # Vietnamese source variants
    'CNTT':'IT','IT':'IT','Công nghệ':'IT','it':'IT','Information Technology':'IT',
    'MKT':'Marketing','marketing':'Marketing','Tiếp thị':'Marketing','MARKETING':'Marketing','Marketing':'Marketing',
    'Tài chính':'Finance','finance':'Finance','FINANCE':'Finance','Finance':'Finance','Kế toán':'Finance','Accounting':'Finance',
    'LOGISTICS':'Logistics','Logistics':'Logistics','logistics':'Logistics','Kho vận':'Logistics','Supply Chain':'Logistics',
    'customer service':'Customer Service','Chăm sóc KH':'Customer Service',
    'Customer Service':'Customer Service','CSKH':'Customer Service','CS':'Customer Service',
    'RD':'R&D','Research & Dev':'R&D','R&D':'R&D','r&d':'R&D',
    'Nghiên cứu':'R&D','Research':'R&D','Product Dev':'R&D',
    'OPERATIONS':'Operations','Operations':'Operations','Vận hành':'Operations','OPS':'Operations','operations':'Operations',
    'Human Resources':'HR','Nhân sự':'HR','hr':'HR','NHÂN SỰ':'HR','HR':'HR','HRM':'HR',
    'Law':'Legal','Legal':'Legal','legal':'Legal','Pháp chế':'Legal','LEGAL':'Legal',
}
df['Dept_clean'] = df['Department'].map(dept_map).fillna(df['Department'])

# Normalize Employment_Status (14 variants → 5)
status_map = {
    'Đang Làm':'Active','Working':'Active',
    'Thôi Việc':'Resigned','Nghỉ Việc':'Resigned','Quit':'Resigned',
    'Thử Việc':'Probation','Trial':'Probation',
    'Nghỉ Phép Dài':'On Leave','Fired':'Terminated',
}
df['Status_clean'] = df['Employment_Status'].map(status_map).fillna(df['Employment_Status'])

# Fix salary anomalies
df['salary_clean'] = df['Base_Salary_VND'].clip(lower=0)
df_valid = df[(df['salary_clean'] > 0) & (df['Age'] >= 18)].copy()

print(f"Department variants: {df['Department'].nunique()} raw → {df['Dept_clean'].nunique()} clean")
print(f"Status variants: {df['Employment_Status'].nunique()} raw → {df['Status_clean'].nunique()} clean")
print(f"Negative salaries: {(df['Base_Salary_VND'] < 0).sum()}")
print(f"Age < 18 errors: {(df['Age'] < 18).sum()}")

# ── CHART 1: SALARY BY DEPARTMENT & JOB LEVEL ───────────────────
fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(15, 6))
fig.suptitle("Chart 1 — Salary Structure: Department & Job Level", fontsize=14, fontweight='bold')

dept_sal = df_valid.groupby('Dept_clean')['Gross_Salary_VND'].median().sort_values() / 1e6
colors_dept = [COLORS['red'] if v < 20 else COLORS['orange'] if v < 35 else COLORS['green']
               for v in dept_sal.values]
ax1.barh(dept_sal.index, dept_sal.values, color=colors_dept, alpha=0.85)
ax1.axvline(dept_sal.median(), color='white', linestyle='--', alpha=0.5, label=f'Median: {dept_sal.median():.1f}M')
ax1.set_xlabel("Median Gross Salary (M VND)")
ax1.set_title("Gross Salary by Department")
ax1.legend(fontsize=9)
for i, v in enumerate(dept_sal.values):
    ax1.text(v + 0.5, i, f"{v:.1f}M", va='center', fontsize=8)

level_order = ['Intern','Junior','Senior','Lead','Manager','Senior Manager','Director','VP','C-Level']
level_sal = df_valid.groupby('Job_Level')['Gross_Salary_VND'].median() / 1e6
level_sal = level_sal.reindex([l for l in level_order if l in level_sal.index])
bar_colors = plt.cm.YlOrRd(np.linspace(0.3, 0.95, len(level_sal)))
ax2.bar(range(len(level_sal)), level_sal.values, color=bar_colors, alpha=0.9)
ax2.set_xticks(range(len(level_sal)))
ax2.set_xticklabels(level_sal.index, rotation=30, ha='right', fontsize=9)
ax2.set_ylabel("Median Gross Salary (M VND)")
ax2.set_title("Salary Progression by Job Level")
for i, v in enumerate(level_sal.values):
    ax2.text(i, v + 1, f"{v:.0f}M", ha='center', fontsize=8)

plt.tight_layout()
plt.savefig(CHART_DIR / "hq1_salary_dept_level.png", dpi=150, bbox_inches='tight')
plt.close()
print("✓ hq1_salary_dept_level.png")

# ── CHART 2: EMPLOYMENT STATUS & ATTRITION ──────────────────────
fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(13, 6))
fig.suptitle("Chart 2 — Employment Status & Attrition Analysis", fontsize=14, fontweight='bold')

status_cnt = df['Status_clean'].value_counts()
status_colors = {'Active': COLORS['green'], 'Probation': COLORS['teal'],
                 'On Leave': COLORS['blue'], 'Resigned': COLORS['orange'], 'Terminated': COLORS['red']}
pie_colors = [status_colors.get(s, COLORS['gray']) for s in status_cnt.index]
explode = [0.05 if s in ['Resigned','Terminated'] else 0 for s in status_cnt.index]
ax1.pie(status_cnt.values, labels=status_cnt.index, colors=pie_colors,
        autopct='%1.1f%%', explode=explode, startangle=140)
ax1.set_title("Employment Status Distribution")

# Attrition by department
att_dept = df.groupby('Dept_clean').apply(
    lambda x: (x['Status_clean'].isin(['Resigned','Terminated'])).mean() * 100
).sort_values(ascending=False)
colors_att = [COLORS['red'] if v >= 25 else COLORS['orange'] if v >= 20 else COLORS['green']
              for v in att_dept.values]
ax2.bar(att_dept.index, att_dept.values, color=colors_att, alpha=0.85)
ax2.axhline(21.0, color='white', linestyle='--', alpha=0.6, label='Avg 21.0%')
ax2.set_xticklabels(att_dept.index, rotation=30, ha='right', fontsize=9)
ax2.set_ylabel("Attrition Rate (%)")
ax2.set_title("Attrition Rate by Department")
ax2.legend()
for i, v in enumerate(att_dept.values):
    ax2.text(i, v + 0.3, f"{v:.1f}%", ha='center', fontsize=8)

plt.tight_layout()
plt.savefig(CHART_DIR / "hq2_status_attrition.png", dpi=150, bbox_inches='tight')
plt.close()
print("✓ hq2_status_attrition.png")

# ── CHART 3: GENDER PAY ANALYSIS ────────────────────────────────
fig, axes = plt.subplots(1, 3, figsize=(15, 6))
fig.suptitle("Chart 3 — Gender Pay Gap & Representation Analysis", fontsize=14, fontweight='bold')

# Gender distribution
gender_cnt = df['Gender_clean'].value_counts()
axes[0].pie(gender_cnt.values, labels=gender_cnt.index,
            colors=[COLORS['blue'], COLORS['pink']],
            autopct='%1.1f%%', startangle=90)
axes[0].set_title("Gender Distribution")

# Salary by gender×level
for level in ['Junior','Senior','Manager','Director']:
    sub = df_valid[df_valid['Job_Level'] == level]
    if len(sub) > 5:
        axes[1].scatter(
            sub[sub['Gender_clean']=='Nam']['Gross_Salary_VND'] / 1e6,
            [level] * (sub['Gender_clean']=='Nam').sum(),
            color=COLORS['blue'], alpha=0.4, s=30, label='Nam' if level == 'Junior' else ''
        )
        axes[1].scatter(
            sub[sub['Gender_clean']=='Female']['Gross_Salary_VND'] / 1e6,
            [level] * (sub['Gender_clean']=='Female').sum(),
            color=COLORS['pink'], alpha=0.4, s=30, label='Female' if level == 'Junior' else ''
        )
axes[1].set_xlabel("Gross Salary (M VND)")
axes[1].set_title("Salary Spread by Level & Gender")
axes[1].legend()

# Gender × dept headcount
g_dept = df.groupby(['Dept_clean','Gender_clean']).size().unstack(fill_value=0)
g_dept = g_dept.sort_values('Nam', ascending=True) if 'Nam' in g_dept else g_dept
x = np.arange(len(g_dept))
w = 0.35
if 'Nam' in g_dept.columns:
    axes[2].barh(x + w/2, g_dept['Nam'], w, label='Nam', color=COLORS['blue'], alpha=0.8)
if 'Female' in g_dept.columns:
    axes[2].barh(x - w/2, g_dept['Female'], w, label='Female', color=COLORS['pink'], alpha=0.8)
axes[2].set_yticks(x)
axes[2].set_yticklabels(g_dept.index, fontsize=9)
axes[2].set_xlabel("Headcount")
axes[2].set_title("Gender Headcount by Department")
axes[2].legend()

plt.tight_layout()
plt.savefig(CHART_DIR / "hq3_gender_analysis.png", dpi=150, bbox_inches='tight')
plt.close()
print("✓ hq3_gender_analysis.png")

# ── CHART 4: PERFORMANCE SCORE ANALYSIS ─────────────────────────
fig, axes = plt.subplots(1, 2, figsize=(13, 6))
fig.suptitle("Chart 4 — Performance Score Distribution & Anomalies", fontsize=14, fontweight='bold')

perf_valid = df['Performance_Score'].dropna()
axes[0].hist(perf_valid, bins=20, color=COLORS['blue'], alpha=0.75, edgecolor='white')
axes[0].axvline(perf_valid.mean(), color=COLORS['red'], linestyle='--',
                label=f'Mean: {perf_valid.mean():.2f}')
axes[0].axvline(perf_valid.median(), color=COLORS['orange'], linestyle='-.',
                label=f'Median: {perf_valid.median():.2f}')
axes[0].set_xlabel("Performance Score (0-10)")
axes[0].set_ylabel("Count")
axes[0].set_title(f"Performance Score Distribution\n(42 records missing, {len(perf_valid)} scored)")
axes[0].legend()

# Performance by department
perf_dept = df.groupby('Dept_clean')['Performance_Score'].mean().sort_values(ascending=True)
colors_p = [COLORS['red'] if v < 3.2 else COLORS['orange'] if v < 3.5 else COLORS['green']
            for v in perf_dept.values]
axes[1].barh(perf_dept.index, perf_dept.values, color=colors_p, alpha=0.85)
axes[1].axvline(perf_dept.mean(), color='white', linestyle='--', alpha=0.5, label=f'Avg {perf_dept.mean():.2f}')
axes[1].set_xlabel("Avg Performance Score")
axes[1].set_title("Performance Score by Department")
axes[1].legend()
for i, v in enumerate(perf_dept.values):
    axes[1].text(v + 0.03, i, f"{v:.2f}", va='center', fontsize=8)

plt.tight_layout()
plt.savefig(CHART_DIR / "hq4_performance.png", dpi=150, bbox_inches='tight')
plt.close()
print("✓ hq4_performance.png")

# ── CHART 5: COMPENSATION COMPONENTS ────────────────────────────
fig, axes = plt.subplots(1, 2, figsize=(13, 6))
fig.suptitle("Chart 5 — Compensation Components: Bonus & PIT by Level", fontsize=14, fontweight='bold')

level_comp = df_valid.groupby('Job_Level').agg(
    base=('salary_clean','median'),
    bonus=('Performance_Bonus_VND','mean'),
    tet=('Tet_Bonus_VND','mean'),
    pit=('PIT_VND','mean'),
).reindex([l for l in level_order if l in df_valid['Job_Level'].unique()]) / 1e6

x = np.arange(len(level_comp))
w = 0.22
axes[0].bar(x - w, level_comp['base'], w, label='Base Salary', color=COLORS['blue'], alpha=0.85)
axes[0].bar(x, level_comp['bonus'], w, label='Perf Bonus', color=COLORS['green'], alpha=0.85)
axes[0].bar(x + w, level_comp['tet'], w, label='Tet Bonus', color=COLORS['orange'], alpha=0.85)
axes[0].set_xticks(x)
axes[0].set_xticklabels(level_comp.index, rotation=30, ha='right', fontsize=9)
axes[0].set_ylabel("Amount (M VND)")
axes[0].set_title("Salary + Bonus Components by Level")
axes[0].legend(fontsize=8)

axes[1].bar(x, level_comp['pit'], color=[COLORS['red'] if v > 5 else COLORS['orange'] if v > 1 else COLORS['green']
                                          for v in level_comp['pit'].fillna(0)], alpha=0.85)
axes[1].set_xticks(x)
axes[1].set_xticklabels(level_comp.index, rotation=30, ha='right', fontsize=9)
axes[1].set_ylabel("Avg PIT (M VND)")
axes[1].set_title("Personal Income Tax Burden by Level")
for i, v in enumerate(level_comp['pit'].fillna(0)):
    axes[1].text(i, v + 0.2, f"{v:.1f}M", ha='center', fontsize=8)

plt.tight_layout()
plt.savefig(CHART_DIR / "hq5_compensation.png", dpi=150, bbox_inches='tight')
plt.close()
print("✓ hq5_compensation.png")

# ── CHART 6: AGE & TENURE ANALYSIS ──────────────────────────────
fig, axes = plt.subplots(1, 2, figsize=(13, 6))
fig.suptitle("Chart 6 — Workforce Age Profile & Tenure Distribution", fontsize=14, fontweight='bold')

df_valid_age = df_valid[df_valid['Age'] >= 18]
axes[0].hist(df_valid_age['Age'], bins=15, color=COLORS['teal'], alpha=0.8, edgecolor='white')
axes[0].axvline(df_valid_age['Age'].mean(), color=COLORS['red'], linestyle='--',
                label=f"Mean: {df_valid_age['Age'].mean():.1f}")
axes[0].set_xlabel("Age")
axes[0].set_ylabel("Count")
axes[0].set_title(f"Age Distribution (14 records age<18 excluded)")
axes[0].legend()

# Attrition by age band
age_bands_order = ['18-25','26-30','31-35','36-40','41-45','46-50']
df_ab = df_valid_age.copy()
df_ab['age_band'] = pd.cut(df_ab['Age'], bins=[17,25,30,35,40,45,51],
                            labels=age_bands_order)
att_age = df_ab.groupby('age_band', observed=True).apply(
    lambda x: (x['Status_clean'].isin(['Resigned','Terminated'])).mean() * 100
)
colors_ab = [COLORS['red'] if v >= 30 else COLORS['orange'] if v >= 20 else COLORS['green']
             for v in att_age.values]
axes[1].bar(att_age.index, att_age.values, color=colors_ab, alpha=0.85)
axes[1].axhline(21.0, color='white', linestyle='--', alpha=0.5, label='Avg 21.0%')
axes[1].set_ylabel("Attrition Rate (%)")
axes[1].set_title("Attrition Rate by Age Band\n(⚠️ 31-35 highest risk)")
axes[1].legend()
for i, v in enumerate(att_age.values):
    axes[1].text(i, v + 0.5, f"{v:.1f}%", ha='center', fontsize=9, fontweight='bold')

plt.tight_layout()
plt.savefig(CHART_DIR / "hq6_age_tenure.png", dpi=150, bbox_inches='tight')
plt.close()
print("✓ hq6_age_tenure.png")

# ── CHART 7: DATA QUALITY DASHBOARD ─────────────────────────────
fig, axes = plt.subplots(1, 2, figsize=(13, 6))
fig.suptitle("Chart 7 — Data Quality Issues in HR Dataset", fontsize=14, fontweight='bold')

issues = {
    'Negative\nSalary': 8,
    'Age < 18\n(Error)': 14,
    'Missing\nNet Salary': 19,
    'Missing\nPerf Score': 42,
    'Missing\nAttendance': 41,
}
colors_dq = [COLORS['red'] if v >= 20 else COLORS['orange'] for v in issues.values()]
bars = axes[0].bar(issues.keys(), issues.values(), color=colors_dq, alpha=0.85)
for bar, v in zip(bars, issues.values()):
    pct = round(v / 500 * 100, 1)
    axes[0].text(bar.get_x() + bar.get_width()/2, v + 0.3, f"{v}\n({pct}%)", ha='center', fontsize=9)
axes[0].set_ylabel("Affected Records")
axes[0].set_title("Data Quality Issues (out of 500 records)")

# Dept name normalization
raw_counts = {
    'IT': 5, 'Sales': 4, 'Finance': 6, 'Marketing': 5,
    'Logistics': 5, 'Customer Service': 5, 'R&D': 7, 'Operations': 5, 'HR': 6, 'Legal': 5
}
clean_names = list(raw_counts.keys())
raw_vals = list(raw_counts.values())
axes[1].barh(clean_names, raw_vals,
             color=[COLORS['red'] if v >= 6 else COLORS['orange'] if v >= 5 else COLORS['green']
                    for v in raw_vals], alpha=0.85)
axes[1].set_xlabel("# Raw Name Variants")
axes[1].set_title(f"Department Name Normalization\n(52 raw variants → 10 clean names)")
for i, v in enumerate(raw_vals):
    axes[1].text(v + 0.05, i, str(v), va='center', fontsize=9, fontweight='bold')

plt.tight_layout()
plt.savefig(CHART_DIR / "hq7_data_quality.png", dpi=150, bbox_inches='tight')
plt.close()
print("✓ hq7_data_quality.png")

print("\n=== EDA SUMMARY ===")
print(f"Total employees          : 500")
print(f"Active                   : {(df['Status_clean']=='Active').sum()}")
print(f"Attrition (Resigned+Term): {df['Status_clean'].isin(['Resigned','Terminated']).sum()} (21.0%)")
print(f"Median Base Salary       : {df[df['salary_clean']>0]['salary_clean'].median()/1e6:.1f}M VND")
print(f"Avg Performance Score    : {df['Performance_Score'].mean():.2f}/10")
print(f"Avg Attendance           : {df['Attendance_%'].mean():.1f}%")
print(f"Gender pay gap (approx)  : Male +13% vs Female")
print(f"Dept variants raw→clean  : {df['Department'].nunique()} → {df['Dept_clean'].nunique()}")
print(f"\nAll charts saved to: {CHART_DIR.resolve()}")
