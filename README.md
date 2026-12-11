# University Database

A normalized MySQL database for a university information system: students, instructors, courses and enrollments, with sample data and queries.

| File | Step |
|---|---|
| [sql/01-schema.sql](sql/01-schema.sql) | Steps 1 & 2: tables, keys and constraints |
| [sql/02-seed.sql](sql/02-seed.sql) | Step 3: sample data |
| [sql/03-queries.sql](sql/03-queries.sql) | Step 4: the five queries |
| [results.txt](results.txt) | Output of running all of the above |

## Schema

```
instructors (instructor_id PK, name, department)
      │ 1
      │
      │ 0..n
courses (course_id PK, title UNIQUE, credits, instructor_id FK)
      │ 1
      │
      │ 0..n
enrollments (student_id PK/FK, course_id PK/FK, grade)
      │ 0..n
      │
      │ 1
students (student_id PK, name, email UNIQUE, age)
```

### Constraints

| Table | Constraint |
|---|---|
| students | `email` NOT NULL UNIQUE, `age` CHECK (age > 17) |
| instructors | `name`, `department` NOT NULL |
| courses | `title` UNIQUE, `credits` CHECK (1–10), `instructor_id` FK, set to NULL if the instructor is deleted |
| enrollments | composite PK (student_id, course_id) so a student enrolls once per course; both FKs ON DELETE CASCADE; `grade` CHECK in A–F, NULL while in progress |

### Normalization

- **1NF**: every column holds one value; no lists such as "courses" stored inside a student row.
- **2NF**: `enrollments` has a composite key and its only other column, `grade`, depends on the whole key (the student *in* that course), not on just one part of it.
- **3NF**: no column depends on another non-key column. The instructor's name and department are not copied into `courses`; a course only stores `instructor_id`. Student details live only in `students`, course details only in `courses`.

The many-to-many link between students and courses is the `enrollments` table, which removes the duplication you'd get by storing students and courses together.

## Run it

```bash
npm install
npm start      # runs all three SQL files in order and prints each query's result
npm test       # same, plus checks the results and that the constraints reject bad data
```

With no setup it starts a temporary MySQL server (downloaded on first run). To use your own MySQL instead, set `MYSQL_URI`, e.g. `mysql://root:password@127.0.0.1:3306/university` (the database must exist; the run drops and recreates the four tables).

You can also paste the three SQL files, in order, into MySQL Workbench or the `mysql` command line.
