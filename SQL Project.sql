Create Database Hospital_db;
use Hospital_db;

create table Patients(
patient_id Varchar(20) Primary key,
patient_name Varchar(100) not null,
age int,
gender varchar(10),
city varchar(50),
Patient_type varchar(20),
preferred_time_slot Varchar(20),
registration_date date
);

select * from patients;

create table Doctors (
doctor_id varchar(10) primary key,
doctor_name varchar(100) not null,
specialty varchar(50) Not null,
hire_date Date not null,
rating decimal(3,2),
employment_type Varchar(20),
is_active varchar(3)
);



CREATE TABLE rooms (
    room_id VARCHAR(10) PRIMARY KEY,
    room_type VARCHAR(30),
    floor INT,
    equipment_type VARCHAR(50),
    capacity INT,
    last_maintenance_date DATE,
    is_available VARCHAR(3)
);



CREATE TABLE appointments (
    appointment_id VARCHAR(20) PRIMARY KEY,
    patient_id VARCHAR(20),
    appointment_date DATE,
    doctor_id VARCHAR(10),
    service_type VARCHAR(30),
    priority VARCHAR(10),
    estimated_cost DECIMAL(10,2),
    booking_channel VARCHAR(20),

    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
);





CREATE TABLE treatments (
    treatment_id VARCHAR(20) PRIMARY KEY,
    appointment_id VARCHAR(20),
    doctor_id VARCHAR(10),
    room_id VARCHAR(10),
    actual_treatment_date DATE,
    status VARCHAR(20),
    treatment_attempt INT,
    treatment_duration_min INT,
    waiting_time_min INT,
    treatment_cost DECIMAL(10,2),

    FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id),
    FOREIGN KEY (room_id) REFERENCES rooms(room_id)
);


select * from patients;
select * from appointments;

#1. Management wants to identify patients who have booked multiple appointments. Which
-- table and columns are needed?

#This question is asking us to identify patients who have booked more than one appointment.
-- We have to group the appointments by patient_id and 
-- counted their appointments to find patients with multiple bookings

select patient_id,count(*) as no_of_appointments
from appointments
group by patient_id
having count(*) >1;

-- 2. Operations wants to identify appointments that required more than one treatment
-- attempt. Where is this information found?

-- This question is asking us to find appointments where treatment was attempted more than once.
-- We Have to use treatments table and filtered treatment_attempt greater than 1.

select appointment_id,  treatment_attempt from treatments
where treatment_attempt >1;

-- 3. Patient Services wants to compare General, Corporate, and Insurance patients based on
-- appointment activity. Which tables must be connected?

-- This question is asking us to compare General, Corporate, and Insurance patients based on their appointment activity.
-- So we have to connect patients and appointments using patient_id and counted appointments for each patient type

select p.patient_type,count(a.appointment_id)
from patients as p
join appointments as a
on p.patient_id = a.patient_id
group by p.Patient_type;

-- 4. Operations wants to compare service types based on treatment duration and waiting
-- time. Which tables are required?

-- This question is asking us to compare different service types based on treatment duration and waiting time.
-- We need to analyze the treatment details for each service and compare how long patients wait and how long the treatment takes.

select a.service_type,avg(t.treatment_duration_min) as treating_time,avg (t.waiting_time_min) as wating_time
from appointments as a
join treatments as t
on a.appointment_id = t.appointment_id
group by a.service_type;


-- 5. The team wants to identify which doctors handled treatments and examine their
-- recorded ratings. What information is needed?

-- This question is asking us to identify the doctors who handled treatments and analyze their recorded ratings.
-- We need to use the doctor and treatment information to understand doctor performance

select doctor_id,specialty,rating
from doctors;


-- 6. Operations wants to understand whether different room/equipment types are used for
-- different service types. Which tables and columns are required?

-- This question is asking us to understand which room or equipment types are used for different service types. 
-- We need to connect service, treatment, and room information to identify the relationship between them.

select distinct a.service_type,r.room_type,r.equipment_type
from appointments as a
join treatments as t
ON a.appointment_id = t.appointment_id
join rooms as r
on r.room_id = t.room_id;


