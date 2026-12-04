"""
Synthetic university academic dataset (NOT real student data).
Generates 5 related tables for the "Academic Dashboards" project:
  students, annual_performance, subject_results, aptitude_scores, placements
Run:  python generate_university_data.py
Change SEED to get a different (but still reproducible) dataset.
"""
import os
import numpy as np
import pandas as pd

SEED = 2026
rng = np.random.default_rng(SEED)

OUT_DIR = "university_data"
os.makedirs(OUT_DIR, exist_ok=True)

BATCHES = range(2017, 2025)   # admission year (4-year programmes)
AYS = range(2020, 2025)       # academic years 2020-21 ... 2024-25 (5 years of history)

# per_batch = approx. intake per batch, depts = {name: (share, placement_factor)}
SCHOOLS = {
    "School of Engineering": dict(code="ENG", per_batch=360, female=0.30, eng_med=0.55, backlog_f=1.25,
        depts={"CSE": (.30, .6), "ECE": (.18, .3), "EEE": (.12, .1), "Mechanical": (.20, 0.0), "Civil": (.20, -.2)}),
    "School of Applied Science": dict(code="SAS", per_batch=120, female=0.50, eng_med=0.45, backlog_f=1.0,
        depts={"Physics": (.3, -.3), "Chemistry": (.3, -.3), "Mathematics": (.4, -.2)}),
    "School of Agriculture": dict(code="AGR", per_batch=120, female=0.40, eng_med=0.35, backlog_f=0.9,
        depts={"Agronomy": (.5, -.4), "Horticulture": (.5, -.4)}),
    "School of Applied Health": dict(code="SAH", per_batch=150, female=0.70, eng_med=0.50, backlog_f=0.7,
        depts={"Nursing": (.45, .2), "Physiotherapy": (.3, 0.0), "Medical Lab Technology": (.25, -.1)}),
}

def ay_label(ay):
    return f"{ay}-{str(ay + 1)[-2:]}"

# ---------------------------------------------------------------- students
stu = []
for school, cfg in SCHOOLS.items():
    names = list(cfg["depts"])
    weights = [cfg["depts"][d][0] for d in names]
    for b in BATCHES:
        n = int(cfg["per_batch"] * rng.uniform(0.9, 1.1))
        dept = rng.choice(names, size=n, p=weights)
        female = rng.random(n) < cfg["female"]
        hostel = rng.random(n) < 0.55
        p_eng = min(0.9, cfg["eng_med"] + 0.02 * (b - 2017))   # English-medium share rises slowly
        eng = rng.random(n) < p_eng
        ability = rng.normal(0, 1, n) + 0.15 * female + 0.10 * eng   # hidden, not exported
        for i in range(n):
            stu.append(dict(
                student_id=f"{b}{cfg['code']}{i + 1:04d}",
                school=school, department=dept[i], batch=b,
                gender="Female" if female[i] else "Male",
                residence_type="Hosteller" if hostel[i] else "Day Scholar",
                school_medium="English" if eng[i] else "Non-English",
                ability_=ability[i], pf_=cfg["depts"][dept[i]][1], bf_=cfg["backlog_f"]))
students_full = pd.DataFrame(stu)

# ---------------------------------------------------------------- annual + subjects
SUBJECTS = {
    1: [("Mathematics-I", "Maths", "Theory"), ("English-I", "English", "Theory"),
        ("Core Subject-1", "Core", "Theory"), ("Core Lab-1", "Lab", "Lab")],
    2: [("Mathematics-II", "Maths", "Theory"), ("English-II", "English", "Theory"),
        ("Core Subject-2", "Core", "Theory"), ("Core Lab-2", "Lab", "Lab")],
    3: [("Core Subject-3", "Core", "Theory"), ("Core Subject-4", "Core", "Theory"),
        ("Elective-1", "Elective", "Theory"), ("Core Lab-3", "Lab", "Lab")],
    4: [("Core Subject-5", "Core", "Theory"), ("Core Subject-6", "Core", "Theory"),
        ("Elective-2", "Elective", "Theory"), ("Core Lab-4", "Lab", "Lab")],
}
ATT_TREND = {2020: -3.0, 2021: 0.0, 2022: 1.0, 2023: 1.5, 2024: 2.0}   # online year dip, then recovery

