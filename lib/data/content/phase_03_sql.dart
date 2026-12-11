import 'package:flutter/material.dart';

import '../../domain/models/phase_model.dart';
import '../../domain/models/quiz_model.dart';
import '../../domain/models/topic_model.dart';

// ─────────────────────────────────────────────────────────────
// Phase 3 — SQL & Databases
// ─────────────────────────────────────────────────────────────

const TopicModel _p3t1 = TopicModel(
  id: 'p3_t1',
  title: 'What is SQL & Why',
  estimatedMinutes: 15,
  content: '''A database is an organised place to store data so you can find, update and protect it later. A relational database (like PostgreSQL, MySQL or SQLite) stores data in tables — rows and columns, just like a spreadsheet, but much faster and safer.

SQL (Structured Query Language) is the language you use to talk to a relational database. Samjho aise: you describe WHAT you want, and the database figures out HOW to get it.

The four everyday SQL commands (often called CRUD):
• INSERT — Create new rows
• SELECT — Read rows
• UPDATE — change existing rows
• DELETE — remove rows

Before you can store anything you define a table with CREATE TABLE: its name, its columns and the data type of each column (INTEGER, TEXT, NUMERIC, DATE, BOOLEAN…). Yaad rakho: every SQL statement ends with a semicolon ;''',
  analogy: 'A database is like a school office cupboard full of registers. Each register is a table (students, fees, results), each page line is a row, and SQL is the polite request you give the clerk: "Please give me all students from Lahore."',
  whyImportant: 'Almost every real app — banking, e-commerce, food delivery, even AI apps — keeps its data in a database. As an AI engineer you will pull training data, store chat history and log model results with SQL. It is one of the most asked skills in data and backend job interviews.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description:
          'Create a table, insert rows, then read them back with SELECT.',
      code: r'''-- Table banao: students ka register (create a table)
CREATE TABLE students (
    id   INTEGER PRIMARY KEY,  -- har student ka unique number
    name TEXT NOT NULL,        -- naam khali nahi ho sakta
    city TEXT                  -- student ka shehar
);                             -- table definition khatam

-- Teen students add karo (INSERT = Create)
INSERT INTO students (id, name, city) VALUES (1, 'Ali', 'Lahore');
-- Doosra student
INSERT INTO students (id, name, city) VALUES (2, 'Sara', 'Karachi');
-- Teesra student
INSERT INTO students (id, name, city) VALUES (3, 'Bilal', 'Lahore');

-- Saare rows parho (SELECT = Read)
SELECT * FROM students;''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Online shop products',
      description: 'A small shop keeps its products in a table and uses all four CRUD commands.',
      code: r'''-- Products table: shop ka maal (inventory)
CREATE TABLE products (
    id    INTEGER PRIMARY KEY,   -- product ka unique id
    name  TEXT NOT NULL,         -- product ka naam
    price NUMERIC(10, 2),        -- price, 2 decimal places tak
    stock INTEGER DEFAULT 0      -- kitne piece bache hain
);                               -- table ready

-- Naye products add karo (Create)
INSERT INTO products (id, name, price, stock) VALUES
    (1, 'Chai Cup', 350.00, 40),     -- pehla product
    (2, 'Lawn Suit', 4500.00, 12),   -- doosra product
    (3, 'Phone Cover', 800.00, 0);   -- yeh stock se bahar hai

-- Sirf naam aur price dekho (Read)
SELECT name, price FROM products;

-- Lawn Suit ki price kam karo - sale lagi hai (Update)
UPDATE products SET price = 3999.00 WHERE id = 2;

-- Jo product khatam ho gaya usay hatao (Delete)
DELETE FROM products WHERE stock = 0;''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Using double quotes for text values',
      wrongCode: r'''INSERT INTO students (id, name) VALUES (4, "Hina");
-- PostgreSQL: column "Hina" does not exist''',
      correctCode: r'''INSERT INTO students (id, name) VALUES (4, 'Hina');
-- text values always go in single quotes''',
      explanation: 'In standard SQL (and PostgreSQL) single quotes mean a text value, while double quotes mean a column or table name. "Hina" is treated as a column, so you get an error.',
    ),
    CommonMistake(
      title: 'UPDATE or DELETE without WHERE',
      wrongCode: r'''DELETE FROM products;
-- oops: EVERY product is deleted''',
      correctCode: r'''DELETE FROM products WHERE id = 3;
-- only the product with id 3 is deleted''',
      explanation: 'Without a WHERE clause, UPDATE and DELETE apply to every row in the table. Always write the WHERE part first and double-check it.',
    ),
    CommonMistake(
      title: 'Inserting values in the wrong column order',
      wrongCode: r'''INSERT INTO products VALUES ('Chai Cup', 1, 40, 350.00);
-- values do not match the column order''',
      correctCode: r'''INSERT INTO products (id, name, price, stock)
VALUES (1, 'Chai Cup', 350.00, 40);''',
      explanation: 'If you skip the column list, values must follow the exact table order. Listing the columns explicitly makes the insert readable and safe if the table changes later.',
    ),
  ],
  summary: [
    'A relational database stores data in tables made of rows and columns.',
    'SQL is the language used to create, read, update and delete data (CRUD).',
    'CREATE TABLE defines columns and their data types.',
    'Text values use single quotes; always use WHERE with UPDATE and DELETE.',
  ],
  quiz: [
    QuizModel(
      question: 'What does SQL stand for, and what is it used for?',
      options: [
        'Simple Query Logic — styling web pages',
        'Structured Query Language — talking to relational databases',
        'Server Queue Language — sending emails',
        'Sequential Question List — writing quizzes',
      ],
      correctAnswerIndex: 1,
      hint: 'Think about what you "query".',
      explanation: 'SQL means Structured Query Language and it is used to create, read, update and delete data in relational databases. It has nothing to do with styling or emails.',
    ),
    QuizModel(
      question: 'Which SQL command is used to READ data from a table?',
      options: ['INSERT', 'UPDATE', 'SELECT', 'CREATE'],
      correctAnswerIndex: 2,
      hint: 'In CRUD, the R step.',
      explanation: 'SELECT reads (retrieves) rows. INSERT adds rows, UPDATE changes rows and CREATE builds new tables — none of them return data for you to read.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'How many rows does the final SELECT return?',
      code: r'''CREATE TABLE students (id INTEGER, name TEXT, city TEXT);
INSERT INTO students VALUES (1, 'Ali', 'Lahore');
INSERT INTO students VALUES (2, 'Sara', 'Karachi');
INSERT INTO students VALUES (3, 'Bilal', 'Lahore');
INSERT INTO students VALUES (4, 'Hina', 'Islamabad');

SELECT name FROM students WHERE city = 'Lahore';''',
      options: ['1', '4', '3', '2'],
      correctAnswerIndex: 3,
      hint: 'Count only the students whose city is exactly Lahore.',
      explanation: 'Only Ali and Bilal live in Lahore, so 2 rows come back. 4 would be the answer if there was no WHERE filter.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does the final query return?',
      code: r'''CREATE TABLE products (id INTEGER, name TEXT, stock INTEGER);
INSERT INTO products VALUES (1, 'Chai Cup', 40);
INSERT INTO products VALUES (2, 'Lawn Suit', 0);
INSERT INTO products VALUES (3, 'Phone Cover', 0);

DELETE FROM products WHERE stock = 0;
SELECT COUNT(*) FROM products;''',
      options: ['1', '0', '2', '3'],
      correctAnswerIndex: 0,
      hint: 'Two products have zero stock.',
      explanation: 'The DELETE removes the two rows with stock = 0, leaving only Chai Cup, so COUNT(*) returns 1. It is not 3 because DELETE already ran before the count.',
    ),
  ],
);

