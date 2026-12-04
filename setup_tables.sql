/* Setup for the simulated university dataset (run once, before the queries).
   Data files come from generate_university_data.py (CSV files). */
CREATE DATABASE IF NOT EXISTS university_analytics;
USE university_analytics;

CREATE TABLE students (
    student_id     VARCHAR(20) PRIMARY KEY,
    school         VARCHAR(50),
    department     VARCHAR(50),
    batch          INT,
    gender         VARCHAR(10),
    residence_type VARCHAR(15),
    school_medium  VARCHAR(15)
);

CREATE TABLE annual_performance (
    student_id     VARCHAR(20),
    academic_year  VARCHAR(10),
    year_of_study  INT,
    cgpa           DECIMAL(4,2),
    backlogs       INT,
    attendance_pct DECIMAL(4,1)
);

CREATE TABLE placements (
    student_id     VARCHAR(20),
    academic_year  VARCHAR(10),
    placement_year INT,
    placed         VARCHAR(3),
    company        VARCHAR(50),
    package_lpa    DECIMAL(5,2)
);

CREATE TABLE subject_results (
    student_id      VARCHAR(20),
    academic_year   VARCHAR(10),
    year_of_study   INT,
    subject_name    VARCHAR(30),
    course_category VARCHAR(15),
    subject_type    VARCHAR(10),
    internal_pct    DECIMAL(4,1),
    external_pct    DECIMAL(4,1),
    grade_point     DECIMAL(3,1),
    result          VARCHAR(5)
);

CREATE TABLE aptitude_scores (
    student_id    VARCHAR(20),
    test_name     VARCHAR(10),
    academic_year VARCHAR(10),
    score         DECIMAL(5,1)
);

/* Expected row counts after loading the CSV files:
   students 5872 | annual_performance 14622 | placements 3608 | subject_results 58488 | aptitude_scores 4543 */
