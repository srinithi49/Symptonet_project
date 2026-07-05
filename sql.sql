
CREATE DATABASE symptonet;
USE symptonet;

CREATE TABLE users (
 id INT AUTO_INCREMENT PRIMARY KEY,
 user_id VARCHAR(50),
 email VARCHAR(50),
 password VARCHAR(50)
);

CREATE TABLE appointments (
 id INT AUTO_INCREMENT PRIMARY KEY,
 user_id INT,
 symptoms TEXT,
 appointment_date DATE
);

CREATE TABLE vitals (
 id INT AUTO_INCREMENT PRIMARY KEY,
 user_id INT,
 heart_rate INT,
 temperature FLOAT,
 bp VARCHAR(10),
 oxygen INT,
 entry_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
use hospital_db;
select *from users;
drop database hospital_db;
CREATE DATABASE hospital_db;
USE hospital_db;

-- Step 2: Users (common login table)
CREATE TABLE users (
user_id INT AUTO_INCREMENT PRIMARY KEY,
name VARCHAR(100) NOT NULL,
email VARCHAR(100) UNIQUE NOT NULL,
phone VARCHAR(20),
password VARCHAR(100) NOT NULL,
role ENUM('admin','doctor','nurse','lab','pharmacist','patient') NOT NULL
);

-- Step 3: Patients
CREATE TABLE patients (
patient_id INT AUTO_INCREMENT PRIMARY KEY,
user_id INT NOT NULL,
age INT,
gender VARCHAR(10),
address VARCHAR(200),
FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- Step 4: Doctors
CREATE TABLE doctors (
doctor_id INT AUTO_INCREMENT PRIMARY KEY,
user_id INT NOT NULL,
specialization VARCHAR(100),
FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- Step 5: Appointments
CREATE TABLE appointments (
appointment_id INT AUTO_INCREMENT PRIMARY KEY,
patient_id INT NOT NULL,
doctor_id INT NOT NULL,
symptom TEXT,
status VARCHAR(50) DEFAULT 'Pending',
appointment_date DATETIME DEFAULT CURRENT_TIMESTAMP,
FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE,
FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id) ON DELETE CASCADE
);

CREATE TABLE lab_reports (
report_id INT AUTO_INCREMENT PRIMARY KEY,
appointment_id INT NOT NULL,
report_details TEXT,
created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id) ON DELETE CASCADE
);

CREATE TABLE prescriptions (
prescription_id INT AUTO_INCREMENT PRIMARY KEY,
appointment_id INT NOT NULL,
medicine VARCHAR(200),
injection VARCHAR(200),
test VARCHAR(200),
instructions TEXT,
FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id) ON DELETE CASCADE
);

CREATE TABLE billing (
bill_id INT AUTO_INCREMENT PRIMARY KEY,
patient_id INT NOT NULL,
total_amount DECIMAL(10,2),
paid BOOLEAN DEFAULT FALSE,
created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
FOREIGN KEY (patient_id) REFERENCES patients(patient_id) ON DELETE CASCADE
);
-- Admin user
INSERT INTO users (name, email, phone, password, role)
VALUES ('System Admin', 'ssrinithi67@gmail.com', '9876543210', 'admin123', 'admin');

-- Doctor user
INSERT INTO users (name, email, phone, password, role)
VALUES ('Dr. Kumar', 'mrevathi811@gmail.com', '9876500000', 'doc123', 'doctor');
INSERT INTO doctors (user_id, specialization) VALUES (2, 'Cardiology');

-- Patient user
INSERT INTO users (name, email, phone, password, role)
VALUES ('Ravi', 'msrinithi662@gmail.com', '9876511111', 'patient123', 'patient');
INSERT INTO patients (user_id, age, gender, address) VALUES (3, 25, 'Male', 'Chennai');

insert INTO users (name, email, phone, password, role)
VALUES ('Sita', 'mohanmk606@gmail.com', '9876522222', 'nurse123', 'nurse');
INSERT INTO users (name, email, phone, password, role)
VALUES ('Arun', 'msrinithi73@gmail.com', '9876533333', 'lab123', 'lab');
INSERT INTO users (name, email, phone, password, role)
VALUES ('Meena', 'ragu61756@gmail.com', '9876544444', 'pharma123', 'pharmacist');
use hospital_db;
select * from users;
select * from lab_reports;
select *from appointments;
select * from billing;