const TopicModel _p3t2 = TopicModel(
  id: 'p3_t2',
  title: 'SELECT & WHERE',
  estimatedMinutes: 20,
  content: '''SELECT picks which columns you want, FROM says which table, and WHERE filters which rows. Bilkul simple hai: SELECT name, marks FROM results WHERE marks >= 50;

Useful tools inside WHERE:
• Comparison: =, <> (not equal), >, <, >=, <=
• Combine conditions: AND, OR, NOT (use brackets to be clear)
• Ranges and lists: BETWEEN 50 AND 80, IN ('Lahore', 'Karachi')
• Patterns: LIKE 'A%' (starts with A), ILIKE in PostgreSQL ignores case
• Missing values: IS NULL / IS NOT NULL

After filtering you can sort and trim the result:
1. ORDER BY marks DESC — sort (ASC is the default)
2. LIMIT 3 — keep only the first 3 rows
3. DISTINCT — remove duplicate values

Yaad rakho: SQL runs FROM → WHERE → SELECT → ORDER BY → LIMIT, even though you write SELECT first.''',
  analogy: 'SELECT and WHERE work like a filter at a wedding gate: WHERE checks each guest against the list (only invited people pass), SELECT decides what you note down about each guest (just name and table number), and ORDER BY lines them up.',
  whyImportant: 'Most real database work is reading the right slice of data: today\'s orders, top 10 students, customers from one city. Writing precise WHERE clauses keeps your apps fast and your reports correct.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'Filter a results table with WHERE, sort with ORDER BY and keep the top rows with LIMIT.',
      code: r'''-- Results table banao (student results)
CREATE TABLE results (
    id      INTEGER PRIMARY KEY,  -- unique id
    student TEXT,                 -- student ka naam
    subject TEXT,                 -- subject ka naam
    marks   INTEGER               -- marks out of 100
);                                -- table ready

-- Kuch sample data daalo
INSERT INTO results VALUES
    (1, 'Ali', 'Math', 78),       -- Ali Math
    (2, 'Sara', 'Math', 91),      -- Sara Math
    (3, 'Bilal', 'Math', 45),     -- Bilal Math (fail)
    (4, 'Ali', 'English', 66);    -- Ali English

-- Sirf Math ke pass students, sab se zyada marks pehle
SELECT student, marks                   -- naam aur marks chahiye
FROM results                            -- results table se
WHERE subject = 'Math' AND marks >= 50  -- dono conditions true honi chahiye
ORDER BY marks DESC                     -- bade marks upar
LIMIT 2;                                -- sirf top 2''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Shop order search',
      description: 'Queries a support agent would run to find orders by city, date range, name pattern and missing data.',
      code: r'''-- Orders table (shop ke orders)
CREATE TABLE orders (
    id         INTEGER PRIMARY KEY,  -- order number
    customer   TEXT,                 -- customer ka naam
    city       TEXT,                 -- delivery city
    amount     NUMERIC(10, 2),       -- bill amount
    order_date DATE,                 -- order ki date
    phone      TEXT                  -- phone (kabhi kabhi khali)
);                                   -- table ready

-- Lahore ya Karachi ke orders, IN list se
SELECT id, customer FROM orders WHERE city IN ('Lahore', 'Karachi');

-- December 2026 ke orders, BETWEEN se date range
SELECT id, amount FROM orders                      -- id aur amount lo
WHERE order_date BETWEEN '2026-12-01' AND '2026-12-31';  -- dono dates shamil

-- Jin customers ka naam "Ah" se shuru hota hai (Ahmed, Ahsan...)
SELECT DISTINCT customer FROM orders WHERE customer LIKE 'Ah%';

-- Jin orders mein phone number missing hai - IS NULL use karo
SELECT id, customer FROM orders WHERE phone IS NULL;''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Comparing with = NULL',
      wrongCode: r'''SELECT * FROM orders WHERE phone = NULL;
-- returns 0 rows, always''',
      correctCode: r'''SELECT * FROM orders WHERE phone IS NULL;''',
      explanation: 'NULL means "unknown", and anything compared to unknown with = is also unknown (not true). Use IS NULL or IS NOT NULL to check for missing values.',
    ),
    CommonMistake(
      title: 'Mixing AND / OR without brackets',
      wrongCode: r'''SELECT * FROM orders
WHERE city = 'Lahore' OR city = 'Karachi' AND amount > 5000;
-- AND runs first: all Lahore orders slip through''',
      correctCode: r'''SELECT * FROM orders
WHERE (city = 'Lahore' OR city = 'Karachi') AND amount > 5000;''',
      explanation: 'AND has higher priority than OR, just like × before + in maths. Brackets make your intention clear and the result correct.',
    ),
    CommonMistake(
      title: 'Using a SELECT alias inside WHERE',
      wrongCode: r'''SELECT amount * 1.17 AS with_tax FROM orders
WHERE with_tax > 1000;   -- error: column "with_tax" does not exist''',
      correctCode: r'''SELECT amount * 1.17 AS with_tax FROM orders
WHERE amount * 1.17 > 1000;''',
      explanation: 'WHERE runs before SELECT, so the alias does not exist yet. Repeat the expression in WHERE (ORDER BY, which runs later, can use the alias).',
    ),
  ],
  summary: [
    'SELECT chooses columns, FROM chooses the table, WHERE filters rows.',
    'Use AND/OR with brackets, IN for lists, BETWEEN for ranges, LIKE for patterns.',
    'Check missing values with IS NULL, never = NULL.',
    'ORDER BY sorts, LIMIT trims, DISTINCT removes duplicates.',
  ],
  quiz: [
    QuizModel(
      question: 'Which clause filters ROWS in a SELECT query?',
      options: ['ORDER BY', 'WHERE', 'FROM', 'LIMIT'],
      correctAnswerIndex: 1,
      hint: 'It is the clause that holds the conditions.',
      explanation: 'WHERE keeps only the rows that match its condition. LIMIT also reduces rows, but only by count after sorting — it does not check any condition.',
    ),
    QuizModel(
      question: 'How do you find rows where the email column has no value?',
      options: [
        'WHERE email = NULL',
        'WHERE email = \'\'',
        'WHERE email IS NULL',
        'WHERE email == NULL',
      ],
      correctAnswerIndex: 2,
      hint: 'NULL needs a special operator.',
      explanation: 'IS NULL is the only correct way to test for a missing value. = NULL never evaluates to true, and an empty string \'\' is a real value, not NULL.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'Which names does this query return, in order?',
      code: r'''-- results(student, subject, marks)
-- ('Ali',   'Math',    78)
-- ('Sara',  'Math',    91)
-- ('Bilal', 'Math',    45)
-- ('Hina',  'Math',    83)
-- ('Ali',   'English', 95)

SELECT student FROM results
WHERE subject = 'Math' AND marks >= 50
ORDER BY marks DESC
LIMIT 2;''',
      options: ['Ali, Sara', 'Sara, Hina', 'Ali, Sara, Hina', 'Sara, Ali'],
      correctAnswerIndex: 1,
      hint: 'Filter to Math passes first, then sort high to low and keep two.',
      explanation: 'The Math passes are Sara 91, Hina 83 and Ali 78. Sorted descending and limited to 2 gives Sara, Hina. Ali\'s 95 is in English, so it is filtered out.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'How many rows does this query return?',
      code: r'''-- orders(id, city, amount)
-- (1, 'Lahore',  2000)
-- (2, 'Karachi', 7000)
-- (3, 'Lahore',  9000)
-- (4, 'Quetta',  8000)

SELECT id FROM orders
WHERE city = 'Lahore' OR city = 'Karachi' AND amount > 5000;''',
      options: ['2', '1', '4', '3'],
      correctAnswerIndex: 3,
      hint: 'AND is evaluated before OR.',
      explanation: 'It reads as city = Lahore OR (city = Karachi AND amount > 5000). Both Lahore orders (1, 3) match plus Karachi order 2, so 3 rows. Many people expect 2 because they assume the OR is grouped first.',
    ),
  ],
);

