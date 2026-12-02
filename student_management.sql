-- ==========================================
-- STUDENT MANAGEMENT SYSTEM
-- Database: MySQL
-- ==========================================

CREATE DATABASE IF NOT EXISTS student_management;
USE student_management;

-- 1. Create Students Table

CREATE TABLE Students (
    student_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    department VARCHAR(50),
    admission_year INT
);

-- 2. Create Courses Table

CREATE TABLE Courses (
    course_id INT AUTO_INCREMENT PRIMARY KEY,
    course_name VARCHAR(100) NOT NULL,
    course_code VARCHAR(20) UNIQUE NOT NULL,
    credits INT NOT NULL
);

-- 3. Create Enrollments Table

CREATE TABLE Enrollments (
    enrollment_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT NOT NULL,
    course_id INT NOT NULL,
    enrollment_date DATE NOT NULL,
    marks DECIMAL(5,2),
    grade VARCHAR(2),

    FOREIGN KEY (student_id)
        REFERENCES Students(student_id),

    FOREIGN KEY (course_id)
        REFERENCES Courses(course_id),

    UNIQUE (student_id, course_id),

    CHECK (marks IS NULL OR (marks >= 0 AND marks <= 100))
);

-- ==========================================
-- INSERT SAMPLE STUDENT DATA
-- ==========================================

INSERT INTO Students
(first_name, last_name, email, department, admission_year)
VALUES
('Ananya', 'Sharma', 'ananya@gmail.com', 'CSE', 2023),
('Rahul', 'Verma', 'rahul@gmail.com', 'IT', 2022),
('Priya', 'Das', 'priya@gmail.com', 'CSE', 2023),
('Aman', 'Patel', 'aman@gmail.com', 'ECE', 2022),
('Sneha', 'Roy', 'sneha@gmail.com', 'IT', 2023),
('Arjun', 'Mehta', 'arjun@gmail.com', 'CSE', 2022),
('Neha', 'Singh', 'neha@gmail.com', 'ECE', 2023),
('Rohan', 'Gupta', 'rohan@gmail.com', 'IT', 2022);

-- ==========================================
-- INSERT COURSE DATA
-- ==========================================

INSERT INTO Courses
(course_name, course_code, credits)
VALUES
('Database Management Systems', 'CS301', 4),
('Python Programming', 'CS302', 3),
('Computer Networks', 'CS303', 4),
('Machine Learning', 'CS304', 4),
('Web Development', 'CS305', 3);

-- ==========================================
-- INSERT ENROLLMENT DATA
-- ==========================================

INSERT INTO Enrollments
(student_id, course_id, enrollment_date, marks, grade)
VALUES
(1, 1, '2025-01-10', 88, 'A'),
(1, 2, '2025-01-10', 92, 'A'),
(1, 4, '2025-01-10', 85, 'A'),
(2, 1, '2025-01-12', 76, 'B'),
(2, 3, '2025-01-12', 81, 'A'),
(3, 1, '2025-01-15', 95, 'A'),
(3, 2, '2025-01-15', 89, 'A'),
(3, 5, '2025-01-15', 91, 'A'),
(4, 3, '2025-01-18', 72, 'B'),
(4, 5, '2025-01-18', 68, 'C'),
(5, 2, '2025-01-20', 84, 'A'),
(5, 4, '2025-01-20', 90, 'A'),
(6, 1, '2025-01-22', 79, 'B'),
(6, 4, '2025-01-22', 87, 'A'),
(7, 3, '2025-01-25', 93, 'A'),
(8, 2, '2025-01-27', 74, 'B');

-- ==========================================
-- SQL QUERIES
-- ==========================================

-- 1. Display all students

SELECT * FROM Students;

-- 2. Display all available courses

SELECT * FROM Courses;

-- 3. Find students belonging to CSE department

SELECT *
FROM Students
WHERE department = 'CSE';

-- 4. Display student names with their enrolled courses

SELECT
    s.student_id,
    CONCAT(s.first_name, ' ', s.last_name) AS student_name,
    c.course_name,
    e.marks,
    e.grade
FROM Students s
JOIN Enrollments e
    ON s.student_id = e.student_id
JOIN Courses c
    ON e.course_id = c.course_id;

-- 5. Calculate average marks in each course

SELECT
    c.course_name,
    ROUND(AVG(e.marks), 2) AS average_marks
FROM Courses c
JOIN Enrollments e
    ON c.course_id = e.course_id
GROUP BY c.course_id, c.course_name;

-- 6. Find students scoring above 85

SELECT
    s.first_name,
    s.last_name,
    c.course_name,
    e.marks
FROM Students s
JOIN Enrollments e
    ON s.student_id = e.student_id
JOIN Courses c
    ON e.course_id = c.course_id
WHERE e.marks > 85;

-- 7. Count students in each department

SELECT
    department,
    COUNT(*) AS total_students
FROM Students
GROUP BY department;

-- 8. Find the highest marks in each course

SELECT
    c.course_name,
    MAX(e.marks) AS highest_marks
FROM Courses c
JOIN Enrollments e
    ON c.course_id = e.course_id
GROUP BY c.course_id, c.course_name;

-- 9. Find students whose marks are above
-- the overall average marks

SELECT
    s.first_name,
    s.last_name,
    e.marks
FROM Students s
JOIN Enrollments e
    ON s.student_id = e.student_id
WHERE e.marks > (
    SELECT AVG(marks)
    FROM Enrollments
);

-- 10. Count students enrolled in each course

SELECT
    c.course_name,
    COUNT(e.student_id) AS enrolled_students
FROM Courses c
LEFT JOIN Enrollments e
    ON c.course_id = e.course_id
GROUP BY c.course_id, c.course_name;

-- ==========================================
-- CREATE A VIEW
-- ==========================================

CREATE OR REPLACE VIEW Student_Performance AS
SELECT
    s.student_id,
    CONCAT(s.first_name, ' ', s.last_name) AS student_name,
    s.department,
    ROUND(AVG(e.marks), 2) AS average_marks,
    COUNT(e.course_id) AS total_courses
FROM Students s
LEFT JOIN Enrollments e
    ON s.student_id = e.student_id
GROUP BY
    s.student_id,
    s.first_name,
    s.last_name,
    s.department;

-- Display student performance

SELECT * FROM Student_Performance;

-- ==========================================
-- CREATE A STORED PROCEDURE
-- ==========================================

DELIMITER //

CREATE PROCEDURE GetStudentDetails(IN input_student_id INT)
BEGIN
    SELECT
        s.student_id,
        s.first_name,
        s.last_name,
        s.email,
        s.department,
        c.course_name,
        e.marks,
        e.grade
    FROM Students s
    LEFT JOIN Enrollments e
        ON s.student_id = e.student_id
    LEFT JOIN Courses c
        ON e.course_id = c.course_id
    WHERE s.student_id = input_student_id;
END //

DELIMITER ;

-- Execute stored procedure

CALL GetStudentDetails(1);

-- ==========================================
-- CREATE INDEX FOR FASTER SEARCHING
-- ==========================================

CREATE INDEX idx_student_department
ON Students(department);

CREATE INDEX idx_enrollment_course
ON Enrollments(course_id);

-- ==========================================
-- END OF PROJECT
-- ==========================================
