-- CREATE DATABASE elearning_db;
CREATE SCHEMA IF NOT EXISTS elearning;
SET search_path TO elearning;
-- GENERATED ALWAYS AS IDENTITY is used to auto-increment primary keys.
-- Constraint: NOT NULL applied to ensure critical data is entered 
CREATE TABLE IF NOT EXISTS users (
    user_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL
);

-- Constraint (CHECK 1): Measured value cannot be negative.
-- Computed Column: 'discounted_price' automatically generated using GENERATED ALWAYS AS.
CREATE TABLE IF NOT EXISTS course (
    course_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title VARCHAR(100) NOT NULL,
    description TEXT,
    instructor_id INT REFERENCES users(user_id) ON DELETE SET NULL,
    price_usd DECIMAL(10,2) NOT NULL CHECK (price_usd >= 0),
    discounted_price DECIMAL(10,2) GENERATED ALWAYS AS (price_usd * 0.90) STORED,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL
);

-- Constraint: Composite UNIQUE constraint prevents identical sequence orders within the same course.
CREATE TABLE IF NOT EXISTS module (
    module_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    course_id INT REFERENCES course(course_id) ON DELETE CASCADE,
    title VARCHAR(100) NOT NULL,
    sequence_order INT NOT NULL,
    UNIQUE (course_id, sequence_order)
);

CREATE TABLE IF NOT EXISTS assessment (
    assessment_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    module_id INT REFERENCES module(module_id) ON DELETE CASCADE,
    title VARCHAR(100) NOT NULL,
    max_score DECIMAL(5,2) NOT NULL
);

-- Default Value: 'status' defaults to active, and progress_percent defaults to 0.00.
CREATE TABLE IF NOT EXISTS enrollment (
    enrollment_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id INT REFERENCES users(user_id) ON DELETE CASCADE,
    course_id INT REFERENCES course(course_id) ON DELETE CASCADE,
    status VARCHAR(20) DEFAULT 'active' NOT NULL,
    progress_percent DECIMAL(5,2) DEFAULT 0.00
);

CREATE TABLE IF NOT EXISTS assessment_result (
    result_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    assessment_id INT REFERENCES assessment(assessment_id) ON DELETE CASCADE,
    user_id INT REFERENCES users(user_id) ON DELETE CASCADE,
    score DECIMAL(5,2) NOT NULL,
    attempt_date TIMESTAMP NOT NULL CHECK (attempt_date >= '2026-01-01 00:00:00')
);

CREATE TABLE IF NOT EXISTS certification (
    certification_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id INT REFERENCES users(user_id) ON DELETE CASCADE,
    course_id INT REFERENCES course(course_id) ON DELETE CASCADE,
    issue_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    certificate_url VARCHAR(255) UNIQUE NOT NULL
);