-- 7. Management wants to compare treatment performance across cities. What information
-- must be connected?

-- This question is asking us to compare treatment performance across different cities. 
-- We need to analyze treatment-related information based on city and identify differences in performance between cities
select p.city,t.status,t.treatment_cost,t.treatment_duration_min
from treatments as t
join appointments as a
on a.appointment_id = t.appointment_id
join patients as p
on p.patient_id = a.patient_id; 

-- 8. Operations wants to investigate whether higher-priority appointments have longer
-- waiting times or different outcomes. What information is needed?

-- This question is asking us to check whether the priority level of an appointment has any relationship with waiting time or treatment outcomes. 
-- We need to compare different priority levels and see whether higher-priority patients receive different treatment experiences

select a.priority, avg(t.waiting_time_min) as avg_waiting_time,t.status
from treatments as t 
join appointments as a
on t.appointment_id = a.appointment_id
where a.priority = "high"
group by a.priority,t.status;

-- 9. Management wants to understand whether treatment outcomes differ across service
-- types. What tables and fields should be combined?

-- This question is asking us to check whether treatment outcomes are different for different service types. 
-- We need to compare the treatment results/status across various services to identify any differences

select a.service_type, t.status,count(*) as treatment_count
from treatments as t
join appointments as a
on t.appointment_id = a.appointment_id
group by a.service_type,t.status;


-- 10. The Patient Services team wants to connect each patient to their appointments and
-- treatment outcomes. What relationships are required?

-- This question is asking us to connect patients with their appointments and treatment outcomes. 
-- We need to join the related tables so that we can see the complete journey from a patient’s appointment to the corresponding treatment outcome

select p.patient_id,a.appointment_id,t.treatment_id,a.service_type,t.treatment_cost,t.status
from patients as p
join appointments as a
on p.patient_id = a.patient_id
join treatments as t
on a.appointment_id = t.appointment_id;



# Sprint 3: Basic Analysis / Data Exploration
-- 1. What is the total number of patients?
select count(*) as patient_count
from patients;

-- 2. What is the total number of appointments?
select  count(*) as appointment_count
from appointments;

-- 3. What is the total number of treatment records?
select  count(*) as treatment_records
from treatments;

-- 4. What are the different medical service types?
select distinct service_type
from appointments;

-- 5. How many doctors are currently active?
select doctor_id
from doctors
where is_active = 'yes';

-- 6. What are the different room types?
select distinct room_type
from rooms;

-- 7. What is the total estimated appointment value?
select sum(estimated_cost) as total_estimated_appointment_value
from appointments;

-- 8. What is the average treatment duration?
select avg(treatment_duration_min) as avg_time_duration
from treatments;


# Sprint 4: Objective-Based Analysis
-- 4.1 Understand Patient and Appointment Demand


-- Compare appointment volume across cities.
select count(*) as appointment_volume,p.city
from appointments as a
join patients as p
on a.patient_id = p.patient_id
group by p.city
order by appointment_volume desc;

-- Compare appointments across service types and priorities.
select count(*) as no_of_appointments,service_type,priority
from appointments
group by service_type,priority
order by no_of_appointments desc; 

-- Examine appointment volume over time.
select count(*) as appointments_volume,appointment_date
from appointments 
group by appointment_date
order by appointments_volume desc;

-- Compare estimated appointment value across patient types.
select p.patient_type,sum(a.estimated_cost) as appointment_value
from patients as p
join appointments as a
on p.patient_id = a.patient_id
group by p.patient_type;

-- Examine booking channels and their contribution to demand.
select booking_channel,count(*) as demand_volume
from appointments
group by booking_channel
order by booking_channel desc;


#4.2 Understand Patient Appointment Behaviour
-- Compare patients by number of appointments.

SELECT p.patient_id,COUNT(a.appointment_id) AS no_of_appointments
FROM patients p
JOIN appointments a
ON p.patient_id = a.patient_id
GROUP BY p.patient_id
order by no_of_appointments desc;