const TopicModel _p3t3 = TopicModel(
  id: 'p3_t3',
  title: 'JOINs Explained',
  estimatedMinutes: 25,
  content: '''Real databases split data into several tables: customers in one, orders in another. A JOIN combines rows from two tables using a matching column — usually a foreign key like orders.customer_id that points to customers.id.

The JOINs you will use most:
• INNER JOIN — only rows that have a match in BOTH tables
• LEFT JOIN — ALL rows from the left table, plus matches from the right; no match gives NULLs
• RIGHT JOIN — the mirror of LEFT JOIN (rarely used, just swap the tables)
• FULL OUTER JOIN — all rows from both sides, NULLs where there is no match

You write the matching rule after ON: FROM orders o JOIN customers c ON o.customer_id = c.id. The short names o and c are table aliases — they save typing and avoid confusion when both tables have an id column.

Samjho aise: INNER JOIN answers "which customers HAVE orders?", LEFT JOIN answers "show every customer, with orders if any" — and LEFT JOIN plus WHERE right.id IS NULL finds customers with NO orders.''',
  analogy: 'Think of two class registers: one with student names and roll numbers, another with exam marks by roll number. A JOIN lays them side by side and matches each roll number, so you can see name and marks together. A LEFT JOIN keeps every student even if their marks page is blank.',
  whyImportant: 'Almost every useful report needs data from more than one table — orders with customer names, results with student names, chat messages with user profiles. Picking the right JOIN decides whether missing data quietly disappears or shows up, which can make or break a business report.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'Match orders with customer names using INNER JOIN and compare with LEFT JOIN.',
      code: r'''-- Customers table (kaun kharid raha hai)
CREATE TABLE customers (id INTEGER PRIMARY KEY, name TEXT);
-- Orders table, customer_id customers.id ko point karta hai
CREATE TABLE orders (id INTEGER PRIMARY KEY, customer_id INTEGER, amount INTEGER);

-- Teen customers
INSERT INTO customers VALUES (1, 'Ali'), (2, 'Sara'), (3, 'Bilal');
-- Teen orders: Ali ke 2, Sara ka 1, Bilal ka koi nahi
INSERT INTO orders VALUES (101, 1, 2500), (102, 1, 1200), (103, 2, 4000);

-- INNER JOIN: sirf woh customers jin ke orders hain (3 rows)
SELECT c.name, o.amount                    -- naam aur amount
FROM orders o                              -- o = orders ka short naam
INNER JOIN customers c ON o.customer_id = c.id;  -- matching rule

-- LEFT JOIN: har customer, order ho ya na ho (4 rows, Bilal ke saath NULL)
SELECT c.name, o.amount                    -- wohi columns
FROM customers c                           -- left table = customers
LEFT JOIN orders o ON o.customer_id = c.id;  -- right side optional''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Student results report',
      description: 'Join three tables to build a results report and find students who never took an exam.',
      code: r'''-- Students, subjects aur unke beech results (marks) ka table
CREATE TABLE students (id INTEGER PRIMARY KEY, name TEXT);
-- Subjects ki list
CREATE TABLE subjects (id INTEGER PRIMARY KEY, title TEXT);
-- Results: kis student ne kis subject mein kitne marks liye
CREATE TABLE results (student_id INTEGER, subject_id INTEGER, marks INTEGER);

-- Report: student ka naam, subject ka naam aur marks
SELECT s.name, sub.title, r.marks          -- teen tables se columns
FROM results r                             -- marks yahan hain
JOIN students s ON s.id = r.student_id     -- naam ke liye join
JOIN subjects sub ON sub.id = r.subject_id -- subject title ke liye join
ORDER BY s.name, sub.title;                -- naam phir subject se sort

-- Woh students jinhon ne koi exam nahi diya
SELECT s.name                              -- sirf naam
FROM students s                            -- saare students
LEFT JOIN results r ON r.student_id = s.id -- results optional
WHERE r.student_id IS NULL;                -- match nahi mila = koi result nahi''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Forgetting the ON condition',
      wrongCode: r'''SELECT c.name, o.amount
FROM customers c, orders o;
-- 3 customers x 3 orders = 9 nonsense rows''',
      correctCode: r'''SELECT c.name, o.amount
FROM customers c
JOIN orders o ON o.customer_id = c.id;''',
      explanation: 'Without a matching rule the database pairs every row with every other row (a cross join). Always state how the tables connect with ON.',
    ),
    CommonMistake(
      title: 'Ambiguous column names',
      wrongCode: r'''SELECT id, name, amount
FROM customers
JOIN orders ON customer_id = id;
-- error: column reference "id" is ambiguous''',
      correctCode: r'''SELECT o.id, c.name, o.amount
FROM customers c
JOIN orders o ON o.customer_id = c.id;''',
      explanation: 'Both tables have an id column, so the database cannot guess which one you mean. Use table aliases and prefix columns like c.id and o.id.',
    ),
    CommonMistake(
      title: 'A WHERE filter that cancels your LEFT JOIN',
      wrongCode: r'''SELECT c.name, o.amount
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.id
WHERE o.amount > 1000;
-- customers without orders disappear''',
      correctCode: r'''SELECT c.name, o.amount
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.id AND o.amount > 1000;''',
      explanation: 'For customers with no orders, o.amount is NULL, and NULL > 1000 is not true, so WHERE removes them — the LEFT JOIN behaves like an INNER JOIN. Put conditions on the right table inside ON to keep every left row.',
    ),
  ],
  summary: [
    'A JOIN combines rows from two tables using a matching column (ON).',
    'INNER JOIN keeps only matches; LEFT JOIN keeps every row of the left table.',
    'Use table aliases (c, o) and prefix column names to avoid ambiguity.',
    'LEFT JOIN + WHERE right.key IS NULL finds rows with no match.',
  ],
  quiz: [
    QuizModel(
      question: 'Which JOIN returns every customer, even customers who have never placed an order?',
      options: [
        'INNER JOIN orders',
        'customers LEFT JOIN orders',
        'orders LEFT JOIN customers',
        'CROSS JOIN orders',
      ],
      correctAnswerIndex: 1,
      hint: 'The table you want to keep completely must be on the left.',
      explanation: 'customers LEFT JOIN orders keeps all customers and fills NULLs where no order exists. orders LEFT JOIN customers keeps all orders instead, and INNER JOIN drops customers without orders.',
    ),
    QuizModel(
      question: 'What is the purpose of the ON clause in a JOIN?',
      options: [
        'It sorts the joined result',
        'It removes duplicate rows',
        'It tells the database which columns match between the two tables',
        'It limits how many rows are returned',
      ],
      correctAnswerIndex: 2,
      hint: 'How does the database know which order belongs to which customer?',
      explanation: 'ON defines the matching rule, such as o.customer_id = c.id. Sorting is ORDER BY and removing duplicates is DISTINCT — ON does neither.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'How many rows does this INNER JOIN return?',
      code: r'''-- customers: (1, 'Ali'), (2, 'Sara'), (3, 'Bilal')
-- orders(id, customer_id, amount):
--   (101, 1, 2500)
--   (102, 1, 1200)
--   (103, 2, 4000)
--   (104, 9, 500)   -- customer 9 does not exist

SELECT c.name, o.amount
FROM orders o
INNER JOIN customers c ON o.customer_id = c.id;''',
      options: ['4', '3', '2', '5'],
      correctAnswerIndex: 1,
      hint: 'Count orders whose customer_id exists in customers.',
      explanation: 'Orders 101 and 102 match Ali and 103 matches Sara, so 3 rows. Order 104 points to customer 9 which does not exist, so INNER JOIN drops it — that is why 4 is wrong.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'Which name(s) does this query return?',
      code: r'''-- customers: (1, 'Ali'), (2, 'Sara'), (3, 'Bilal'), (4, 'Hina')
-- orders(id, customer_id): (101, 1), (102, 1), (103, 3)

SELECT c.name
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.id
WHERE o.id IS NULL;''',
      options: ['Ali', 'Bilal', 'Sara, Hina', 'No rows'],
      correctAnswerIndex: 2,
      hint: 'Which customers have no matching order at all?',
      explanation: 'Ali (customer 1) and Bilal (customer 3) have orders; Sara and Hina do not, so their o.id is NULL and they are returned. "No rows" would be the result of an INNER JOIN with the same WHERE.',
    ),
  ],
);

