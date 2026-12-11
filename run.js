// Runs sql/01-schema.sql, 02-seed.sql and 03-queries.sql in order and prints each query's result.
// Uses MYSQL_URI if set, otherwise starts a temporary MySQL server.
// `npm test` also checks the results against what the sample data should give.
const fs = require("fs");
const path = require("path");
const assert = require("node:assert");
const mysql = require("mysql2/promise");
const { createDB } = require("mysql-memory-server");

const FILES = ["01-schema.sql", "02-seed.sql", "03-queries.sql"];
const CHECK = process.argv.includes("--check");

// shortcut: splits on ";" at end of line, so a ";" inside a string at a line end would break it
const statements = (sql) =>
  sql
    .split(/;[ \t]*(?:--[^\n]*)?\r?\n|;\s*$/)
    .map((s) => s.trim())
    .filter((s) => s.split("\n").some((line) => line.trim() && !line.trim().startsWith("--")));

(async () => {
  const tempDb = process.env.MYSQL_URI ? null : await createDB();
  const conn = await mysql.createConnection(
    process.env.MYSQL_URI || { host: "127.0.0.1", port: tempDb.port, user: tempDb.username, database: tempDb.dbName }
  );
  const results = [];

  try {
    for (const file of FILES) {
      console.log(`\n=== ${file} ===`);
      for (const sql of statements(fs.readFileSync(path.join(__dirname, "sql", file), "utf8"))) {
        const [result] = await conn.query(sql);
        results.push(result);
        if (file !== "03-queries.sql") continue; // schema and seed: just run them

        console.log("\n" + sql + ";");
        if (Array.isArray(result)) console.table(result);
        else console.log(`-> ${result.affectedRows} row(s) affected`);
      }
    }
    console.log(`\nSchema and sample data loaded, ${results.length} statements run.`);

    if (CHECK) {
      const q = results.slice(-8); // the 8 statements in 03-queries.sql
      assert.deepEqual(q[0].map((r) => r.name).sort(), ["Amira Ben Salah", "Sara Haddad", "Youssef Trabelsi"]);
      assert.equal(q[1].length, 3);
      assert.ok(q[1].every((r) => r.instructor));
      assert.deepEqual(q[2].map((r) => r.name), ["Karim Jlassi"]);
      assert.equal(q[3].affectedRows, 1);
      assert.equal(q[4][0].email, "amira.b.salah@university.edu");
      assert.equal(q[5].affectedRows, 1);
      assert.ok(!q[6].some((r) => r.course_id === 3), "course 3 deleted");
      assert.ok(!q[7].some((r) => r.course_id === 3), "its enrollments deleted too");

      // Constraints reject bad data
      const rejects = (sql) => assert.rejects(conn.query(sql), sql);
      await rejects("INSERT INTO students (name, email, age) VALUES ('Kid', 'kid@university.edu', 16)");
      await rejects("INSERT INTO students (name, email, age) VALUES ('Copy', 'sara.haddad@university.edu', 20)");
      await rejects("INSERT INTO students (email, age) VALUES ('noname@university.edu', 20)");
      await rejects("INSERT INTO enrollments (student_id, course_id) VALUES (1, 1)");
      await rejects("INSERT INTO enrollments (student_id, course_id) VALUES (99, 1)");
      await rejects("INSERT INTO enrollments (student_id, course_id, grade) VALUES (4, 1, 'Z')");
      await rejects("INSERT INTO courses (title, credits) VALUES ('Zero', 0)");
      console.log("All checks passed");
    }
  } finally {
    await conn.end();
    if (tempDb) await tempDb.stop();
  }
})().catch((err) => {
  console.error(err);
  process.exit(1);
});
