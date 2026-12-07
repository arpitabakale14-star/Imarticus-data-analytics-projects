CREATE DATABASE Project1;
USE Project1;
SHOW TABLES;

SHOW COLUMNS FROM undergoes;

-- 1.Write a SQL query to identify the physicians who are the department heads
SELECT p.employeeid, p.name, p.position, d.name AS department_name
FROM physician p
JOIN department d 
    ON p.employeeid = d.head;
    
-- 2.Write a SQL query to locate the floor and block where room number 212 is located. 
SELECT blockfloor, blockcode
FROM room
WHERE roomnumber = 212;

-- 3.Write a SQL query to count the number of unavailable rooms. Return count as "Number of unavailable rooms".
SELECT COUNT(*) AS "Number of unavailable rooms"
FROM room
WHERE unavailable = "t";

-- 4.Write a SQL query to identify the physician and the department with which he or she is affiliated.
SELECT p.employeeid,
       p.name AS physician_name,
       d.departmentid,
       d.name AS department_name
FROM physician p
JOIN affiliated_with a 
    ON p.employeeid = a.physician
JOIN department d 
    ON a.department = d.departmentid;
    
-- 5.Write a SQL query to find those physicians who have received special training. 
SELECT DISTINCT p.employeeid,
       p.name,
       p.position
FROM physician p
JOIN trained_in t
    ON p.employeeid = t.physician;
    
-- 6.Write a SQL query to identify the patients and the number of physicians with whom they have scheduled appointments. 
SELECT p.ssn,
       p.name,
       COUNT(DISTINCT a.physician) AS number_of_physicians
FROM patient p
JOIN appointment a
    ON p.ssn = a.patient
GROUP BY p.ssn, p.name;

-- 7.Write a SQL query to count the number of unique patients who have been scheduled for examination room 'C'. 
SELECT COUNT(DISTINCT patient) AS number_of_unique_patients
FROM appointment
WHERE examinationroom = 'C';

-- 8.Write a SQL query to count the number of available rooms for each floor in each block. Sort the result-set on floor ID, ID of the block. 
SELECT blockfloor,
       blockcode,
       COUNT(*) AS available_rooms
FROM room
WHERE unavailable = 0
GROUP BY blockfloor, blockcode
ORDER BY blockfloor, blockcode;

-- 9.Create a view to display the name of the patients, their block, floor, and room number where they are admitted.
CREATE VIEW Patient_Room_Details_ AS
SELECT p.name AS patient_name,
       r.blockcode,
       r.blockfloor,
       r.roomnumber
FROM patient p
JOIN stay s
    ON p.ssn = s.patient
JOIN room r
    ON s.room = r.roomnumber;
SELECT * FROM Patient_Room_Details;

-- 10.Write a SQL query to find those patients who have undergone a procedure costing more than $5,000, as well as the name of the physician who has provided primary care, should be identified. 
SELECT DISTINCT p.name AS patient_name,
       ph.name AS primary_care_physician
FROM patient p
JOIN undergoes u
    ON p.ssn = u.patient
JOIN procedure_ pr
    ON u.procedure = pr.code
JOIN physician ph
    ON p.pcp = ph.employeeid
WHERE pr.cost > 5000;

-- 11.Write a SQL query to identify those patients whose primary care is provided by a physician who is not the head of any department. 
SELECT p.name AS patient_name,
       ph.name AS primary_care_physician
FROM patient p
JOIN physician ph
    ON p.pcp = ph.employeeid
WHERE ph.employeeid NOT IN 
	(
	SELECT head
	FROM department
	WHERE head IS NOT NULL
	);
    
-- 12.Retrieve the names of patients who have been prescribed at least one medication by a physician from the Psychiatry department using a subquery.
SELECT DISTINCT p.name
FROM patient p
WHERE p.ssn IN 
	(
	SELECT pr.patient
	FROM prescribes pr
	WHERE pr.physician IN 
		(
		SELECT a.physician
		FROM affiliated_with a
		JOIN department d
			ON a.department = d.departmentid
		WHERE d.name = 'Psychiatry'
        )
	);
    
-- SELECT DISTINCT p.name
-- FROM patient p
-- JOIN prescribes pr ON p.ssn = pr.patient
-- JOIN affiliated_with a ON pr.physician = physician
-- JOIN department d ON a.department = d.departmentid
-- WHERE d.name = 'Psychiatry';

    
-- 13.Create a trigger that prevents inserting a new appointment if the physician does not have a primary affiliation with a department.
DELIMITER $$
CREATE TRIGGER _check_primary_affiliation_
BEFORE INSERT ON appointment
FOR EACH ROW
BEGIN
    IF NOT EXISTS 
		(
        SELECT 1
        FROM affiliated_with
        WHERE physician = NEW.physician
          AND primaryaffiliation = 1
		) 
	THEN
	SIGNAL SQLSTATE '45000'
	SET MESSAGE_TEXT = 'Physician does not have a primary department affiliation';
    END IF;
END$$
DELIMITER ;

-- 14.Update the insurance ID of patients whose primary care physician (PCP) is 'John Dorian' to a new value '99999999'.
SET Sql_safe_updates=0;
UPDATE patient
SET insuranceid = '99999999'
WHERE pcp IN (
        SELECT employeeid
        FROM physician
        WHERE name = 'John Dorian'
);
SELECT *
fROM patient;

-- 15.	Retrieve each physician's name along with the number of appointments they have, and show the ranking of each physician based on the number of appointments in descending order.
SELECT p.name, COUNT(a.appointmentid) AS total_appointments, 
RANK() OVER (ORDER BY COUNT(a.appointmentid) DESC) AS ranking
FROM physician p
LEFT JOIN appointment a
ON p.employeeid=a.physician
GROUP BY p.employeeid, p.name;