const TopicModel _p3t4 = TopicModel(
  id: 'p3_t4',
  title: 'GROUP BY & Aggregates',
  estimatedMinutes: 20,
  content: '''Aggregate functions squeeze many rows into one answer:
• COUNT(*) — how many rows
• SUM(amount) — total
• AVG(marks) — average
• MIN(price) / MAX(price) — smallest / largest

GROUP BY splits rows into groups first, then runs the aggregate once per group. SELECT city, SUM(amount) FROM orders GROUP BY city; gives one total per city instead of one grand total.

WHERE vs HAVING — yaad rakho:
1. WHERE filters individual rows BEFORE grouping (e.g. only 2026 orders).
2. HAVING filters whole groups AFTER grouping (e.g. only cities whose total is above 5000).

Rule of thumb: every column in SELECT must either be inside an aggregate function or be listed in GROUP BY. Also note that COUNT(column) skips NULLs, while COUNT(*) counts every row.''',
  analogy: 'Imagine a teacher with a pile of exam papers. GROUP BY is sorting the pile into stacks by class (9A, 9B, 10A). The aggregate is what you do with each stack — count papers, add marks, find the topper. HAVING is then saying "only show me stacks whose average is above 70".',
  whyImportant: 'Dashboards, sales reports and analytics all run on GROUP BY: revenue per month, orders per city, average marks per subject. Data scientists and AI engineers use it daily to explore datasets before training models.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'Count students and compute the average marks per subject.',
      code: r'''-- Results table: student, subject, marks
CREATE TABLE results (student TEXT, subject TEXT, marks INTEGER);

-- Sample data
INSERT INTO results VALUES
    ('Ali', 'Math', 78), ('Sara', 'Math', 91),        -- Math ke marks
    ('Ali', 'English', 66), ('Sara', 'English', 84),  -- English ke marks
    ('Bilal', 'Math', 45);                            -- Bilal sirf Math

-- Har subject ke liye: kitne students, average aur highest marks
SELECT subject,                           -- group ka naam
       COUNT(*)            AS students,   -- har group mein rows
       ROUND(AVG(marks), 1) AS avg_marks, -- average, 1 decimal
       MAX(marks)          AS top_marks   -- sab se zyada marks
FROM results                              -- results table se
GROUP BY subject                          -- subject ke hisaab se groups
ORDER BY avg_marks DESC;                  -- best average pehle''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Shop sales report',
      description:
          'Revenue per city for 2026, showing only cities with strong sales.',
      code: r'''-- Orders table: city, amount, order_date
CREATE TABLE orders (id INTEGER, city TEXT, amount NUMERIC(10, 2), order_date DATE);

-- Har city ki 2026 sales, sirf woh cities jahan total 50,000 se zyada
SELECT city,                                  -- group by column
       COUNT(*)    AS total_orders,           -- orders ki ginti
       SUM(amount) AS revenue,                -- kul kamai
       AVG(amount) AS avg_order               -- average bill
FROM orders                                   -- orders table
WHERE order_date >= '2026-01-01'              -- pehle rows filter (WHERE)
GROUP BY city                                 -- phir city wise groups
HAVING SUM(amount) > 50000                    -- phir groups filter (HAVING)
ORDER BY revenue DESC;                        -- sab se zyada revenue upar''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Selecting a column that is not grouped',
      wrongCode: r'''SELECT city, customer, SUM(amount)
FROM orders
GROUP BY city;
-- error: "customer" must appear in GROUP BY''',
      correctCode: r'''SELECT city, customer, SUM(amount)
FROM orders
GROUP BY city, customer;''',
      explanation: 'One city group contains many customers, so the database cannot choose which one to show. Either add the column to GROUP BY or wrap it in an aggregate.',
    ),
    CommonMistake(
      title: 'Using an aggregate inside WHERE',
      wrongCode: r'''SELECT city, SUM(amount) FROM orders
WHERE SUM(amount) > 5000
GROUP BY city;   -- error''',
      correctCode: r'''SELECT city, SUM(amount) FROM orders
GROUP BY city
HAVING SUM(amount) > 5000;''',
      explanation: 'WHERE runs before grouping, so totals do not exist yet. Conditions on aggregates belong in HAVING.',
    ),
    CommonMistake(
      title: 'Expecting COUNT(column) to count NULLs',
      wrongCode: r'''SELECT COUNT(phone) FROM customers;
-- "why is this smaller than my customer count?"''',
      correctCode: r'''SELECT COUNT(*)     AS all_customers,
       COUNT(phone) AS with_phone
FROM customers;''',
      explanation: 'COUNT(column) only counts rows where that column is not NULL. Use COUNT(*) to count all rows, and COUNT(column) when you specifically want non-missing values.',
    ),
  ],
  summary: [
    'COUNT, SUM, AVG, MIN and MAX turn many rows into one value.',
    'GROUP BY runs the aggregate once per group.',
    'WHERE filters rows before grouping; HAVING filters groups after.',
    'Every selected column must be grouped or aggregated.',
    'COUNT(*) counts all rows; COUNT(column) skips NULLs.',
  ],
  quiz: [
    QuizModel(
      question: 'What is the difference between WHERE and HAVING?',
      options: [
        'They are exactly the same',
        'HAVING filters rows before grouping, WHERE filters groups after',
        'WHERE only works with numbers',
        'WHERE filters rows before grouping, HAVING filters groups after',
      ],
      correctAnswerIndex: 3,
      hint: 'Think about the order: filter rows, group, filter groups.',
      explanation: 'WHERE works on individual rows before GROUP BY; HAVING works on the grouped results and can use aggregates like SUM(). The second option has them backwards, which is the common confusion.',
    ),
    QuizModel(
      question: 'Which query gives the number of orders per city?',
      options: [
        'SELECT city, COUNT(*) FROM orders GROUP BY city;',
        'SELECT COUNT(city) FROM orders;',
        'SELECT city FROM orders ORDER BY city;',
        'SELECT city, SUM(*) FROM orders;',
      ],
      correctAnswerIndex: 0,
      hint: 'You need one row per city and a counting function.',
      explanation: 'GROUP BY city makes one group per city and COUNT(*) counts rows in each group. SELECT COUNT(city) without GROUP BY returns just one grand total.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this query return?',
      code: r'''-- orders(city, amount):
-- ('Lahore',  2000)
-- ('Karachi', 7000)
-- ('Lahore',  3000)
-- ('Quetta',  1000)
-- ('Karachi', 1000)

SELECT city, SUM(amount) AS total
FROM orders
GROUP BY city
HAVING SUM(amount) > 4000
ORDER BY total DESC;''',
      options: [
        'Karachi 7000, Lahore 3000',
        'Karachi 8000, Lahore 5000',
        'Lahore 5000, Karachi 8000',
        'Karachi 8000, Lahore 5000, Quetta 1000',
      ],
      correctAnswerIndex: 1,
      hint: 'Add up each city first, then drop small totals, then sort.',
      explanation: 'Totals are Karachi 8000, Lahore 5000 and Quetta 1000. HAVING removes Quetta and ORDER BY total DESC puts Karachi first. The option with Quetta ignores the HAVING filter.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this query return?',
      code: r'''-- customers(name, phone):
-- ('Ali',   '0300-1111111')
-- ('Sara',  NULL)
-- ('Bilal', '0321-2222222')
-- ('Hina',  NULL)
-- ('Usman', '0333-3333333')

SELECT COUNT(*), COUNT(phone) FROM customers;''',
      options: ['5, 5', '3, 5', '5, 3', '5, 2'],
      correctAnswerIndex: 2,
      hint: 'One of these counts ignores NULL values.',
      explanation: 'COUNT(*) counts all 5 rows, while COUNT(phone) skips the 2 NULL phones and returns 3. "5, 5" is wrong because COUNT(column) never counts NULLs.',
    ),
  ],
);

