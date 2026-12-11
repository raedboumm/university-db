-- Step 4: queries

-- 1. All students enrolled in "Database Systems"
SELECT s.student_id, s.name, s.email, e.grade
FROM students s
JOIN enrollments e ON e.student_id = s.student_id
JOIN courses c     ON c.course_id = e.course_id
WHERE c.title = 'Database Systems';

-- 2. All courses with the name of their instructor (LEFT JOIN keeps courses with no instructor)
SELECT c.course_id, c.title, c.credits, i.name AS instructor, i.department
FROM courses c
LEFT JOIN instructors i ON i.instructor_id = c.instructor_id;

-- 3. Students not enrolled in any course
SELECT s.student_id, s.name, s.email
FROM students s
LEFT JOIN enrollments e ON e.student_id = s.student_id
WHERE e.student_id IS NULL;

-- 4. Update a student's email address
UPDATE students
SET email = 'amira.b.salah@university.edu'
WHERE student_id = 1;

SELECT student_id, name, email FROM students WHERE student_id = 1;

-- 5. Delete a course by its ID (its enrollments are removed too, via ON DELETE CASCADE)
DELETE FROM courses
WHERE course_id = 3;

SELECT course_id, title FROM courses;
SELECT student_id, course_id, grade FROM enrollments;
