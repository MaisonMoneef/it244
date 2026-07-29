/* 1. Create and select the database */

CREATE DATABASE SmartClinicDB
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE SmartClinicDB;


/* =========================================================
   2. CREATE TABLES
   ========================================================= */

CREATE TABLE Persons (
    PersonID INT AUTO_INCREMENT,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    DateOfBirth DATE NOT NULL,
    Gender ENUM('Male', 'Female') NOT NULL,
    Phone VARCHAR(20) NOT NULL,
    Email VARCHAR(100),
    Address VARCHAR(200) NOT NULL,
    PersonType ENUM('PATIENT', 'DOCTOR') NOT NULL,

    CONSTRAINT PK_Persons
        PRIMARY KEY (PersonID),

    CONSTRAINT UQ_Persons_Phone
        UNIQUE (Phone),

    CONSTRAINT UQ_Persons_Email
        UNIQUE (Email),

    CONSTRAINT UQ_Persons_ID_Type
        UNIQUE (PersonID, PersonType)
);


/* Patient subclass */

CREATE TABLE Patients (
    PatientID INT,
    PersonType ENUM('PATIENT') NOT NULL DEFAULT 'PATIENT',
    MedicalHistory TEXT,

    CONSTRAINT PK_Patients
        PRIMARY KEY (PatientID),

    CONSTRAINT FK_Patients_Persons
        FOREIGN KEY (PatientID, PersonType)
        REFERENCES Persons(PersonID, PersonType)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);


/* Doctor subclass */

CREATE TABLE Doctors (
    DoctorID INT,
    PersonType ENUM('DOCTOR') NOT NULL DEFAULT 'DOCTOR',
    Specialization VARCHAR(100) NOT NULL,
    LicenseNumber VARCHAR(50) NOT NULL,

    CONSTRAINT PK_Doctors
        PRIMARY KEY (DoctorID),

    CONSTRAINT UQ_Doctors_License
        UNIQUE (LicenseNumber),

    CONSTRAINT FK_Doctors_Persons
        FOREIGN KEY (DoctorID, PersonType)
        REFERENCES Persons(PersonID, PersonType)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);


/* Appointment entity */

CREATE TABLE Appointments (
    AppointmentID INT AUTO_INCREMENT,
    PatientID INT NOT NULL,
    DoctorID INT NOT NULL,
    AppointmentDate DATE NOT NULL,
    AppointmentTime TIME NOT NULL,
    Reason VARCHAR(255) NOT NULL,
    AppointmentStatus ENUM(
        'Scheduled',
        'Completed',
        'Cancelled',
        'No Show'
    ) NOT NULL DEFAULT 'Scheduled',
    Notes TEXT,

    CONSTRAINT PK_Appointments
        PRIMARY KEY (AppointmentID),

    CONSTRAINT FK_Appointments_Patients
        FOREIGN KEY (PatientID)
        REFERENCES Patients(PatientID)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT FK_Appointments_Doctors
        FOREIGN KEY (DoctorID)
        REFERENCES Doctors(DoctorID)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT UQ_Doctor_Appointment_Time
        UNIQUE (DoctorID, AppointmentDate, AppointmentTime)
);


/* Treatment entity */

CREATE TABLE Treatments (
    TreatmentID INT AUTO_INCREMENT,
    AppointmentID INT NOT NULL,
    Diagnosis VARCHAR(255) NOT NULL,
    TreatmentDescription TEXT NOT NULL,
    TreatmentDate DATE NOT NULL,
    FollowUpDate DATE,
    TreatmentCost DECIMAL(10,2) NOT NULL,

    CONSTRAINT PK_Treatments
        PRIMARY KEY (TreatmentID),

    CONSTRAINT FK_Treatments_Appointments
        FOREIGN KEY (AppointmentID)
        REFERENCES Appointments(AppointmentID)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT CHK_TreatmentCost
        CHECK (TreatmentCost >= 0),

    CONSTRAINT CHK_FollowUpDate
        CHECK (
            FollowUpDate IS NULL
            OR FollowUpDate >= TreatmentDate
        )
);


/* Medicine prescription entity */