annual, subj = [], []
for s in students_full.itertuples():
    backlog = 0
    for yos in range(1, 5):
        ay = s.batch + yos - 1
        cleared = rng.binomial(backlog, 0.45)
        lam = np.exp(-0.55 - 0.95 * s.ability_ + 0.15 * (yos - 1)) * s.bf_ * rng.gamma(2.0, 0.5)
        backlog = backlog - cleared + rng.poisson(lam)
        if not (AYS.start <= ay < AYS.stop):
            continue
        cgpa = (7.3 + 1.0 * s.ability_ + 0.05 * (yos - 1) + 0.02 * (ay - 2020)
                - 0.06 * min(backlog, 10) + rng.normal(0, 0.3))
        att = (80 + 3.5 * s.ability_ - (3 if s.residence_type == "Day Scholar" else 0)
               - 1.0 * (yos - 1) + ATT_TREND[ay] + rng.normal(0, 7))
        annual.append(dict(student_id=s.student_id, academic_year=ay_label(ay), year_of_study=yos,
                           cgpa=round(float(np.clip(cgpa, 4.5, 9.95)), 2), backlogs=int(backlog),
                           attendance_pct=round(float(np.clip(att, 35, 99.5)), 1)))
        for name, cat, typ in SUBJECTS[yos]:
            z = 0.8 * s.ability_ + 0.02 * (ay - 2020) + 0.55 * rng.normal()
            eng_adj = (0.7 if s.school_medium == "English" else -0.2) if cat == "English" else 0.0
            math_adj = -0.2 if cat == "Maths" else 0.0
            if typ == "Lab":
                internal = 70 + 9 * z + rng.normal(0, 5)
                external = 62 + 11 * z + rng.normal(0, 5)
                fail = external < 40
            else:
                internal = 61 + 11 * z + rng.normal(0, 5)
                external = 47 + 13 * z + rng.normal(0, 6)
                fail = external < 25
            gp = 0.0 if fail else float(np.clip(7.3 + z + eng_adj + math_adj, 4, 10))
            subj.append(dict(student_id=s.student_id, academic_year=ay_label(ay), year_of_study=yos,
                             subject_name=name, course_category=cat, subject_type=typ,
                             internal_pct=round(float(np.clip(internal, 15, 100)), 1),
                             external_pct=round(float(np.clip(external, 5, 100)), 1),
                             grade_point=round(gp, 1), result="Fail" if fail else "Pass"))

annual_df = pd.DataFrame(annual)
subject_df = pd.DataFrame(subj)

# ---------------------------------------------------------------- aptitude scores (Cocubes / AMCAT)
amap = students_full.set_index("student_id")
apt = []
for r in annual_df[annual_df.year_of_study == 3].itertuples():
    s = amap.loc[r.student_id]
    ay = int(r.academic_year[:4])
    eng = s.school_medium == "English"
    if rng.random() < 0.65:
        sc = 45 + 12 * s.ability_ + 4 * eng + 0.8 * (ay - 2020) + rng.normal(0, 9)
        apt.append(dict(student_id=r.student_id, test_name="Cocubes", academic_year=r.academic_year,
                        score=round(float(np.clip(sc, 10, 100)), 1)))
    if rng.random() < 0.60:
        sc = 450 + 90 * s.ability_ + 30 * eng + 6 * (ay - 2020) + rng.normal(0, 60)
        apt.append(dict(student_id=r.student_id, test_name="AMCAT", academic_year=r.academic_year,
                        score=round(float(np.clip(sc, 200, 900)), 0)))
apt_df = pd.DataFrame(apt)

# ---------------------------------------------------------------- placements (final-year students)
COMPANIES = {
    "School of Engineering": ["TechNova Systems", "BlueRiver Infotech", "Orbit Soft", "Delta Manufacturing", "Quantum Labs"],
    "School of Applied Science": ["Prime Analytics", "Orbit Soft", "EduBridge Learning", "Quantum Labs"],
    "School of Agriculture": ["AgriGrow Ltd", "GreenField Seeds", "Prime Agro Foods"],
    "School of Applied Health": ["Sunrise Health Group", "MediCare Plus Hospitals", "LifeLine Diagnostics"],
}
plc = []
for r in annual_df[annual_df.year_of_study == 4].itertuples():
    s = amap.loc[r.student_id]
    ay = int(r.academic_year[:4])
    logit = -0.15 + 0.85 * s.ability_ + s.pf_ + 0.10 * (ay - 2020) - 0.12 * min(r.backlogs, 5)
    placed = rng.random() < 1 / (1 + np.exp(-logit))
    company, pkg = None, None
    if placed:
        company = rng.choice(COMPANIES[s.school])
        pkg = round(float(np.clip(np.exp(rng.normal(np.log(3.8) + 0.4 * s.pf_ + 0.15 * max(s.ability_, 0), 0.3)), 2.0, 25.0)), 2)
    plc.append(dict(student_id=r.student_id, academic_year=r.academic_year, placement_year=ay + 1,
                    placed="Yes" if placed else "No", company=company, package_lpa=pkg))