const TopicModel _p3t5 = TopicModel(
  id: 'p3_t5',
  title: 'Python + PostgreSQL (psycopg2)',
  estimatedMinutes: 25,
  content: '''PostgreSQL is a powerful, free, production-grade database. To use it from Python you need a driver — psycopg2 is the classic one (install with pip install psycopg2-binary).

The basic flow:
1. Connect with psycopg2.connect(...) — this gives you a connection.
2. Open a cursor with conn.cursor() — the cursor runs SQL.
3. Run SQL with cur.execute(sql, params).
4. Read results with cur.fetchone() (one row as a tuple) or cur.fetchall() (a list of tuples).
5. Save changes with conn.commit() — without it INSERT/UPDATE/DELETE are thrown away.

Never build SQL with f-strings or + from user input. Pass values separately using %s placeholders: cur.execute("SELECT * FROM users WHERE email = %s", (email,)). psycopg2 escapes them safely, which blocks SQL injection attacks. Note: always %s, even for numbers, and params must be a tuple or list.

Context managers keep things tidy: with conn: commits automatically if the block succeeds (or rolls back on error), and with conn.cursor() as cur: closes the cursor. Yaad rakho: with conn does NOT close the connection — call conn.close() when you are done.''',
  analogy: 'The connection is a phone call to the database, the cursor is the conversation on that call, execute() is you asking a question, fetchall() is writing down the answer, and commit() is saying "yes, confirm my order" — hang up without confirming and the order is cancelled.',
  whyImportant: 'Backend APIs, data pipelines and AI apps all need to read and write a real database from Python. Doing it with parameterised queries and proper commits is the difference between a safe app and one that leaks or loses customer data.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'Connect, create a table, insert with %s placeholders, commit and read rows back.',
      code: r'''# pip install psycopg2-binary
import os  # environment variables parhne ke liye
import psycopg2  # PostgreSQL driver

# Connection details env se lo - password code mein mat likho
DSN = os.environ.get("DATABASE_URL", "dbname=school user=postgres password=postgres host=localhost")

# Connection kholo (phone call shuru)
conn = psycopg2.connect(DSN)
# with conn: block kamyab ho to commit, error aaye to rollback
with conn:
    # Cursor ko bhi with mein kholo - khud band ho jayega
    with conn.cursor() as cur:
        # Table banao agar pehle se nahi hai
        cur.execute("CREATE TABLE IF NOT EXISTS students (id SERIAL PRIMARY KEY, name TEXT, marks INT)")
        # Values alag tuple mein do - %s placeholders (safe)
        cur.execute("INSERT INTO students (name, marks) VALUES (%s, %s)", ("Ali", 78))
        # Pass students parho
        cur.execute("SELECT name, marks FROM students WHERE marks >= %s", (50,))
        # fetchall() list of tuples deta hai
        for name, marks in cur.fetchall():
            print(name, marks)  # e.g. Ali 78
# with conn connection band nahi karta - khud close karo
conn.close()''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Saving shop orders',
      description: 'A reusable function that inserts many orders safely and returns the new order id.',
      code: r'''# pip install psycopg2-binary
import os  # DATABASE_URL env variable ke liye
import psycopg2  # PostgreSQL driver

# Ek connection poore script ke liye
conn = psycopg2.connect(os.environ["DATABASE_URL"])

# Order save karne ka function
def save_order(customer: str, items: list[tuple[str, int, float]]) -> int:
    # with conn: sab kuch ek transaction - ya sab save, ya kuch nahi
    with conn, conn.cursor() as cur:
        # RETURNING id se naya order id wapas milta hai
        cur.execute("INSERT INTO orders (customer) VALUES (%s) RETURNING id", (customer,))
        # fetchone() ek tuple deta hai, [0] se id nikalo
        order_id = cur.fetchone()[0]
        # executemany: har item ke liye ek INSERT
        cur.executemany(
            "INSERT INTO order_items (order_id, product, qty, price) VALUES (%s, %s, %s, %s)",  # 4 placeholders
            [(order_id, p, q, pr) for p, q, pr in items],  # har item ka tuple
        )  # executemany khatam
    # Block khatam = commit ho gaya
    return order_id

# Function call karo - ek order, do items
new_id = save_order("Sara", [("Chai Cup", 2, 350.0), ("Lawn Suit", 1, 4500.0)])
# Naya order number print karo
print("Saved order", new_id)
# Kaam khatam, connection band
conn.close()''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Building SQL with f-strings (SQL injection)',
      wrongCode: r'''email = input("Email: ")
cur.execute(f"SELECT * FROM users WHERE email = '{email}'")
# input: ' OR '1'='1  -> returns ALL users!''',
      correctCode: r'''email = input("Email: ")
cur.execute("SELECT * FROM users WHERE email = %s", (email,))''',
      explanation: 'Putting user input directly into the SQL text lets attackers change your query. With %s placeholders psycopg2 sends the value safely escaped, so it is always treated as data, never as SQL.',
    ),
    CommonMistake(
      title: 'Forgetting to commit',
      wrongCode: r'''conn = psycopg2.connect(DSN)
cur = conn.cursor()
cur.execute("INSERT INTO students (name) VALUES (%s)", ("Hina",))
conn.close()   # insert is lost!''',
      correctCode: r'''conn = psycopg2.connect(DSN)
with conn, conn.cursor() as cur:
    cur.execute("INSERT INTO students (name) VALUES (%s)", ("Hina",))
conn.close()   # committed by the with block''',
      explanation: 'psycopg2 opens a transaction automatically, and closing without commit() rolls it back. Call conn.commit() or use with conn: which commits on success.',
    ),
    CommonMistake(
      title: 'Passing a single value without a tuple comma',
      wrongCode:
          r'''cur.execute("SELECT * FROM students WHERE name = %s", ("Ali"))
# ("Ali") is just a string -> TypeError''',
      correctCode:
          r'''cur.execute("SELECT * FROM students WHERE name = %s", ("Ali",))
# the trailing comma makes it a 1-item tuple''',
      explanation: 'Brackets alone do not make a tuple in Python — the comma does. psycopg2 needs a sequence of parameters, so write ("Ali",) or ["Ali"].',
    ),
  ],
  summary: [
    'connect() → cursor() → execute() → fetchone()/fetchall() → commit().',
    'Always use %s placeholders with a tuple of params — never f-strings.',
    'with conn: commits on success and rolls back on error, but does not close.',
    'fetchone() returns one tuple; fetchall() returns a list of tuples.',
  ],
  quiz: [
    QuizModel(
      question: 'Why should you use %s placeholders instead of f-strings when passing values to cur.execute()?',
      options: [
        'Placeholders make the query run on the GPU',
        'f-strings do not work in Python 3',
        'Placeholders let psycopg2 escape values safely and prevent SQL injection',
        'Placeholders automatically commit the transaction',
      ],
      correctAnswerIndex: 2,
      hint: 'Think about what a hacker could type into a login form.',
      explanation: 'With placeholders the values are sent separately and escaped, so user input can never change the SQL. f-strings work fine in Python, which is exactly why they are dangerous here — they paste raw input into the query.',
    ),
    QuizModel(
      question: 'You run an INSERT with psycopg2 and then close the connection, but the row is missing. What did you most likely forget?',
      options: [
        'conn.commit()',
        'cur.fetchall()',
        'import os',
        'cur.rollback()',
      ],
      correctAnswerIndex: 0,
      hint: 'Changes live inside a transaction until you confirm them.',
      explanation: 'psycopg2 starts a transaction for you, and without commit() the changes are rolled back on close. fetchall() only reads results — it does not save anything.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this code print?',
      code: r'''city = ("Lahore")
params = ("Lahore",)
print(type(city).__name__, type(params).__name__)''',
      options: ['tuple tuple', 'str str', 'tuple str', 'str tuple'],
      correctAnswerIndex: 3,
      hint: 'In Python, which character really creates a tuple?',
      explanation: 'Brackets around a single value are just grouping, so city is a str; the trailing comma makes params a tuple. That is why execute(sql, ("Lahore",)) works and execute(sql, ("Lahore")) does not.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'This list is what cur.fetchall() returned. What does the code print?',
      code: r'''rows = [(1, "Ali", 78), (2, "Sara", 91), (3, "Bilal", 45)]

passed = [name for _id, name, marks in rows if marks >= 50]
print(len(rows), passed)''',
      options: [
        "3 ['Ali', 'Sara']",
        "2 ['Ali', 'Sara']",
        "3 ['Sara']",
        "3 [(1, 'Ali', 78), (2, 'Sara', 91)]",
      ],
      correctAnswerIndex: 0,
      hint: 'len() counts all rows; the list comprehension keeps only names that passed.',
      explanation: 'rows still has 3 tuples, and unpacking each tuple keeps only the names with marks >= 50: Ali and Sara. The comprehension returns name, not the whole tuple, so the last option is wrong.',
    ),
  ],
);

