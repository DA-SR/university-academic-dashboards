Use University_analytics;
select * from Students;
select * from annual_performance;
/* 1.	 Backlogs data 
-	Number of students every year having  more than 10, more than 5 and more than 3 and zero backlogs 
( for each year of students in School of Engineering, School of applied science, School of agriculture, School of applied health). 
Give school wise, batch wise, male and female separately ( Get any data of any campus).  -Give trends over last 3 years
*/
Select count(*) as Total_Students,s.school as stu_school,s.batch as stu_batch, 
s.gender as stu_gender, ap.academic_year as acad_year,
SUM(CASE When ap.backlogs=0 then 1 else 0 End) as "Student_with_0_backlogs",
SUM(CASE When ap.backlogs>10 then 1 else 0 End) as "Student_with_>_10_backlogs",
SUM(CASE When ap.backlogs>5 then 1 else 0 End) as "Student_with_>_5_backlogs",
SUM(CASE When ap.backlogs>3 then 1 else 0 End) as "Student_with_>_3_backlogs"
from annual_performance ap join students s on s.student_id = ap.student_id
where ap.academic_year in ('2022-23', '2023-24','2024-25')
group by ap.academic_year, s.school, s.batch, s.gender
order by ap.academic_year, s.school, s.batch, s.gender;


/*2.High performers ( Students with CGPA >9, CGPA>8 again school wise, batchwise , male and female; Give trends over last 5 years*/
Select count(*) as Total_Students, s.school as stu_school, s.batch as stu_batch, s.gender as stu_gen,
ap.academic_year as Acad_Year,
SUM(CASE WHEN ap.CGPA > 9 THEN 1 ELSE 0 END) as "High_Performers with CGPA>9",
SUM(CASE WHEN ap.CGPA > 8 THEN 1 ELSE 0 END) as "High_Performers with CGPA>8" 
from annual_performance ap join students s on s.student_id = ap.student_id
where ap.academic_year in ('2020-21','2021-22','2022-23','2023-24','2024-25')
group by ap.academic_year, s.school, s.batch, s.gender
order by ap.academic_year, s.school, s.batch, s.gender;


CREATE TABLE placements (
    student_id     VARCHAR(20),
    academic_year  VARCHAR(10),
    placement_year INT,
    placed         VARCHAR(3),
    company        VARCHAR(50),
    package_lpa    DECIMAL(5,2)
);

/*3.Placement data of last 5 years , department wise, school wise, male and female*/
Select * from Placements;
select p.placement_year,s.department as stu_dept, s.school as stu_school,s.gender as stu_gender, count(*) as Total_Eligible_Students,
SUM(CASE WHEN P.placed='Yes' Then 1 Else 0 End) as "Students_Placed"
from placements p join students s on s.student_id = p.student_id
where p.academic_year in ('2020-21','2021-22','2022-23','2023-24','2024-25')
group by p.placement_year,s.department, s.school, s.gender
order by p.placement_year,s.department, s.school, s.gender;

SELECT COUNT(*) FROM placements;                          -- expected 3608
SELECT placed, COUNT(*) FROM placements GROUP BY placed;

TRUNCATE TABLE placements;
ALTER TABLE placements MODIFY package_lpa VARCHAR(10);

UPDATE placements SET company = NULL WHERE company = '';
UPDATE placements SET package_lpa = NULL WHERE package_lpa = '';
ALTER TABLE placements MODIFY package_lpa DECIMAL(5,2);

/* 4.	Numbers of students having less than 65 % attendance , school wise, batch wise, male and female, 
hostellers and day scholars ( get data where not there for a particular campus); give trends over last five years */
Select Count(*) as Total_Students, s.school as Stu_school, s.batch as Stu_Batch, s.gender as Stu_Gender,
s.residence_type as stu_residence, ap.academic_year,
SUM(CASE WHEN ap.attendance_pct < 65 THEN 1 ELSE 0 END) as "Student_With_Below_65_Attn_Percentage"
from annual_performance ap join students s on s.student_id = ap.student_id
group by s.school,s.batch, s.gender, s.residence_type,ap.academic_year
order by s.school,s.batch, s.gender, s.residence_type,ap.academic_year;


/*5.	Number of students having > 90 % attendance, >80% attendance, again school wise, 
batchwise, day scholars and hostellers and male and female; Give trends over last five years*/
Select s.school,s.batch, s.gender, s.residence_type, ap.academic_year,
SUM(CASE WHEN ap.attendance_pct > 90 THEN 1 ELSE 0 END) as "Student_With_>90_Attn_Pct",
SUM(CASE WHEN ap.attendance_pct > 80 THEN 1 ELSE 0 END) as "Student_With_>80_Attn_Pct"
from annual_performance ap join students s on s.student_id = ap.student_id
where ap.academic_year in ('2020-21','2021-22','2022-23','2023-24','2024-25')
group by s.school, s.batch, s.gender,s.residence_type, ap.academic_year
order by s.school, s.batch, s.gender,s.residence_type;

/* 6.Percentage of students with English medium background batchwise, school wise, male and female*/
select s.school, s.batch, s.gender,
ROUND(100*SUM(CASE WHEN s.school_medium = 'English' Then 1 Else 0 End)/Count(*),1) as Only_English_Medium_Students_PCT
from students s 
group by s.school, s.batch, s.gender
order by s.school, s.batch, s.gender;