-- Constraint (CHECK 3): Value restricted to specific options (mimics ENUM behavior).
CREATE TABLE IF NOT EXISTS activity_log (
    log_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id INT REFERENCES users(user_id) ON DELETE CASCADE,
    action VARCHAR(100) NOT NULL CHECK (action IN ('login', 'logout', 'view_course', 'complete_assessment')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL
);

-- 1. ADD COLUMN

ALTER TABLE users ADD COLUMN phone_number VARCHAR(20);

-- 2. ALTER COLUMN

ALTER TABLE enrollment ALTER COLUMN status TYPE VARCHAR(50);

-- 3. ADD CONSTRAINT (CHECK 4)

ALTER TABLE enrollment ADD CONSTRAINT chk_progress_percent CHECK (progress_percent >= 0 AND progress_percent <= 100);

-- 4. DROP COLUMN

ALTER TABLE module ADD COLUMN temporary_notes TEXT; -- Setup column
ALTER TABLE module DROP COLUMN temporary_notes;     -- Drop column

-- 5. SET DEFAULT

ALTER TABLE assessment ALTER COLUMN max_score SET DEFAULT 100.00;

-- TRUNCATE used correctly before inserts with CASCADE to respect foreign key integrity


TRUNCATE TABLE users, course, module, assessment, enrollment, assessment_result, certification, activity_log RESTART IDENTITY CASCADE;

INSERT INTO users (first_name, last_name, email, phone_number) VALUES
('Emily', 'Chen', 'emily.chen@example.com', '+1-555-0101'),
('Marcus', 'Johnson', 'marcus.j@example.com', '+1-555-0102'),
('Sophia', 'Martinez', 'smartinez@example.com', '+1-555-0103');

INSERT INTO course (title, description, instructor_id, price_usd) VALUES
('Introduction to Data Science', 'Learn Python, Pandas, and Machine Learning basics.',
    (SELECT user_id FROM users WHERE email = 'emily.chen@example.com'), 99.99),
('Advanced SQL Mastery', 'Complex queries, window functions, and optimization.',
    (SELECT user_id FROM users WHERE email = 'marcus.j@example.com'), 149.50),
('Digital Marketing Fundamentals', 'SEO, SEM, and modern social media strategies.',
    (SELECT user_id FROM users WHERE email = 'smartinez@example.com'), 49.00);

INSERT INTO module (course_id, title, sequence_order) VALUES
((SELECT course_id FROM course WHERE title = 'Introduction to Data Science'), 'Python Basics', 1),
((SELECT course_id FROM course WHERE title = 'Introduction to Data Science'), 'Pandas Dataframes', 2),
((SELECT course_id FROM course WHERE title = 'Advanced SQL Mastery'), 'Window Functions', 1);

INSERT INTO assessment (module_id, title, max_score) VALUES
((SELECT module_id FROM module WHERE title = 'Python Basics'), 'Python Syntax Quiz', 50.00),
((SELECT module_id FROM module WHERE title = 'Pandas Dataframes'), 'Data Cleaning Project', 100.00),
((SELECT module_id FROM module WHERE title = 'Window Functions'), 'Ranking and Partitions Test', 100.00);

INSERT INTO enrollment (user_id, course_id, status, progress_percent) VALUES
((SELECT user_id FROM users WHERE email = 'marcus.j@example.com'), (SELECT course_id FROM course WHERE title = 'Introduction to Data Science'), 'active', 45.50),
((SELECT user_id FROM users WHERE email = 'smartinez@example.com'), (SELECT course_id FROM course WHERE title = 'Advanced SQL Mastery'), 'completed', 100.00),
((SELECT user_id FROM users WHERE email = 'emily.chen@example.com'), (SELECT course_id FROM course WHERE title = 'Digital Marketing Fundamentals'), 'active', 10.00);

INSERT INTO assessment_result (assessment_id, user_id, score, attempt_date) VALUES
((SELECT assessment_id FROM assessment WHERE title = 'Python Syntax Quiz'), (SELECT user_id FROM users WHERE email = 'marcus.j@example.com'), 45.00, '2026-02-15 10:30:00'),
((SELECT assessment_id FROM assessment WHERE title = 'Window Functions'), (SELECT user_id FROM users WHERE email = 'smartinez@example.com'), 98.50, '2026-03-01 14:00:00'),
((SELECT assessment_id FROM assessment WHERE title = 'Python Syntax Quiz'), (SELECT user_id FROM users WHERE email = 'emily.chen@example.com'), 50.00, '2026-04-10 09:15:00');

INSERT INTO certification (user_id, course_id, issue_date, certificate_url) VALUES
((SELECT user_id FROM users WHERE email = 'smartinez@example.com'), (SELECT course_id FROM course WHERE title = 'Advanced SQL Mastery'), '2026-03-05 12:00:00', 'https://elearning.com/cert/sql-mastery-sophia'),
((SELECT user_id FROM users WHERE email = 'emily.chen@example.com'), (SELECT course_id FROM course WHERE title = 'Digital Marketing Fundamentals'), '2026-01-20 08:00:00', 'https://elearning.com/cert/dm-emily'),
((SELECT user_id FROM users WHERE email = 'marcus.j@example.com'), (SELECT course_id FROM course WHERE title = 'Introduction to Data Science'), '2026-04-12 16:30:00', 'https://elearning.com/cert/ds-marcus');

INSERT INTO activity_log (user_id, action, created_at) VALUES
((SELECT user_id FROM users WHERE email = 'marcus.j@example.com'), 'login', '2026-04-18 08:00:00'),
((SELECT user_id FROM users WHERE email = 'smartinez@example.com'), 'complete_assessment', '2026-03-01 15:00:00'),
((SELECT user_id FROM users WHERE email = 'emily.chen@example.com'), 'view_course', '2026-04-18 09:30:00');