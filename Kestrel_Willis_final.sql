--1
SELECT 
    description, 
    course_no, 
    TO_CHAR(cost, '$9,999') AS cost
FROM 
    course
WHERE 
    cost < (SELECT AVG(cost) FROM course)
ORDER BY 
    cost DESC;
--2
SELECT DISTINCT
    c.course_no, 
    c.description, 
    c.cost, 
    s.start_date_time
FROM 
    course c
JOIN 
    section s ON c.course_no = s.course_no
ORDER BY 
    c.course_no ASC, 
    c.description ASC;
--3
SELECT 
    z.zip, 
    COUNT(i.instructor_id) AS instructor_count
FROM 
    zipcode z
JOIN 
    instructor i ON z.zip = i.zip
GROUP BY 
    z.zip
ORDER BY 
    instructor_count DESC, 
    z.zip ASC;
--4
SELECT 
    s.student_id, 
    s.first_name, 
    s.last_name, 
    s.street_address, 
    z.state, 
    s.zip
FROM 
    student s
JOIN 
    zipcode z ON s.zip = z.zip
WHERE 
    UPPER(z.city) = 'BROOKLYN'
ORDER BY 
    s.last_name ASC, 
    s.first_name ASC;
--5
SELECT 
    i.first_name, 
    i.last_name, 
    COUNT(s.section_id) AS sections_taught
FROM 
    instructor i
JOIN 
    section s ON i.instructor_id = s.instructor_id
GROUP BY 
    i.instructor_id, 
    i.first_name, 
    i.last_name
ORDER BY 
    sections_taught DESC;
--6
SELECT 
    first_name, 
    last_name, 
    street_address, 
    zip
FROM 
    student
WHERE 
    zip = (
        SELECT zip 
        FROM instructor 
        WHERE first_name = 'Tom' AND last_name = 'Wojick'
    );
--7
SELECT 
    student_id, 
    salutation, 
    first_name, 
    last_name
FROM 
    student
WHERE 
    registration_date < (
        SELECT registration_date 
        FROM student 
        WHERE first_name = 'Vera' AND last_name = 'Wetcel'
    );
--8
SELECT 
    student_id
FROM 
    student
WHERE 
    student_id NOT IN (
        SELECT DISTINCT student_id 
        FROM enrollment 
        WHERE student_id IS NOT NULL
    );
--9
CREATE OR REPLACE VIEW all_people_view AS
SELECT 
    salutation, 
    first_name || ' ' || last_name AS full_name, 
    street_address, 
    zip, 
    phone
FROM 
    student

UNION ALL

SELECT 
    salutation, 
    first_name || ' ' || last_name AS full_name, 
    street_address, 
    zip, 
    phone
FROM 
    instructor;
--10
SELECT 
    s.first_name, 
    s.last_name, 
    s.student_id
FROM 
    student s
JOIN 
    grade g ON s.student_id = g.student_id
WHERE 
    g.numeric_grade = (SELECT MAX(numeric_grade) FROM grade);
--11
SELECT 
    c.course_no, 
    c.description, 
    COUNT(s.section_id) AS number_of_sections
FROM 
    course c
JOIN 
    section s ON c.course_no = s.course_no
GROUP BY 
    c.course_no, 
    c.description
HAVING 
    COUNT(s.section_id) > 5;
--12
SELECT 
    c.course_no, 
    c.description, 
    c.cost, 
    p.course_no AS prereq_course_no, 
    p.description AS prereq_description
FROM 
    course c
LEFT JOIN 
    course p ON c.prerequisite = p.course_no;
--13
SELECT 
    c.course_no, 
    c.description, 
    COUNT(s.section_id) AS number_of_sections
FROM 
    course c
JOIN 
    section s ON c.course_no = s.course_no
GROUP BY 
    c.course_no, 
    c.description
HAVING 
    COUNT(s.section_id) = (
        SELECT MAX(COUNT(section_id)) 
        FROM section 
        GROUP BY course_no
    );

--14
SELECT 
    c.course_no, 
    c.description, 
    s.start_date_time, 
    s.capacity, 
    COUNT(e.student_id) AS current_enrollment
FROM 
    course c
JOIN 
    section s ON c.course_no = s.course_no
JOIN 
    enrollment e ON s.section_id = e.section_id
GROUP BY 
    c.course_no, 
    c.description, 
    s.start_date_time, 
    s.capacity
HAVING 
    COUNT(e.student_id) > s.capacity;