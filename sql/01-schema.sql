-- Step 1 & 2: schema design and table creation (MySQL 8)
-- Each table describes one thing; every non-key column depends only on its table's key (3NF).

DROP TABLE IF EXISTS enrollments;
DROP TABLE IF EXISTS courses;
DROP TABLE IF EXISTS students;
DROP TABLE IF EXISTS instructors;

CREATE TABLE students (
  student_id INT AUTO_INCREMENT PRIMARY KEY,
  name       VARCHAR(100) NOT NULL,
  email      VARCHAR(255) NOT NULL UNIQUE,
  age        INT NOT NULL CHECK (age > 17)
);

CREATE TABLE instructors (
  instructor_id INT AUTO_INCREMENT PRIMARY KEY,
  name          VARCHAR(100) NOT NULL,
  department    VARCHAR(100) NOT NULL
);

CREATE TABLE courses (
  course_id     INT AUTO_INCREMENT PRIMARY KEY,
  title         VARCHAR(150) NOT NULL UNIQUE,
  credits       INT NOT NULL CHECK (credits BETWEEN 1 AND 10),
  -- Each course is taught by one instructor; if that instructor is removed the course stays, unassigned
  instructor_id INT NULL,
  FOREIGN KEY (instructor_id) REFERENCES instructors (instructor_id) ON DELETE SET NULL
);

-- Many-to-many link between students and courses
CREATE TABLE enrollments (
  student_id INT NOT NULL,
  course_id  INT NOT NULL,
  grade      CHAR(1) NULL CHECK (grade IN ('A', 'B', 'C', 'D', 'F')), -- NULL = course still in progress
  PRIMARY KEY (student_id, course_id), -- a student can enroll in a course only once
  FOREIGN KEY (student_id) REFERENCES students (student_id) ON DELETE CASCADE,
  FOREIGN KEY (course_id)  REFERENCES courses (course_id)   ON DELETE CASCADE
);