CREATE TABLE Medicines (
    MedicineID INT AUTO_INCREMENT,
    TreatmentID INT NOT NULL,
    MedicineName VARCHAR(100) NOT NULL,
    Dosage VARCHAR(50) NOT NULL,
    Frequency VARCHAR(100) NOT NULL,
    Duration VARCHAR(50) NOT NULL,
    Instructions VARCHAR(255),

    CONSTRAINT PK_Medicines
        PRIMARY KEY (MedicineID),

    CONSTRAINT FK_Medicines_Treatments
        FOREIGN KEY (TreatmentID)
        REFERENCES Treatments(TreatmentID)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);


/* Payment entity */

CREATE TABLE Payments (
    PaymentID INT AUTO_INCREMENT,
    AppointmentID INT NOT NULL,
    PaymentDate DATE NOT NULL,
    Amount DECIMAL(10,2) NOT NULL,
    PaymentMethod ENUM(
        'Cash',
        'Card',
        'Bank Transfer',
        'Insurance'
    ) NOT NULL,
    PaymentStatus ENUM(
        'Paid',
        'Pending',
        'Partially Paid',
        'Refunded'
    ) NOT NULL DEFAULT 'Pending',
    TransactionReference VARCHAR(100),

    CONSTRAINT PK_Payments
        PRIMARY KEY (PaymentID),

    CONSTRAINT UQ_Payments_Reference
        UNIQUE (TransactionReference),

    CONSTRAINT FK_Payments_Appointments
        FOREIGN KEY (AppointmentID)
        REFERENCES Appointments(AppointmentID)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT CHK_PaymentAmount
        CHECK (Amount >= 0)
);









/* =========================================================
   3. INSERT DATA
   ========================================================= */
/* Insert persons */

INSERT INTO Persons
(
    PersonID,
    FirstName,
    LastName,
    DateOfBirth,
    Gender,
    Phone,
    Email,
    Address,
    PersonType
)
VALUES
(1, 'Mohammed', 'Alqahtani', '1990-03-15', 'Male',
 '0501234567', 'mohammed.alqahtani@example.sa',
 'Riyadh', 'PATIENT'),

(2, 'Noura', 'Alharbi', '1988-07-21', 'Female',
 '0532345678', 'noura.alharbi@example.sa',
 'Jeddah', 'PATIENT'),

(3, 'Fahad', 'Alotaibi', '1979-11-08', 'Male',
 '0543456789', 'fahad.alotaibi@example.sa',
 'Dammam', 'PATIENT'),

(4, 'Sara', 'Alzahrani', '1995-01-30', 'Female',
 '0554567890', 'sara.alzahrani@example.sa',
 'Makkah', 'PATIENT'),

(5, 'Khalid', 'Almutairi', '1985-09-12', 'Male',
 '0565678901', 'khalid.almutairi@example.sa',
 'Madinah', 'PATIENT'),

(6, 'Ahmed', 'Alshammari', '1980-02-18', 'Male',
 '0576789012', 'ahmed.alshammari@smartclinic.sa',
 'Riyadh', 'DOCTOR'),

(7, 'Reem', 'Alghamdi', '1984-06-25', 'Female',
 '0587890123', 'reem.alghamdi@smartclinic.sa',
 'Jeddah', 'DOCTOR'),

(8, 'Abdullah', 'Aldossari', '1977-12-04', 'Male',
 '0598901234', 'abdullah.aldossari@smartclinic.sa',
 'Al Khobar', 'DOCTOR'),

(9, 'Maha', 'Alsubaie', '1986-04-16', 'Female',
 '0509876543', 'maha.alsubaie@smartclinic.sa',
 'Jeddah', 'DOCTOR'),

(10, 'Yousef', 'Alanazi', '1982-10-09', 'Male',
 '0538765432', 'yousef.alanazi@smartclinic.sa',
 'Riyadh', 'DOCTOR');


/* Insert patients */

INSERT INTO Patients
(
    PatientID,
    PersonType,
    MedicalHistory
)
VALUES
(1, 'PATIENT', 'Seasonal allergy and mild asthma.'),
(2, 'PATIENT', 'Type 2 diabetes.'),
(3, 'PATIENT', 'Hypertension and high cholesterol.'),
(4, 'PATIENT', 'No significant medical history.'),
(5, 'PATIENT', 'Previous knee injury.');


/* Insert doctors */