const TopicModel _p3t6 = TopicModel(
  id: 'p3_t6',
  title: 'SQLAlchemy ORM',
  estimatedMinutes: 30,
  content: '''An ORM (Object-Relational Mapper) lets you work with database rows as normal Python objects. SQLAlchemy is the most popular Python ORM, and version 2.0 has a clean, typed style.

The building blocks:
• Engine — create_engine("postgresql+psycopg2://user:pass@localhost/shop") knows how to connect (use "sqlite:///shop.db" for a quick local file)
• Base — class Base(DeclarativeBase): pass is the parent of all your models
• Model — a class with __tablename__ and typed columns: id: Mapped[int] = mapped_column(primary_key=True)
• Session — with Session(engine) as session: is your unit of work; add() objects, then commit()
• Queries — select(Student).where(Student.marks >= 50), run with session.scalars(stmt)

Base.metadata.create_all(engine) creates the tables from your classes. Relationships between tables use ForeignKey plus relationship(), so customer.orders gives you a Python list of Order objects.

Samjho aise: with psycopg2 you write SQL strings; with SQLAlchemy you write Python, and it generates safe, parameterised SQL for you. Under the hood it is still SQL — so your SQL knowledge stays useful.''',
  analogy: 'An ORM is like a translator at a business meeting. You speak Python ("give me all students with marks above 80"), the translator speaks SQL to the database, and hands the answer back to you as Python objects you already understand.',
  whyImportant: 'Most Python web backends (FastAPI, Flask) use SQLAlchemy to manage their data. It removes repetitive SQL, prevents injection by default, works with PostgreSQL, MySQL and SQLite with the same code, and makes your models easy to test and reuse.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'Define a Student model, create the table, add rows and query them — runs locally with SQLite.',
      code: r'''# pip install sqlalchemy
from sqlalchemy import String, create_engine, select  # core tools
from sqlalchemy.orm import DeclarativeBase, Mapped, Session, mapped_column  # ORM tools

# Sab models ka parent class
class Base(DeclarativeBase):
    pass  # kuch extra nahi chahiye

# Student model = students table
class Student(Base):
    __tablename__ = "students"  # table ka naam
    id: Mapped[int] = mapped_column(primary_key=True)  # auto id
    name: Mapped[str] = mapped_column(String(50))  # naam, max 50 chars
    marks: Mapped[int]  # simple int column

# Engine: SQLite memory DB (PostgreSQL ke liye URL badal do)
engine = create_engine("sqlite:///:memory:")
# Classes se tables banao
Base.metadata.create_all(engine)

# Session = ek kaam ki unit
with Session(engine) as session:
    # Teen students objects add karo
    session.add_all([Student(name="Ali", marks=78), Student(name="Sara", marks=91), Student(name="Bilal", marks=45)])
    # Database mein save karo
    session.commit()
    # select() se query banao: 50+ marks, zyada marks pehle
    stmt = select(Student).where(Student.marks >= 50).order_by(Student.marks.desc())
    # scalars() Student objects deta hai
    for s in session.scalars(stmt):
        print(s.name, s.marks)  # Sara 91, phir Ali 78''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Customers and orders',
      description: 'A one-to-many relationship: each customer has many orders, linked by a foreign key.',
      code: r'''# pip install sqlalchemy
from sqlalchemy import ForeignKey, create_engine, func, select  # core tools
from sqlalchemy.orm import DeclarativeBase, Mapped, Session, mapped_column, relationship  # ORM

# Base class
class Base(DeclarativeBase):
    pass  # sab models iske bachay hain

# Customer: ek customer ke kai orders
class Customer(Base):
    __tablename__ = "customers"  # table naam
    id: Mapped[int] = mapped_column(primary_key=True)  # primary key
    name: Mapped[str]  # customer ka naam
    orders: Mapped[list["Order"]] = relationship(back_populates="customer")  # customer.orders list

# Order: har order ek customer ka
class Order(Base):
    __tablename__ = "orders"  # table naam
    id: Mapped[int] = mapped_column(primary_key=True)  # order number
    amount: Mapped[float]  # bill amount
    customer_id: Mapped[int] = mapped_column(ForeignKey("customers.id"))  # foreign key
    customer: Mapped[Customer] = relationship(back_populates="orders")  # order.customer

# File DB - production mein "postgresql+psycopg2://user:pass@localhost/shop"
engine = create_engine("sqlite:///shop.db")
# Tables banao (agar nahi hain)
Base.metadata.create_all(engine)

# Session kholo
with Session(engine) as session:
    # Customer ke saath orders bhi ban jayenge (relationship ki wajah se)
    sara = Customer(name="Sara", orders=[Order(amount=2500), Order(amount=4000)])
    # Session mein daalo aur save karo
    session.add(sara)
    # Commit = database mein likh do
    session.commit()
    # Har customer ka total: JOIN + GROUP BY, Python mein likha hua
    stmt = select(Customer.name, func.sum(Order.amount)).join(Customer.orders).group_by(Customer.name)
    # execute() rows deta hai (tuples jaise)
    for name, total in session.execute(stmt):
        print(name, total)  # Sara 6500.0''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Forgetting session.commit()',
      wrongCode: r'''with Session(engine) as session:
    session.add(Student(name="Hina", marks=88))
# block ends -> nothing was saved''',
      correctCode: r'''with Session(engine) as session:
    session.add(Student(name="Hina", marks=88))
    session.commit()  # now it is saved''',
      explanation: 'add() only stages the object in the session. Closing the session without commit() rolls everything back, just like psycopg2.',
    ),
    CommonMistake(
      title: 'Using Python "and" instead of SQL conditions',
      wrongCode: r'''stmt = select(Student).where(Student.marks > 50 and Student.name == "Ali")
# TypeError: Boolean value of this clause is not defined''',
      correctCode: r'''stmt = select(Student).where(Student.marks > 50, Student.name == "Ali")
# or: .where(and_(Student.marks > 50, Student.name == "Ali"))''',
      explanation: 'Python\'s and keyword tries to turn the first condition into True/False, which SQLAlchemy refuses (and in some edge cases a condition is silently dropped). Pass several conditions to where() (they are combined with AND) or use and_() / or_() from sqlalchemy.',
    ),
    CommonMistake(
      title: 'Using session.execute() when you want objects',
      wrongCode: r'''for s in session.execute(select(Student)):
    print(s.name)   # AttributeError: Row has no attribute "name"''',
      correctCode: r'''for s in session.scalars(select(Student)):
    print(s.name)   # s is a Student object''',
      explanation: 'session.execute() returns Row tuples, so each row holds a Student at row[0]. session.scalars() unwraps the first column and gives you the Student objects directly.',
    ),
  ],
  summary: [
    'An ORM maps tables to Python classes and rows to objects.',
    'SQLAlchemy 2.0: DeclarativeBase, Mapped[...] and mapped_column() define models.',
    'Use Session to add() and commit(); queries are built with select().where().',
    'session.scalars() returns objects; session.execute() returns rows.',
    'ForeignKey + relationship() connect tables like customers and orders.',
  ],
  quiz: [
    QuizModel(
      question: 'What is the main job of an ORM like SQLAlchemy?',
      options: [
        'To replace the database server completely',
        'To map database tables and rows to Python classes and objects',
        'To make Python code run faster than C',
        'To draw charts from SQL data',
      ],
      correctAnswerIndex: 1,
      hint: 'O-R-M: Object-Relational Mapping.',
      explanation: 'An ORM translates between Python objects and relational tables, generating the SQL for you. It still needs a real database server like PostgreSQL — it does not replace it.',
    ),
    QuizModel(
      question:
          'In SQLAlchemy 2.0, what does Base.metadata.create_all(engine) do?',
      options: [
        'Deletes all existing tables',
        'Inserts sample rows into every table',
        'Creates the tables defined by your model classes if they do not exist',
        'Opens a new Session',
      ],
      correctAnswerIndex: 2,
      hint: 'metadata holds the description of all your tables.',
      explanation: 'create_all() reads every model attached to Base and issues CREATE TABLE for tables that are missing. It does not insert data or open sessions, and it never drops existing tables.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'Assume Student is defined as in Example 1 and the table is empty. What does this print?',
      code: r'''with Session(engine) as session:
    session.add_all([
        Student(name="Ali", marks=78),
        Student(name="Sara", marks=91),
        Student(name="Bilal", marks=45),
        Student(name="Hina", marks=50),
    ])
    session.commit()
    stmt = select(Student).where(Student.marks >= 50)
    passed = session.scalars(stmt).all()
    print(len(passed))''',
      options: ['2', '4', '3', '1'],
      correctAnswerIndex: 2,
      hint: '>= includes the boundary value.',
      explanation: 'Ali (78), Sara (91) and Hina (50) all satisfy marks >= 50, so 3 Student objects are returned. Hina is easy to miss — 50 >= 50 is True.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'Same students (Ali 78, Sara 91, Bilal 45, Hina 50). What does this print?',
      code: r'''with Session(engine) as session:
    stmt = (
        select(Student.name)
        .order_by(Student.marks.desc())
        .limit(2)
    )
    print(session.scalars(stmt).all())''',
      options: [
        "['Ali', 'Sara']",
        "['Sara', 'Ali']",
        "['Bilal', 'Hina']",
        "['Sara']",
      ],
      correctAnswerIndex: 1,
      hint: 'Sort by marks from high to low, then keep two names.',
      explanation: 'Sorted descending the marks are 91 (Sara), 78 (Ali), 50, 45, and limit(2) keeps Sara and Ali. Selecting Student.name means scalars() returns plain strings, not Student objects.',
    ),
  ],
);

