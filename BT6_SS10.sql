USE session10_db;

-- Thao tác 1: Thiết kế tầng dữ liệu 
CREATE TABLE Patients (
    Patient_ID CHAR(5) PRIMARY KEY,
    Full_Name VARCHAR(100) NOT NULL,
    Admission_Time DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Vitals_Logs (
    Log_ID INT AUTO_INCREMENT PRIMARY KEY,
    Patient_ID CHAR(5),
    Heart_Rate INT CHECK (Heart_Rate > 0),
    Blood_Pressure VARCHAR(20),
    Record_Time DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (Patient_ID) REFERENCES Patients(Patient_ID)
);

-- Thao tác 2: Tối ưu hóa truy vấn
CREATE INDEX index_patient_time ON Vitals_Logs(Patient_ID, Record_Time);

-- 3. Thao tác 3: Xây dựng Dashboard hiển thị
CREATE VIEW ER_Dashboard_View AS
SELECT 
    p.Patient_ID,
    p.Full_Name,
    COALESCE(CAST(v.Heart_Rate AS CHAR), 'Pending') AS Current_Heart_Rate,
    COALESCE(v.Blood_Pressure, 'Pending') AS Current_Blood_Pressure,
    CASE 
        WHEN v.Heart_Rate > 120 OR v.Heart_Rate < 50 THEN 'CRITICAL'
        ELSE 'STABLE'
    END AS Urgency_Level,
    v.Record_Time
FROM Patients p
LEFT JOIN Vitals_Logs v ON p.Patient_ID = v.Patient_ID
AND v.Record_Time = (
    SELECT MAX(Record_Time) 
    FROM Vitals_Logs v2 
    WHERE v2.Patient_ID = p.Patient_ID
);

-- Thao tác 4: Kiểm tra tính bảo mật
UPDATE ER_Dashboard_View 
SET Current_Heart_Rate = 90 
WHERE Patient_ID = 'BN001';
-- Chặn: Xuất hiện lỗi
-- UPDATE ER_Dashboard_View 
-- SET Current_Heart_Rate = 90 
 -- WHERE Patient_ID = 'BN001'	
 -- Error Code: 1288. The target table ER_Dashboard_View of the UPDATE is not updatable	0.015 sec
 