INSERT INTO Doctors
(
    DoctorID,
    PersonType,
    Specialization,
    LicenseNumber
)
VALUES
(6, 'DOCTOR', 'General Medicine', 'SCFHS-GM-1001'),
(7, 'DOCTOR', 'Dermatology', 'SCFHS-DER-1002'),
(8, 'DOCTOR', 'Cardiology', 'SCFHS-CAR-1003'),
(9, 'DOCTOR', 'Pediatrics', 'SCFHS-PED-1004'),
(10, 'DOCTOR', 'Orthopedics', 'SCFHS-ORT-1005');


/* Insert appointments */

INSERT INTO Appointments
(
    AppointmentID,
    PatientID,
    DoctorID,
    AppointmentDate,
    AppointmentTime,
    Reason,
    AppointmentStatus,
    Notes
)
VALUES
(1, 1, 6, '2026-07-01', '09:00:00',
 'Persistent cough', 'Completed', 'Five-day symptoms.'),

(2, 2, 7, '2026-07-02', '10:30:00',
 'Skin rash', 'Completed', 'Allergic reaction suspected.'),

(3, 3, 8, '2026-07-03', '12:00:00',
 'Blood pressure review', 'Completed', 'Follow-up visit.'),

(4, 4, 6, '2026-07-04', '14:00:00',
 'Fever and sore throat', 'Completed', 'Symptoms for two days.'),

(5, 5, 10, '2026-07-05', '16:30:00',
 'Knee pain', 'Completed', 'Pain after physical activity.');


/* Insert treatments */

INSERT INTO Treatments
(
    TreatmentID,
    AppointmentID,
    Diagnosis,
    TreatmentDescription,
    TreatmentDate,
    FollowUpDate,
    TreatmentCost
)
VALUES
(1, 1, 'Respiratory infection',
 'Rest and prescribed medication.',
 '2026-07-01', '2026-07-08', 250.00),

(2, 2, 'Contact dermatitis',
 'Apply prescribed cream.',
 '2026-07-02', '2026-07-16', 300.00),

(3, 3, 'Controlled hypertension',
 'Continue medication.',
 '2026-07-03', '2026-08-03', 400.00),

(4, 4, 'Throat infection',
 'Medication and rest.',
 '2026-07-04', '2026-07-11', 220.00),

(5, 5, 'Knee inflammation',
 'Anti-inflammatory treatment.',
 '2026-07-05', '2026-07-19', 450.00);


/* Insert medicines */

INSERT INTO Medicines
(
    MedicineID,
    TreatmentID,
    MedicineName,
    Dosage,
    Frequency,
    Duration,
    Instructions
)
VALUES
(1, 1, 'Salbutamol Inhaler', 'Two puffs',
 'When required', 'Seven days', 'Use when required.'),

(2, 2, 'Hydrocortisone Cream', 'Thin layer',
 'Twice daily', 'Ten days', 'Apply to affected area.'),

(3, 3, 'Amlodipine', '5 mg',
 'Once daily', 'Thirty days', 'Take daily.'),

(4, 4, 'Amoxicillin', '500 mg',
 'Three times daily', 'Seven days', 'Complete the course.'),

(5, 5, 'Ibuprofen', '400 mg',
 'Twice daily', 'Five days', 'Take after food.');


/* Insert payments */

INSERT INTO Payments
(
    PaymentID,
    AppointmentID,
    PaymentDate,
    Amount,
    PaymentMethod,
    PaymentStatus,
    TransactionReference
)
VALUES
(1, 1, '2026-07-01', 250.00,
 'Card', 'Paid', 'SA-CLINIC-0001'),

(2, 2, '2026-07-02', 300.00,
 'Cash', 'Paid', 'SA-CLINIC-0002'),

(3, 3, '2026-07-03', 400.00,
 'Insurance', 'Paid', 'SA-CLINIC-0003'),

(4, 4, '2026-07-04', 220.00,
 'Card', 'Paid', 'SA-CLINIC-0004'),

(5, 5, '2026-07-05', 450.00,
 'Bank Transfer', 'Paid', 'SA-CLINIC-0005');

SELECT
    AppointmentID,
    PatientID,
    DoctorID,
    AppointmentDate,
    AppointmentTime,
    Reason,
    AppointmentStatus