-- Identify patients with higher cumulative estimated appointment value.
select p.patient_id,sum(a.estimated_cost) as cumulative_estimated_value
from patients as p
join appointments as a
on p.patient_id = a.patient_id
group by p.patient_id
order by cumulative_estimated_value desc;

-- Compare patient activity across cities.
SELECT p.city, COUNT(a.appointment_id) AS patient_activity
FROM patients p
JOIN appointments a
ON p.patient_id = a.patient_id
GROUP BY p.city
order by  patient_activity desc; 

-- Compare General, Corporate, and Insurance patients.
select count(*) as no_of_patients,patient_type
from patients 
group by patient_type
order by no_of_patients desc;

-- Examine patient booking patterns over time.
select count(*) as no_of_bookings,booking_channel,appointment_date
from appointments
GROUP BY appointment_date, booking_channel
ORDER BY appointment_date desc;

-- 4.3 Evaluate Treatment Performance --
-- ●	Compare treatment outcomes across cities. --
-- Find out how treatment outcomes differ from one city to another.
-- Tables required: PATIENTS,APPOINTMENTS,TREATMENTS
-- Columns required: PATIENTS.CITY,APPOINTMENTS.PATIENT_ID,APPOINTMENTS.APPOINTMENT_ID,TREATMENTS.APPOINTMENT_ID,TREATMENTS.STATUS
SELECT
P.CITY,
T.STATUS,
COUNT(T.TREATMENT_ID) AS TREATMENT_COUNT
FROM PATIENTS as P
JOIN APPOINTMENTS as A
ON P.PATIENT_ID = A.PATIENT_ID
JOIN TREATMENTS as T
ON A.APPOINTMENT_ID = T.APPOINTMENT_ID
GROUP BY P.CITY,T.STATUS
ORDER BY P.CITY,TREATMENT_COUNT DESC;
    
-- ●	Examine treatment duration and waiting time. --
-- Understand how long treatments take and how long patients wait.
SELECT
    AVG(TREATMENT_DURATION_MIN) AS AVG_TREATMENT_DURATION,
    AVG(WAITING_TIME_MIN) AS AVG_WAITING_TIME,
    MIN(TREATMENT_DURATION_MIN) AS MIN_TREATMENT_DURATION,
    MAX(TREATMENT_DURATION_MIN) AS MAX_TREATMENT_DURATION,
    MIN(WAITING_TIME_MIN) AS MIN_WAITING_TIME,
    MAX(WAITING_TIME_MIN) AS MAX_WAITING_TIME
FROM TREATMENTS;

SELECT
    STATUS,
    COUNT(TREATMENT_ID) AS TREATMENT_COUNT,
    ROUND(AVG(TREATMENT_DURATION_MIN), 2) AS AVG_DURATION_MIN,
    ROUND(AVG(WAITING_TIME_MIN), 2) AS AVG_WAITING_MIN
FROM TREATMENTS
GROUP BY STATUS
ORDER BY TREATMENT_COUNT DESC;

-- ●	Compare Completed, Cancelled, No-Show, Rescheduled, and In Progress outcomes. --
-- Count how many treatments fall into each outcome/status.
SELECT
    STATUS,
    COUNT(TREATMENT_ID) AS TREATMENT_COUNT
FROM TREATMENTS
GROUP BY STATUS
ORDER BY TREATMENT_COUNT DESC;

SELECT
    STATUS,
    COUNT(TREATMENT_ID) AS TREATMENT_COUNT,
    ROUND(
        COUNT(TREATMENT_ID) * 100.0 /
        (SELECT COUNT(*) FROM TREATMENTS),
        2
    ) AS OUTCOME_PERCENTAGE
FROM TREATMENTS
GROUP BY STATUS
ORDER BY TREATMENT_COUNT DESC;

-- ●	Identify areas with higher treatment activity or poorer outcomes. --
-- Here, area = city, because CITY is stored in the PATIENTS table.
SELECT
    P.CITY,
    COUNT(t.TREATMENT_ID) AS TOTAL_TREATMENTS,
    SUM(CASE WHEN T.STATUS = 'Completed' THEN 1 ELSE 0 END) AS COMPLETED,
    SUM(CASE WHEN T.STATUS = 'Cancelled' THEN 1 ELSE 0 END) AS CANCELLED,
    SUM(CASE WHEN T.STATUS = 'No-Show' THEN 1 ELSE 0 END) AS NO_SHOW