const TopicModel _p3t7 = TopicModel(
  id: 'p3_t7',
  title: 'Database Design Basics',
  estimatedMinutes: 25,
  content: '''Good database design means deciding which tables you need, what columns they hold and how they connect — before writing any code. A clean design keeps data correct and queries simple.

Key ideas:
• Primary key (PK) — a column that uniquely identifies each row, e.g. id SERIAL PRIMARY KEY (or GENERATED ALWAYS AS IDENTITY)
• Foreign key (FK) — a column that points to a PK in another table, e.g. orders.customer_id REFERENCES customers(id)
• Constraints — NOT NULL, UNIQUE, CHECK (price > 0) and DEFAULT protect your data from bad values
• Index — CREATE INDEX speeds up searches on columns you filter or join on a lot

Relationships come in three shapes:
1. One-to-one — a user and their profile
2. One-to-many — one customer has many orders (FK on the "many" side)
3. Many-to-many — students and courses; needs a junction table like enrollments(student_id, course_id)

Normalization in simple words: store each fact in ONE place. Don't repeat the customer's address in every order row — keep it in customers and link with a foreign key. Then an address change is one UPDATE, not a hundred.''',
  analogy: 'Designing a database is like organising a school office. Every student gets a unique roll number (primary key); the fee register writes the roll number instead of copying the full name and address (foreign key); and the "who studies which subject" sheet just pairs roll numbers with subject codes (junction table).',
  whyImportant: 'A bad design causes duplicate data, contradictions (two different addresses for the same customer) and slow, complicated queries that are painful to fix later. Interviewers love asking you to design a schema, and every backend or AI app you build starts with this step.',
  examples: [
    CodeExample(
      title: 'Example 1: Basic',
      description: 'A one-to-many design: customers and their orders with primary keys, foreign keys and constraints.',
      code: r'''-- Customers: har customer sirf ek dafa store hota hai
CREATE TABLE customers (
    id    SERIAL PRIMARY KEY,         -- PK: auto-increment unique id
    name  TEXT NOT NULL,              -- naam zaroori hai
    email TEXT UNIQUE NOT NULL,       -- email repeat nahi ho sakti
    city  TEXT                        -- address info sirf yahan
);                                    -- customers table ready

-- Orders: har order ek customer ka (one-to-many)
CREATE TABLE orders (
    id          SERIAL PRIMARY KEY,                        -- order ka PK
    customer_id INTEGER NOT NULL REFERENCES customers(id), -- FK: customer ko point karta hai
    amount      NUMERIC(10, 2) CHECK (amount > 0),         -- amount zero se zyada
    status      TEXT DEFAULT 'pending',                    -- naya order pending
    created_at  TIMESTAMP DEFAULT now()                    -- kab bana
);                                                         -- orders table ready

-- customer_id par aksar search hoga - index banao
CREATE INDEX idx_orders_customer ON orders(customer_id);''',
    ),
    CodeExample(
      title: 'Example 2: Real-world — Student course enrollment',
      description: 'A many-to-many design with a junction table, then a query that uses it.',
      code: r'''-- Students table
CREATE TABLE students (id SERIAL PRIMARY KEY, name TEXT NOT NULL);
-- Courses table
CREATE TABLE courses (id SERIAL PRIMARY KEY, title TEXT UNIQUE NOT NULL);

-- Junction table: kaun sa student kaun se course mein (many-to-many)
CREATE TABLE enrollments (
    student_id INTEGER REFERENCES students(id) ON DELETE CASCADE, -- student hata to enrollment bhi
    course_id  INTEGER REFERENCES courses(id)  ON DELETE CASCADE, -- course hata to enrollment bhi
    enrolled_on DATE DEFAULT CURRENT_DATE,                        -- kab join kiya
    PRIMARY KEY (student_id, course_id)                           -- ek course mein ek dafa hi
);                                                                -- junction table ready

-- Har course mein kitne students hain
SELECT c.title, COUNT(e.student_id) AS total_students  -- title aur ginti
FROM courses c                                         -- saare courses
LEFT JOIN enrollments e ON e.course_id = c.id          -- enrollments optional
GROUP BY c.title                                       -- course wise group
ORDER BY total_students DESC;                          -- popular course pehle''',
    ),
  ],
  mistakes: [
    CommonMistake(
      title: 'Repeating the same data in every row',
      wrongCode: r'''CREATE TABLE orders (
    id INTEGER PRIMARY KEY,
    customer_name TEXT,
    customer_email TEXT,
    customer_city TEXT,
    amount NUMERIC
);  -- customer info copied into every order''',
      correctCode: r'''CREATE TABLE orders (
    id INTEGER PRIMARY KEY,
    customer_id INTEGER REFERENCES customers(id),
    amount NUMERIC
);  -- customer info lives once, in customers''',
      explanation: 'Copying customer details into each order means one change must be made in many rows, and they will drift apart. Store each fact once and link with a foreign key.',
    ),
    CommonMistake(
      title: 'Storing many values in one column',
      wrongCode: r'''-- students(id, name, courses)
-- (1, 'Ali', 'Python, SQL, AI')''',
      correctCode: r'''-- enrollments(student_id, course_id)
-- (1, 1), (1, 2), (1, 3)''',
      explanation: 'A comma-separated list cannot be joined, indexed or counted easily ("how many students take SQL?" becomes a messy LIKE search). Use a separate junction table with one row per pair.',
    ),
    CommonMistake(
      title: 'No primary key on a table',
      wrongCode: r'''CREATE TABLE products (
    name TEXT,
    price NUMERIC
);  -- two identical rows can never be told apart''',
      correctCode: r'''CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    price NUMERIC CHECK (price >= 0)
);''',
      explanation: 'Without a primary key you cannot reliably update, delete or reference one specific row, and ORMs like SQLAlchemy require one. Give every table a PK.',
    ),
  ],
  summary: [
    'Every table needs a primary key that uniquely identifies each row.',
    'Foreign keys link tables; the FK lives on the "many" side of one-to-many.',
    'Many-to-many relationships need a junction table.',
    'Constraints (NOT NULL, UNIQUE, CHECK) keep bad data out.',
    'Normalize: store each fact once, link instead of copying.',
  ],
  quiz: [
    QuizModel(
      question: 'Students can take many courses and each course has many students. How should you model this?',
      options: [
        'Put a comma-separated list of courses in the students table',
        'Add a course_id column to students',
        'Add a student_id column to courses',
        'Create a junction table enrollments(student_id, course_id)',
      ],
      correctAnswerIndex: 3,
      hint: 'Neither side can hold a single foreign key for this relationship.',
      explanation: 'A many-to-many relationship needs a junction table with one row per student-course pair. A single course_id column in students would only allow one course per student.',
    ),
    QuizModel(
      question: 'What is a foreign key?',
      options: [
        'A column that points to the primary key of another table',
        'A password used to open the database',
        'A column that must contain text in another language',
        'An index that makes every query faster',
      ],
      correctAnswerIndex: 0,
      hint: 'It is how orders know which customer they belong to.',
      explanation: 'A foreign key references a primary key in another table, such as orders.customer_id → customers.id, and the database refuses values that do not exist there. It is not an index, although you often add one on it.',
    ),
    QuizModel(
      type: QuizType.practical,
      question:
          'Each INSERT runs separately. How many rows are in users at the end?',
      code: r'''CREATE TABLE users (
    id    INTEGER PRIMARY KEY,
    email TEXT UNIQUE NOT NULL
);

INSERT INTO users VALUES (1, 'ali@mail.com');
INSERT INTO users VALUES (2, 'sara@mail.com');
INSERT INTO users VALUES (3, 'ali@mail.com');
INSERT INTO users VALUES (4, NULL);

SELECT COUNT(*) FROM users;''',
      options: ['4', '3', '2', '1'],
      correctAnswerIndex: 2,
      hint: 'Two of the inserts break a constraint.',
      explanation: 'Row 3 repeats an existing email (UNIQUE fails) and row 4 has a NULL email (NOT NULL fails), so both are rejected and only 2 rows remain. 3 would be right only if NULL were allowed.',
    ),
    QuizModel(
      type: QuizType.practical,
      question: 'What does this query return?',
      code: r'''-- courses:     (1, 'Python'), (2, 'SQL'), (3, 'AI')
-- enrollments: (student_id, course_id)
--   (1, 1), (1, 2), (2, 1), (3, 1), (3, 3)

SELECT c.title, COUNT(*) AS total
FROM enrollments e
JOIN courses c ON c.id = e.course_id
GROUP BY c.title
ORDER BY total DESC
LIMIT 1;''',
      options: ['SQL 2', 'AI 1', 'Python 5', 'Python 3'],
      correctAnswerIndex: 3,
      hint: 'Count how many enrollment rows have course_id 1.',
      explanation: 'Course 1 (Python) appears 3 times in enrollments, SQL and AI once each, so the top row is Python 3. "Python 5" counts every enrollment, ignoring the GROUP BY.',
    ),
  ],
);

const PhaseModel phase3 = PhaseModel(
  id: 3,
  title: 'SQL & Databases',
  description: 'Store, query and design data with SQL, PostgreSQL, psycopg2 and SQLAlchemy.',
  icon: Icons.storage_rounded,
  topics: [_p3t1, _p3t2, _p3t3, _p3t4, _p3t5, _p3t6, _p3t7],
);
