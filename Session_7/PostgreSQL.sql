CREATE TABLE departments (
    dept_id SERIAL PRIMARY KEY,
    Dept_name VARCHAR(50) UNIQUE NOT NULL
);

CREATE TABLE students (
    student_id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    age INT CHECK (age >= 18),
    dept_id INT
);

INSERT INTO departments (Dept_name) VALUES
('Computer Science'),
('Electronics'),
('Mechanical'),
('Civil'),
('Information Technology');

INSERT INTO students (name, age, dept_id) VALUES
('Arjun', 20, 1),
('Meera', 23, 2),
('Rahul', 22, 2),
('Sneha', 19, 1),
('Vikram', 24, 3),
('Ananya', 21, 1);

SELECT name, age
FROM students
ORDER BY age DESC;

SELECT name
FROM students
WHERE age > 21 AND dept_id = 2;

SELECT s.name, d.Dept_name
FROM students s
INNER JOIN departments d ON s.dept_id = d.dept_id;

SELECT AVG(age) AS average_age
FROM students;

SELECT dept_id, COUNT(*) AS student_count
FROM students
GROUP BY dept_id;

SELECT d.Dept_name, COUNT(s.student_id) AS total_students
FROM departments d
JOIN students s ON d.dept_id = s.dept_id
GROUP BY d.dept_id, d.Dept_name
HAVING COUNT(s.student_id) > 2;

UPDATE students
SET age = 25
WHERE name = 'Arjun';

DELETE FROM students
WHERE student_id = 5;

CREATE VIEW student_view AS
SELECT s.student_id, s.name, d.Dept_name, s.age
FROM students s
JOIN departments d ON s.dept_id = d.dept_id;

SELECT *
FROM student_view
WHERE age > 22;
