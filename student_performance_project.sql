create database student_performance;
use student_performance;

show tables;
select * from exam_score_prediction limit 10;

rename table exam_score_prediction to raw_student_data;

select * from raw_student_data;

CREATE TABLE students (
    student_id INT PRIMARY KEY,
    age INT,
    gender VARCHAR(10),
    course VARCHAR(50)
);

CREATE TABLE study_details (
    student_id INT,
    study_hours INT,
    study_method VARCHAR(30),
    class_attendance INT,
    FOREIGN KEY (student_id) REFERENCES students(student_id)
);

CREATE TABLE lifestyle (
    student_id INT,
    sleep_hours INT,
    sleep_quality VARCHAR(20),
    internet_access VARCHAR(10),
    FOREIGN KEY (student_id) REFERENCES students(student_id)
);

CREATE TABLE exam_details (
    student_id INT,
    exam_difficulty VARCHAR(20),
    exam_score INT,
    FOREIGN KEY (student_id) REFERENCES students(student_id)
);

INSERT INTO students
SELECT DISTINCT
    student_id,
    age,
    gender,
    course
FROM raw_student_data;

INSERT INTO study_details
SELECT
    student_id,
    study_hours,
    study_method,
    class_attendance
FROM raw_student_data;

INSERT INTO lifestyle
SELECT
    student_id,
    sleep_hours,
    sleep_quality,
    internet_access
FROM raw_student_data;

INSERT INTO exam_details
SELECT
    student_id,
    exam_difficulty,
    exam_score
FROM raw_student_data;

SELECT COUNT(*) FROM raw_student_data;

SELECT COUNT(*) FROM students;

SELECT COUNT(*) FROM exam_details;


#####joins#####
-- purpose : combine data from multiple related tables

-- 1 : basic INNER JOIN 
-- tables : students table and exam_detail 
---- in these tables we togeathered student_id , course , and exam_score 

select * from students;
select * from exam_details;

SELECT 
    s.student_id,
    s.course,
    e.exam_score
FROM students s
JOIN exam_details e
    ON s.student_id = e.student_id;
    

-- 2️: INNER JOIN with 3 tables
-- tables : students table , study_detail table , exam_detail table
--- in these we togeathered student_id,course,study_hour , exam_score
select * from students;
select * from study_details;
select * from exam_details;

SELECT 
    s.student_id,
    s.course,
    sd.study_hours,
    e.exam_score
FROM students s
JOIN study_details sd
    ON s.student_id = sd.student_id
JOIN exam_details e
    ON s.student_id = e.student_id;
    

-- 3 LEFT JOIN (Concept demonstration)
-- Show all students even if exam data is missing
-- tables: students table , exam_details

SELECT 
    s.student_id,
    s.course,
    e.exam_score
FROM students s
LEFT JOIN exam_details e
    ON s.student_id = e.student_id;
    

## 4 RIGHT JOIN
-- Show all exam records even if student data is missing
-- tables students table , exam_details table

SELECT 
    s.student_id,
    s.course,
    e.exam_score
FROM students s
RIGHT JOIN exam_details e
    ON s.student_id = e.student_id;
 
## 5 FULL JOIN
-- Includes all students and all exam records
-- my sql lo FULL JOIN direct ga vundadhu so we simulate it using UNION

SELECT 
    s.student_id,
    s.course,
    e.exam_score
FROM students s
LEFT JOIN exam_details e
    ON s.student_id = e.student_id

UNION

SELECT 
    s.student_id,
    s.course,
    e.exam_score
FROM students s
RIGHT JOIN exam_details e
    ON s.student_id = e.student_id;




-- 6 JOIN with filter (WHERE)
-- High attendance students
--- tables : students table , study_details table , exam_details table 
select * from students;
select * from study_details ;
select * from exam_details;

SELECT 
    s.student_id,
    sd.class_attendance,
    e.exam_score
FROM students s
JOIN study_details sd
    ON s.student_id = sd.student_id
JOIN exam_details e
    ON s.student_id = e.student_id
WHERE sd.class_attendance > 75;

### GROUP BY ####
-- Q1: What is the average exam score for each course?
--- ans : -- Course-wise average exam score
 SELECT 
    s.course,
    AVG(e.exam_score) AS avg_exam_score
FROM students s
JOIN exam_details e
    ON s.student_id = e.student_id
GROUP BY s.course;


-- Q2 : Does study time affect exam performance?
--- ans : -- Average exam score by study hours

   SELECT 
    sd.study_hours,
    AVG(e.exam_score) AS avg_score
FROM study_details sd
JOIN exam_details e
    ON sd.student_id = e.student_id
GROUP BY sd.study_hours
ORDER BY sd.study_hours; 

 -- Q3 : How does sleep quality affect exam scores?
 SELECT 
    l.sleep_quality,
    AVG(e.exam_score) AS avg_score