/*7.Percentage of students with English medium – trends over last 5 years*/
select ap.academic_year,
ROUND(100*SUM(CASE WHEN s.school_medium = 'English' THEN 1 ELSE 0 END)/COUNT(*),1) as English_Medium_Student_Percent
from annual_performance ap join students s on s.student_id = ap.student_id
where ap.academic_year in ('2020-21','2021-22','2022-23','2023-24','2024-25')
group by ap.academic_year order by ap.academic_year;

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

select * from subject_results;
SELECT COUNT(*) FROM subject_results;

select * from aptitude_scores;
select count(*) from aptitude_scores;

/*8.Percentage of students having gpa of more than >8 in English course, batch wise, school wise; Trends over last 5 years*/
Select s.school,s.batch,sub.academic_year,
ROUND(100* SUM(CASE WHEN sub.grade_point>8 THEN 1 ELSE 0 End)/Count(*),1) as "Student GPA In English"
from subject_results sub join students s on sub.student_id = s.student_id
where sub.course_category = 'English'
group by s.school, s.batch,sub.academic_year
order by s.school, s.batch,sub.academic_year;

/*9.Distribution of Cocubes scores as well as AMCAT scores over last 5 years*/
-- Cocubes: score bands per year
SELECT academic_year,
       COUNT(*) AS Total_Attempts,
       SUM(CASE WHEN score < 40 THEN 1 ELSE 0 END)                  AS Below_40,
       SUM(CASE WHEN score >= 40 AND score < 60 THEN 1 ELSE 0 END)  AS Band_40_to_59,
       SUM(CASE WHEN score >= 60 AND score < 80 THEN 1 ELSE 0 END)  AS Band_60_to_79,
       SUM(CASE WHEN score >= 80 THEN 1 ELSE 0 END)                 AS Band_80_Plus
FROM aptitude_scores
WHERE test_name = 'Cocubes'
GROUP BY academic_year
ORDER BY academic_year;

-- AMCAT: score bands per year
SELECT academic_year,
       COUNT(*) AS Total_Attempts,
       SUM(CASE WHEN score < 400 THEN 1 ELSE 0 END)                   AS Below_400,
       SUM(CASE WHEN score >= 400 AND score < 500 THEN 1 ELSE 0 END)  AS Band_400_to_499,
       SUM(CASE WHEN score >= 500 AND score < 600 THEN 1 ELSE 0 END)  AS Band_500_to_599,
       SUM(CASE WHEN score >= 600 AND score < 700 THEN 1 ELSE 0 END)  AS Band_600_to_699,
       SUM(CASE WHEN score >= 700 THEN 1 ELSE 0 END)                  AS Band_700_Plus
FROM aptitude_scores
WHERE test_name = 'AMCAT'
GROUP BY academic_year
ORDER BY academic_year;

/*10.Percentage of students with > 7.5 gpa in maths courses, batch wise, school wise and trends in last 3 years*/
select s.school, s.batch,sub.course_category,sub.academic_year,count(*) as Total_Maths_Results,
Round(100*SUM(CASE WHEN sub.grade_point > 7.5 THEN 1 ELSE 0 END)/COUNT(*),1) as "Maths_GPA_Above_7_5_Pct"
from subject_results sub join students s on sub.student_id = s.student_id
where sub.course_category='Maths'
and sub.academic_year in ('2022-23','2023-24', '2024-25')
group by sub.academic_year, s.school, s.batch,sub.course_category 
order by sub.academic_year, s.school, s.batch,sub.course_category;

/*11.Percentage of students with internal marks more than 50% ,  more than 60% subject wise trends for the last 3 years*/
select count(*) as Total_Results, academic_year, subject_name,
Round(100*SUM(CASE WHEN internal_pct > 50 THEN 1 ELSE 0 END)/COUNT(*),1) as "Students_internal_marks_more_than_50%",
Round(100*SUM(CASE WHEN internal_pct > 60 THEN 1 ELSE 0 END)/COUNT(*),1) as "Students_internal_marks_more_than_60%"
from subject_results 
where academic_year in ('2022-23','2023-24', '2024-25')
group by academic_year, subject_name
order by academic_year, subject_name;

/*12.Percentage of students with external marks more than 30% , more than 40%  and more than 50% in the last 3 years*/
select count(*) as Total_Results, academic_year, subject_name,
Round(100*SUM(CASE WHEN external_pct > 30 THEN 1 ELSE 0 END)/COUNT(*),1) as "Students_external_marks_more_than_30%",
Round(100*SUM(CASE WHEN external_pct > 40 THEN 1 ELSE 0 END)/COUNT(*),1) as "Students_external_marks_more_than_40%",
Round(100*SUM(CASE WHEN external_pct > 50 THEN 1 ELSE 0 END)/COUNT(*),1) as "Students_external_marks_more_than_50%"
from subject_results
where academic_year in ('2022-23','2023-24', '2024-25')
group by academic_year, subject_name
order by academic_year, subject_name;

/*13.Percentage of fail students in lab courses in the last 3 years, trends*/
select Count(*) as Total_Lab_Result, subject_type,academic_year,
ROUND(100*SUM(CASE WHEN result='Fail' THEN 1 ELSE 0 END)/COUNT(*),1) AS "FAILED_STUDENTS_IN_LAB_COURSES"
from subject_results
where subject_type = 'Lab' and academic_year in ('2022-23','2023-24', '2024-25')
group by subject_type,academic_year
order by subject_type,academic_year