FROM Appointments
WHERE AppointmentStatus = 'Completed'
ORDER BY AppointmentDate, AppointmentTime;

SELECT
    a.AppointmentID,
    CONCAT(pp.FirstName, ' ', pp.LastName) AS PatientName,
    CONCAT(dp.FirstName, ' ', dp.LastName) AS DoctorName,
    d.Specialization,
    a.AppointmentDate,
    a.AppointmentTime,
    a.Reason,
    a.AppointmentStatus
FROM Appointments AS a
INNER JOIN Patients AS p
    ON a.PatientID = p.PatientID
INNER JOIN Persons AS pp
    ON p.PatientID = pp.PersonID
INNER JOIN Doctors AS d
    ON a.DoctorID = d.DoctorID
INNER JOIN Persons AS dp
    ON d.DoctorID = dp.PersonID
ORDER BY a.AppointmentDate, a.AppointmentTime;

SELECT
    TreatmentID,
    AppointmentID,
    Diagnosis,
    TreatmentDate,
    TreatmentCost
FROM Treatments
WHERE TreatmentCost > (
    SELECT AVG(TreatmentCost)
    FROM Treatments
)
ORDER BY TreatmentCost DESC;

SELECT
    d.DoctorID,
    CONCAT(pr.FirstName, ' ', pr.LastName) AS DoctorName,
    d.Specialization,
    COUNT(DISTINCT a.AppointmentID) AS NumberOfAppointments,
    COALESCE(SUM(t.TreatmentCost), 0) AS TotalTreatmentRevenue
FROM Doctors AS d
INNER JOIN Persons AS pr
    ON d.DoctorID = pr.PersonID
LEFT JOIN Appointments AS a
    ON d.DoctorID = a.DoctorID
LEFT JOIN Treatments AS t
    ON a.AppointmentID = t.AppointmentID
GROUP BY
    d.DoctorID,
    pr.FirstName,
    pr.LastName,
    d.Specialization
ORDER BY NumberOfAppointments DESC;


UPDATE Appointments
SET
    AppointmentStatus = 'Cancelled',
    Notes = 'Appointment cancelled at the patient’s request.'
WHERE AppointmentID = 5;

SELECT
    AppointmentID,
    AppointmentStatus,
    Notes
FROM Appointments
WHERE AppointmentID = 5;

DELETE FROM Medicines
WHERE MedicineID = 5;

SELECT *
FROM Medicines
WHERE MedicineID = 5;

CREATE OR REPLACE VIEW AppointmentDetailsView AS
SELECT
    a.AppointmentID,
    CONCAT(pp.FirstName, ' ', pp.LastName) AS PatientName,
    pp.Phone AS PatientPhone,
    CONCAT(dp.FirstName, ' ', dp.LastName) AS DoctorName,
    d.Specialization,
    a.AppointmentDate,
    a.AppointmentTime,
    a.Reason,
    a.AppointmentStatus
FROM Appointments AS a
INNER JOIN Patients AS p
    ON a.PatientID = p.PatientID
INNER JOIN Persons AS pp
    ON p.PatientID = pp.PersonID
INNER JOIN Doctors AS d
    ON a.DoctorID = d.DoctorID
INNER JOIN Persons AS dp
    ON d.DoctorID = dp.PersonID;

SELECT *
FROM AppointmentDetailsView
ORDER BY AppointmentDate, AppointmentTime;

DELIMITER $$

CREATE TRIGGER BeforeTreatmentInsert
BEFORE INSERT ON Treatments
FOR EACH ROW
BEGIN
    DECLARE RelatedAppointmentDate DATE;

    SELECT AppointmentDate
    INTO RelatedAppointmentDate
    FROM Appointments
    WHERE AppointmentID = NEW.AppointmentID;

    IF NEW.TreatmentDate < RelatedAppointmentDate THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Treatment date cannot be earlier than the appointment date.';
    END IF;
END$$

DELIMITER ;

INSERT INTO Treatments
(
    AppointmentID,
    Diagnosis,
    TreatmentDescription,
    TreatmentDate,
    FollowUpDate,
    TreatmentCost
)
VALUES
(
    1,
    'Test diagnosis',
    'Test treatment description',
    '2026-06-30',
    '2026-07-05',
    150.00
);










