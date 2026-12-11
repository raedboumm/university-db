-- Step 3: sample data

INSERT INTO students (name, email, age) VALUES
  ('Amira Ben Salah', 'amira.bensalah@university.edu', 20),
  ('Youssef Trabelsi', 'youssef.trabelsi@university.edu', 22),
  ('Sara Haddad', 'sara.haddad@university.edu', 19),
  ('Karim Jlassi', 'karim.jlassi@university.edu', 24); -- not enrolled in anything

INSERT INTO instructors (name, department) VALUES
  ('Dr. Leila Mansour', 'Computer Science'),
  ('Dr. Omar Gharbi', 'Mathematics'),
  ('Dr. Nadia Ferchichi', 'Physics');

INSERT INTO courses (title, credits, instructor_id) VALUES
  ('Database Systems', 4, 1),
  ('Linear Algebra', 3, 2),
  ('Quantum Mechanics', 5, 3);

INSERT INTO enrollments (student_id, course_id, grade) VALUES
  (1, 1, 'A'),
  (2, 1, 'B'),
  (2, 2, NULL),
  (3, 3, 'A'),
  (3, 1, 'C');