FROM PATIENTS P
JOIN APPOINTMENTS A
    ON P.PATIENT_ID = A.PATIENT_ID
JOIN TREATMENTS t
    ON A.APPOINTMENT_ID = T.APPOINTMENT_ID
GROUP BY P.CITY
ORDER BY TOTAL_TREATMENTS 
DESC;

-- ●	Compare treatment performance over time. --
-- Understand whether treatment activity and performance are changing month by month.
SELECT
    DATE_FORMAT(ACTUAL_TREATMENT_DATE, '%Y-%m') AS TREATMENT_MONTH,
    COUNT(TREATMENT_ID) AS TOTAL_TREATMENTS,
    ROUND(AVG(TREATMENT_DURATION_MIN), 2) AS AVG_TREATMENT_DURATION,
    ROUND(AVG(WAITING_TIME_MIN), 2) AS AVG_WAITING_TIME
FROM TREATMENTS
GROUP BY
    DATE_FORMAT(ACTUAL_TREATMENT_DATE, '%Y-%m')
ORDER BY TREATMENT_MONTH;



-- Examine treatment duration and waiting time.
-- Compare Completed, Cancelled, No-Show, Rescheduled, and In Progress outcomes.
-- Identify areas with higher treatment activity or poorer outcomes.
-- Compare treatment performance over time. need queries 


# 4.4 Understand Doctor and Room Performance
-- Compare the number of treatments handled by doctors.
select count(*) as no_of_treatments,d.doctor_id
from treatments as t
join doctors as d
on t.doctor_id = d.doctor_id
group by doctor_id
order by  no_of_treatments desc;


-- Compare doctor performance across treatment outcomes.
select d.doctor_id, d.rating,t.status
from treatments as t
join doctors as d
on t.doctor_id = d.doctor_id
order by d.rating desc;

 
-- Examine treatment duration across doctors.
select d.doctor_id,t.treatment_duration_min
from treatments as t
join doctors as d
on t.doctor_id = d.doctor_id
order by t.treatment_duration_min desc;

-- Compare room usage across room types and equipment types.
SELECT r.room_type,
       r.equipment_type,
       COUNT(t.treatment_id) AS room_usage
FROM rooms r
JOIN treatments t
ON r.room_id = t.room_id
GROUP BY r.room_type, r.equipment_type
order by room_usage desc; 

-- Evaluate treatment performance across rooms.
SELECT r.room_id,
       r.room_type,
       COUNT(t.treatment_id) AS total_treatments,
       AVG(t.treatment_duration_min) AS avg_treatment_duration,
       AVG(t.waiting_time_min) AS avg_waiting_time
FROM rooms r
JOIN treatments t
ON r.room_id = t.room_id
GROUP BY r.room_id, r.room_type;

#4.5 Identify Treatment and Appointment Problems
-- Identify appointments requiring multiple treatment attempts.
select appointment_id,  treatment_attempt from treatments
where treatment_attempt >1;

-- Find common problem statuses and patterns.
SELECT status,
       COUNT(treatment_id) AS status_count
FROM treatments
GROUP BY status
ORDER BY status_count DESC;

-- Compare waiting time for appointments with multiple attempts.
select appointment_id,treatment_attempt,waiting_time_min
from treatments
where treatment_attempt >1;

-- Identify cities or service types with more cancellations, no-shows, or rescheduling.
select p.city,a.service_type,t.status
from patients as p
join appointments as a
on p.patient_id = a.patient_id
join treatments as t
on a.appointment_id = t.appointment_id
where t.status in ('cancelled','no-show','resheduled');



-- Investigate whether priority level is associated with waiting time or treatment outcomes.
select a.priority,t.status,avg(t.waiting_time_min) as waiting_time
from appointments as a
join treatments as t
on a.appointment_id = t.appointment_id
group by a.priority, t.status
order by a.priority;