FROM lifestyle l
JOIN exam_details e
    ON l.student_id = e.student_id
GROUP BY l.sleep_quality;

-- Q4 : How many students are enrolled in each course?
-- Number of students per course

SELECT 
    course,
    COUNT(*) AS total_students
FROM students
GROUP BY course;

#### HAVING ####
-- Purpose : Filter aggregated (Group BY ) results
-- Q1:Which courses have an average exam score greater than 70?
        SELECT s.course,
AVG(e.exam_score) AS avg_exam_score
FROM students s
JOIN exam_details e
    ON s.student_id = e.student_id
GROUP BY s.course
HAVING AVG(e.exam_score) > 70;

-- Q2:Which study-hour groups have an average score above 75?
-- Study hours with high average performance

SELECT sd.study_hours,
AVG(e.exam_score) AS avg_score
FROM study_details sd
JOIN exam_details e
    ON sd.student_id = e.student_id
GROUP BY sd.study_hours
HAVING AVG(e.exam_score) > 75
ORDER BY sd.study_hours;

-- Q3:Which attendance levels result in strong average performance?
-- Attendance levels with average score above 70

SELECT sd.class_attendance,
AVG(e.exam_score) AS avg_score
FROM study_details sd
JOIN exam_details e
    ON sd.student_id = e.student_id
GROUP BY sd.class_attendance
HAVING AVG(e.exam_score) > 70
ORDER BY sd.class_attendance DESC;


### WINDOW FUNCTIONS ###
-- functions used : RANK(), DENSE_RANK() , LAG() , LEAD()
-- 1. RANK() : assign a rank to rows within a group. if there is a tie , ranks are skipped.
-- Q1 :Which students are the top performers within each course?
SELECT
    s.student_id,
    s.course,
    e.exam_score,
    RANK() OVER (
        PARTITION BY s.course
        ORDER BY e.exam_score DESC
    ) AS course_rank
FROM students s
JOIN exam_details e
    ON s.student_id = e.student_id;
    
-- 2 . DENSE_RANK() : it is similar to RANK() but does not skip ranks when there are ties.
-- Q: Rank students within each course without skipping rank numbers.
-- Dense rank students by exam score within each course

SELECT
    s.student_id,
    s.course,
    e.exam_score,
    DENSE_RANK() OVER (
        PARTITION BY s.course
        ORDER BY e.exam_score DESC
    ) AS dense_course_rank
FROM students s
JOIN exam_details e
    ON s.student_id = e.student_id;
    
-- 3. LAG(): accesses the previous row’s value without using a self join.
-- Q:How does a student’s score compare with the previous score in the same course?
SELECT
    s.student_id,
    s.course,
    e.exam_score,
    LAG(e.exam_score) OVER (
        PARTITION BY s.course
        ORDER BY e.exam_score DESC
    ) AS previous_score
FROM students s
JOIN exam_details e
    ON s.student_id = e.student_id;
    
-- 4. LEAD():accesses the next row’s value without using a self join.
-- Q:How does a student’s score compare with the next score in the same course?
-- Compare current student score with next score in the same course

SELECT
    s.student_id,
    s.course,
    e.exam_score,
    LEAD(e.exam_score) OVER (
        PARTITION BY s.course
        ORDER BY e.exam_score DESC
    ) AS next_score
FROM students s
JOIN exam_details e
    ON s.student_id = e.student_id;
    
### CTE(Common Table Expression) ###
-- a CTE is a temporary table named result set used inside a query.
-- syntax:
WITH cte_name AS (
    SELECT column_name 1 , 
    
)
SELECT *
FROM cte_name;

 
 -- q1 : Create a temporary table that stores student exam scores, then select from it.
 -- Step 1: Create a CTE with student scores
WITH student_scores AS (
    SELECT
        s.student_id,
        s.course,
        e.exam_score
    FROM students s
    JOIN exam_details e
        ON s.student_id = e.student_id
)

-- Step 2: Use the CTE
SELECT *
FROM student_scores;

--- Q2:Find the average score for each course using a CTE.
-- Course-wise average score using CTE

WITH course_avg AS (
    SELECT
        s.course,
        AVG(e.exam_score) AS avg_score
    FROM students s
    JOIN exam_details e
        ON s.student_id = e.student_id
    GROUP BY s.course
)
SELECT *
FROM course_avg
ORDER BY avg_score DESC;

-- Q3:Average score per course using a CTE
-- Step 1: Calculate course averages
WITH course_avg AS (
    SELECT
        s.course,
        AVG(e.exam_score) AS avg_score
    FROM students s
    JOIN exam_details e
        ON s.student_id = e.student_id
    GROUP BY s.course
)

-- Step 2: Display course averages
SELECT *
FROM course_avg;