plc_df = pd.DataFrame(plc)

students_df = students_full[["student_id", "school", "department", "batch", "gender",
                             "residence_type", "school_medium"]]

tables = {"students": students_df, "annual_performance": annual_df, "subject_results": subject_df,
          "aptitude_scores": apt_df, "placements": plc_df}
for name, df in tables.items():
    df.to_csv(os.path.join(OUT_DIR, f"{name}.csv"), index=False)
    print(f"{name:20s} {len(df):>7,} rows")

# ---------------------------------------------------------------- Excel workbook
from openpyxl import load_workbook
from openpyxl.styles import Font, PatternFill, Alignment
from openpyxl.utils import get_column_letter

README = [
    ("SYNTHETIC DATASET - Academic Dashboards project", ""),
    ("", ""),
    ("Important", "All data is randomly generated. No real students, no real university records. Say this clearly in your README / resume."),
    ("Coverage", "4 schools, 13 departments, batches (admission year) 2017-2024, academic years 2020-21 to 2024-25 (5 years)."),
    ("", ""),
    ("TABLE", "WHAT IT HOLDS (one row = ...)"),
    ("students", "one student. student_id, school, department, batch, gender, residence_type (Hosteller/Day Scholar), school_medium (English/Non-English)"),
    ("annual_performance", "one student in one academic year. cgpa, backlogs (pending at year end), attendance_pct. Use for backlogs, high performers, attendance dashboards"),
    ("subject_results", "one student in one subject. internal_pct, external_pct, grade_point, result. course_category = Maths/English/Core/Elective/Lab. Use for English/Maths GPA, internal/external marks, lab fail rate"),
    ("aptitude_scores", "one Cocubes or AMCAT attempt (3rd-year students). Cocubes simulated on 0-100, AMCAT on 200-900"),
    ("placements", "one final-year student. placed Yes/No, company, package_lpa. placement_year = year of graduation"),
    ("", ""),
    ("Join key", "student_id links all tables to students."),
    ("Known simplifications", "backlogs are generated independently of subject_results fails; attendance is one overall % per year; gender/hostel effects are mild assumptions, not facts."),
]
xlsx_path = os.path.join(OUT_DIR, "university_dashboard_data.xlsx")
with pd.ExcelWriter(xlsx_path, engine="openpyxl") as xw:
    pd.DataFrame(README).to_excel(xw, sheet_name="README", index=False, header=False)
    for name, df in tables.items():
        df.to_excel(xw, sheet_name=name, index=False)

wb = load_workbook(xlsx_path)
hdr_fill = PatternFill("solid", fgColor="1F4E78")
for ws in wb.worksheets:
    for row in ws.iter_rows():
        for c in row:
            c.font = Font(name="Arial", size=10)
    if ws.title == "README":
        ws.column_dimensions["A"].width = 24
        ws.column_dimensions["B"].width = 120
        ws["A1"].font = Font(name="Arial", size=13, bold=True)
        for r in (3, 6):
            for c in ws[r]:
                c.font = Font(name="Arial", size=10, bold=True)
        for row in ws.iter_rows(min_row=1, max_row=ws.max_row):
            for c in row:
                c.alignment = Alignment(wrap_text=True, vertical="top")
        continue
    for c in ws[1]:
        c.font = Font(name="Arial", size=10, bold=True, color="FFFFFF")
        c.fill = hdr_fill
    ws.freeze_panes = "A2"
    ws.auto_filter.ref = ws.dimensions
    for i, col in enumerate(ws.columns, 1):
        w = max(len(str(c.value)) if c.value is not None else 0 for c in list(col)[:300])
        ws.column_dimensions[get_column_letter(i)].width = min(max(w + 3, 12), 32)
wb.save(xlsx_path)
print("saved", xlsx_path)
