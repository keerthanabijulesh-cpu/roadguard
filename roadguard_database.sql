-- ============================================================
-- ROADGUARD ENVIRONMENTAL COMPLIANCE SYSTEM
-- Complete MySQL Database Setup
-- ============================================================
-- Run this file in MySQL:  source roadguard_database.sql;
-- Or via CLI:              mysql -u root -p < roadguard_database.sql
-- ============================================================

-- ── Create & select database ─────────────────────────────
CREATE DATABASE IF NOT EXISTS roadguard_db
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_unicode_ci;

USE roadguard_db;

-- ============================================================
-- TABLE 1: Road_Projects
-- ============================================================
DROP TABLE IF EXISTS Budget_Log;
DROP TABLE IF EXISTS Inspection_Assignments;
DROP TABLE IF EXISTS Compliance_Alerts;
DROP TABLE IF EXISTS Environmental_Limits;
DROP TABLE IF EXISTS Inspectors;
DROP TABLE IF EXISTS Road_Projects;

CREATE TABLE Road_Projects (
  ProjectID     INT             NOT NULL AUTO_INCREMENT,
  Name          VARCHAR(150)    NOT NULL,
  Location      VARCHAR(255)    NOT NULL,
  Length_km     DECIMAL(6,2)    DEFAULT 0.00,
  Status        ENUM(
                  'Planning',
                  'Approved',
                  'Under_Construction',
                  'Completed',
                  'Suspended'
                )               NOT NULL DEFAULT 'Planning',
  Contractor    VARCHAR(150),
  Budget_USD    DECIMAL(15,2)   DEFAULT 0.00,
  Priority      ENUM('High','Medium','Low') DEFAULT 'Medium',
  Start_Date    DATE,
  Created_At    TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,
  Updated_At    TIMESTAMP       DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (ProjectID)
) ENGINE=InnoDB;

-- ============================================================
-- TABLE 2: Inspectors
-- ============================================================
CREATE TABLE Inspectors (
  InspectorID   INT             NOT NULL AUTO_INCREMENT,
  Full_Name     VARCHAR(100)    NOT NULL,
  Department    VARCHAR(100)    NOT NULL,
  Projects_Count INT            DEFAULT 0,
  Visit_Count   INT             DEFAULT 0,
  Status        ENUM('Active','Inactive') DEFAULT 'Active',
  Email         VARCHAR(150),
  Phone         VARCHAR(30),
  Created_At    TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (InspectorID)
) ENGINE=InnoDB;

-- ============================================================
-- TABLE 3: Environmental_Limits   (FK → Road_Projects)
-- ============================================================
CREATE TABLE Environmental_Limits (
  LimitID       INT             NOT NULL AUTO_INCREMENT,
  ProjectID     INT             NOT NULL,
  Parameter     VARCHAR(80)     NOT NULL,
  Max_Allowed   DECIMAL(12,4),
  Min_Allowed   DECIMAL(12,4),
  Unit          VARCHAR(30)     NOT NULL,
  Regulation    VARCHAR(80),
  Notes         TEXT,
  PRIMARY KEY (LimitID),
  CONSTRAINT fk_limits_project
    FOREIGN KEY (ProjectID) REFERENCES Road_Projects(ProjectID)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- TABLE 4: Compliance_Alerts   (FK → Road_Projects)
-- ============================================================
CREATE TABLE Compliance_Alerts (
  AlertID       INT             NOT NULL AUTO_INCREMENT,
  ProjectID     INT             NOT NULL,
  Parameter     VARCHAR(80)     NOT NULL,
  Limit_Value   VARCHAR(50),
  Actual_Value  DECIMAL(12,4),
  Exceeded_By   VARCHAR(20),
  Alert_Level   ENUM('Critical','Warning') NOT NULL DEFAULT 'Warning',
  MongoDB_DocID VARCHAR(50),
  Resolved      BOOLEAN         DEFAULT FALSE,
  Resolved_At   DATETIME,
  Created_At    TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (AlertID),
  CONSTRAINT fk_alerts_project
    FOREIGN KEY (ProjectID) REFERENCES Road_Projects(ProjectID)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- TABLE 5: Inspection_Assignments  (FK → Road_Projects, Inspectors)
-- ============================================================
CREATE TABLE Inspection_Assignments (
  AssignmentID  INT             NOT NULL AUTO_INCREMENT,
  InspectorID   INT             NOT NULL,
  ProjectID     INT             NOT NULL,
  Assigned_Date DATE            NOT NULL,
  Visit_Count   INT             DEFAULT 0,
  Notes         TEXT,
  PRIMARY KEY (AssignmentID),
  CONSTRAINT fk_assign_inspector
    FOREIGN KEY (InspectorID) REFERENCES Inspectors(InspectorID)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_assign_project
    FOREIGN KEY (ProjectID) REFERENCES Road_Projects(ProjectID)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- TABLE 6: Budget_Log  (FK → Road_Projects)
-- ============================================================
CREATE TABLE Budget_Log (
  LogID         INT             NOT NULL AUTO_INCREMENT,
  ProjectID     INT             NOT NULL,
  Description   VARCHAR(255)    NOT NULL,
  Amount_USD    DECIMAL(15,2)   NOT NULL,
  Log_Date      DATE            DEFAULT (CURDATE()),
  Category      ENUM(
                  'Environmental_Compliance',
                  'Equipment',
                  'Labour',
                  'Materials',
                  'Penalty',
                  'Miscellaneous'
                ) DEFAULT 'Miscellaneous',
  Created_At    TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (LogID),
  CONSTRAINT fk_budget_project
    FOREIGN KEY (ProjectID) REFERENCES Road_Projects(ProjectID)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;


-- ============================================================
-- SEED DATA — Road_Projects
-- ============================================================
INSERT INTO Road_Projects
  (Name, Location, Length_km, Status, Contractor, Budget_USD, Priority, Start_Date)
VALUES
  ('Greenwood Bypass',
   'Greenwood County, Sector 4',
   12.50, 'Under_Construction', 'ARC BuildCo Ltd',     45000000.00, 'High',   '2024-01-15'),
  ('Northbridge Corridor',
   'Northern Metro Zone, Block 7',
   8.20,  'Planning',           'RoadTech Solutions',  28000000.00, 'Medium', '2024-03-01'),
  ('Southern Link Road',
   'South District Highway Zone',
   20.00, 'Under_Construction', 'GreenPath Inc',       79200000.00, 'High',   '2023-11-01'),
  ('Eastfield Expressway',
   'East Industrial Zone, Route 9',
   5.50,  'Completed',          'FastTrack Builders',  19000000.00, 'Low',    '2024-06-01'),
  ('Westside Connector',
   'West Residential Belt, Zone 3',
   3.80,  'Approved',           'CityRoads Ltd',       12000000.00, 'Medium', '2024-09-01'),
  ('Highland Tunnel Route',
   'Highland Pass, Mountain Section',
   15.00, 'Suspended',          'AlpineBuild Corp',    95000000.00, 'High',   '2023-05-01');


-- ============================================================
-- SEED DATA — Inspectors
-- ============================================================
INSERT INTO Inspectors
  (Full_Name, Department, Projects_Count, Visit_Count, Status, Email)
VALUES
  ('Dr. Maya Patel',  'Air Quality Division',    2, 13, 'Active',   'maya.patel@roadguard.env'),
  ('James Okafor',    'Air Quality Division',    2,  4, 'Active',   'james.okafor@roadguard.env'),
  ('Sarah Chen',      'Noise Division',          2,  3, 'Active',   'sarah.chen@roadguard.env'),
  ('Ravi Menon',      'Water Division',          1,  3, 'Active',   'ravi.menon@roadguard.env'),
  ('Lisa Thornton',   'Environmental Division',  1,  6, 'Inactive', 'lisa.thornton@roadguard.env');


-- ============================================================
-- SEED DATA — Environmental_Limits
-- ============================================================
-- Greenwood Bypass (ProjectID = 1)
INSERT INTO Environmental_Limits (ProjectID, Parameter, Max_Allowed, Min_Allowed, Unit, Regulation) VALUES
  (1, 'Noise_dB',  70.00, NULL, 'dB',    'EPA-NOISE-2022'),
  (1, 'PM2_5',     35.00, NULL, 'ug/m³', 'NAAQS-PM25'),
  (1, 'Water_pH',   8.50, 6.50, 'pH',    'EPA-WATER-2021'),
  (1, 'CO2_ppm',  400.00, NULL, 'ppm',   'LOCAL-AIR-2023');

-- Northbridge Corridor (ProjectID = 2)
INSERT INTO Environmental_Limits (ProjectID, Parameter, Max_Allowed, Min_Allowed, Unit, Regulation) VALUES
  (2, 'Noise_dB',  68.00, NULL, 'dB',    'EPA-NOISE-2022'),
  (2, 'PM2_5',     35.00, NULL, 'ug/m³', 'NAAQS-PM25'),
  (2, 'Water_pH',   8.50, 6.50, 'pH',    'EPA-WATER-2021');

-- Southern Link Road (ProjectID = 3)
INSERT INTO Environmental_Limits (ProjectID, Parameter, Max_Allowed, Min_Allowed, Unit, Regulation) VALUES
  (3, 'Noise_dB',     75.00, NULL, 'dB',    'EPA-NOISE-2022'),
  (3, 'PM2_5',        40.00, NULL, 'ug/m³', 'NAAQS-PM25'),
  (3, 'Vibration_mm',  5.00, NULL, 'mm/s',  'ISO-4866');

-- Eastfield Expressway (ProjectID = 4)
INSERT INTO Environmental_Limits (ProjectID, Parameter, Max_Allowed, Min_Allowed, Unit, Regulation) VALUES
  (4, 'Noise_dB',  72.00, NULL, 'dB',    'EPA-NOISE-2022'),
  (4, 'PM2_5',     35.00, NULL, 'ug/m³', 'NAAQS-PM25');

-- Westside Connector (ProjectID = 5)
INSERT INTO Environmental_Limits (ProjectID, Parameter, Max_Allowed, Min_Allowed, Unit, Regulation) VALUES
  (5, 'Noise_dB',  65.00, NULL, 'dB',    'EPA-NOISE-2022'),
  (5, 'Water_pH',   8.50, 6.50, 'pH',    'EPA-WATER-2021'),
  (5, 'PM2_5',     35.00, NULL, 'ug/m³', 'NAAQS-PM25');

-- Highland Tunnel Route (ProjectID = 6)
INSERT INTO Environmental_Limits (ProjectID, Parameter, Max_Allowed, Min_Allowed, Unit, Regulation) VALUES
  (6, 'Noise_dB',  80.00, NULL, 'dB',    'EPA-NOISE-2022'),
  (6, 'PM2_5',     40.00, NULL, 'ug/m³', 'NAAQS-PM25'),
  (6, 'Vibration_mm', 5.00, NULL, 'mm/s','ISO-4866'),
  (6, 'CO2_ppm',  450.00, NULL, 'ppm',   'LOCAL-AIR-2023');


-- ============================================================
-- SEED DATA — Compliance_Alerts
-- ============================================================
INSERT INTO Compliance_Alerts
  (ProjectID, Parameter, Limit_Value, Actual_Value, Exceeded_By, Alert_Level, MongoDB_DocID, Resolved)
VALUES
  (1, 'Noise_dB',     '70.0 dB',   85.30, '+21.9%', 'Critical', 'mongo_doc_001', FALSE),
  (1, 'PM2_5',        '35.0 ug/m³',41.50, '+18.6%', 'Warning',  'mongo_doc_002', FALSE),
  (1, 'Water_pH',     'Min 6.5',    6.30, '-3.1%',  'Warning',  'mongo_doc_002', FALSE),
  (3, 'Vibration_mm', '5.0 mm/s',   6.70, '+34.0%', 'Critical', 'mongo_doc_003', FALSE);


-- ============================================================
-- SEED DATA — Inspection_Assignments
-- ============================================================
INSERT INTO Inspection_Assignments (InspectorID, ProjectID, Assigned_Date, Visit_Count) VALUES
  (1, 1, '2024-01-20',  5),  -- Dr. Maya Patel → Greenwood Bypass
  (2, 1, '2024-01-20',  4),  -- James Okafor   → Greenwood Bypass
  (3, 2, '2024-03-05',  2),  -- Sarah Chen      → Northbridge Corridor
  (1, 3, '2023-11-10',  8),  -- Dr. Maya Patel  → Southern Link Road
  (4, 3, '2023-11-10',  3),  -- Ravi Menon      → Southern Link Road
  (5, 4, '2024-06-05',  6),  -- Lisa Thornton   → Eastfield Expressway
  (3, 5, '2024-09-05',  1),  -- Sarah Chen      → Westside Connector
  (2, 6, '2023-05-10',  0);  -- James Okafor    → Highland Tunnel Route


-- ============================================================
-- SEED DATA — Budget_Log
-- ============================================================
INSERT INTO Budget_Log (ProjectID, Description, Amount_USD, Category) VALUES
  (1, 'Noise barrier installation — Section A',   220000.00, 'Environmental_Compliance'),
  (1, 'Dust suppression system setup',             85000.00, 'Environmental_Compliance'),
  (1, 'pH water treatment chemicals',              42000.00, 'Environmental_Compliance'),
  (3, 'Anti-vibration pads for compactors',       110000.00, 'Equipment'),
  (3, 'Water runoff filtration unit',              60000.00, 'Environmental_Compliance'),
  (6, 'Emergency suspension fee',                  15000.00, 'Penalty');


-- ============================================================
-- VIEWS
-- ============================================================

-- View 1: Active (unresolved) violations with project name
CREATE OR REPLACE VIEW v_Active_Alerts AS
SELECT
  ca.AlertID,
  rp.Name          AS Project_Name,
  ca.Parameter,
  ca.Limit_Value,
  ca.Actual_Value,
  ROUND(((ca.Actual_Value - CAST(ca.Limit_Value AS DECIMAL(10,2))) /
         NULLIF(ABS(CAST(ca.Limit_Value AS DECIMAL(10,2))), 0)) * 100, 1)
                   AS Exceeded_By_Pct,
  ca.Exceeded_By,
  ca.Alert_Level,
  ca.MongoDB_DocID,
  ca.Created_At
FROM Compliance_Alerts ca
JOIN Road_Projects rp ON ca.ProjectID = rp.ProjectID
WHERE ca.Resolved = FALSE
ORDER BY ca.Alert_Level DESC, ca.Created_At DESC;

-- View 2: Total environmental spending per project
CREATE OR REPLACE VIEW v_Budget_Spending AS
SELECT
  rp.Name            AS Project_Name,
  rp.Budget_USD,
  COALESCE(SUM(bl.Amount_USD), 0) AS Spent_USD,
  ROUND(COALESCE(SUM(bl.Amount_USD), 0) / rp.Budget_USD * 100, 2)
                     AS Spent_Pct
FROM Road_Projects rp
LEFT JOIN Budget_Log bl ON rp.ProjectID = bl.ProjectID
GROUP BY rp.ProjectID, rp.Name, rp.Budget_USD
ORDER BY Spent_Pct DESC;

-- View 3: Inspector workload summary
CREATE OR REPLACE VIEW v_Inspector_Workload AS
SELECT
  i.Full_Name,
  i.Department,
  i.Status,
  COUNT(DISTINCT ia.ProjectID) AS Assigned_Projects,
  SUM(ia.Visit_Count)          AS Total_Visits
FROM Inspectors i
LEFT JOIN Inspection_Assignments ia ON i.InspectorID = ia.InspectorID
GROUP BY i.InspectorID, i.Full_Name, i.Department, i.Status
ORDER BY Total_Visits DESC;


-- ============================================================
-- STORED PROCEDURES
-- ============================================================

DELIMITER $$

-- Procedure 1: Add a new compliance alert
CREATE PROCEDURE sp_AddAlert(
  IN  p_ProjectID   INT,
  IN  p_Parameter   VARCHAR(80),
  IN  p_LimitVal    VARCHAR(50),
  IN  p_ActualVal   DECIMAL(12,4),
  IN  p_ExceededBy  VARCHAR(20),
  IN  p_Level       ENUM('Critical','Warning'),
  IN  p_MongoDocID  VARCHAR(50)
)
BEGIN
  INSERT INTO Compliance_Alerts
    (ProjectID, Parameter, Limit_Value, Actual_Value, Exceeded_By, Alert_Level, MongoDB_DocID)
  VALUES
    (p_ProjectID, p_Parameter, p_LimitVal, p_ActualVal, p_ExceededBy, p_Level, p_MongoDocID);
  SELECT LAST_INSERT_ID() AS New_AlertID;
END$$

-- Procedure 2: Resolve an alert (mark as resolved)
CREATE PROCEDURE sp_ResolveAlert(IN p_AlertID INT)
BEGIN
  UPDATE Compliance_Alerts
  SET    Resolved = TRUE, Resolved_At = NOW()
  WHERE  AlertID = p_AlertID;
  SELECT ROW_COUNT() AS Rows_Updated;
END$$

-- Procedure 3: Suspend a project and log a penalty fee (TRANSACTION)
CREATE PROCEDURE sp_SuspendProject(
  IN p_ProjectID INT,
  IN p_PenaltyFee DECIMAL(15,2)
)
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Suspension transaction failed — rolled back.';
  END;

  START TRANSACTION;
    UPDATE Road_Projects
    SET    Status = 'Suspended', Updated_At = NOW()
    WHERE  ProjectID = p_ProjectID;

    INSERT INTO Budget_Log (ProjectID, Description, Amount_USD, Category)
    VALUES (p_ProjectID, 'Emergency suspension fee', p_PenaltyFee, 'Penalty');
  COMMIT;
  SELECT 'Project suspended and penalty logged.' AS Result;
END$$

DELIMITER ;


-- ============================================================
-- TRIGGERS
-- ============================================================

DELIMITER $$

-- Trigger: Auto-set Alert_Level based on Exceeded_By percentage
-- (fires before insert so the level is always consistent)
CREATE TRIGGER trg_alert_level_before_insert
BEFORE INSERT ON Compliance_Alerts
FOR EACH ROW
BEGIN
  DECLARE pct DECIMAL(8,2);
  IF NEW.Actual_Value IS NOT NULL AND NEW.Limit_Value IS NOT NULL THEN
    SET pct = ((NEW.Actual_Value - CAST(NEW.Limit_Value AS DECIMAL(10,2)))
               / NULLIF(ABS(CAST(NEW.Limit_Value AS DECIMAL(10,2))), 0)) * 100;
    IF pct > 20 THEN
      SET NEW.Alert_Level = 'Critical';
    ELSEIF pct > 0 THEN
      SET NEW.Alert_Level = 'Warning';
    END IF;
  END IF;
END$$

DELIMITER ;


-- ============================================================
-- KEY SQL DEMONSTRATION QUERIES
-- (These match the SQL Demo page in the website)
-- ============================================================

-- 1. INNER JOIN: Projects with their legal limits
SELECT rp.Name AS Project, el.Parameter, el.Max_Allowed, el.Unit
FROM   Road_Projects rp
INNER JOIN Environmental_Limits el ON rp.ProjectID = el.ProjectID
ORDER BY rp.Name, el.Parameter;

-- 2. GROUP BY + HAVING: Projects with more than 2 limits
SELECT rp.Name, COUNT(el.LimitID) AS Limit_Count
FROM   Road_Projects rp
JOIN   Environmental_Limits el ON rp.ProjectID = el.ProjectID
GROUP  BY rp.ProjectID, rp.Name
HAVING Limit_Count > 2
ORDER  BY Limit_Count DESC;

-- 3. SUBQUERY: Projects above average budget
SELECT Name, Budget_USD
FROM   Road_Projects
WHERE  Budget_USD > (SELECT AVG(Budget_USD) FROM Road_Projects)
ORDER  BY Budget_USD DESC;

-- 4. CASE WHEN: Classify projects by budget size
SELECT Name, Budget_USD,
  CASE
    WHEN Budget_USD > 60000000 THEN 'Major Project'
    WHEN Budget_USD > 25000000 THEN 'Medium Project'
    ELSE                            'Small Project'
  END AS Project_Scale
FROM Road_Projects;

-- 5. EXISTS: Projects with at least one unresolved alert
SELECT rp.Name, rp.Status
FROM   Road_Projects rp
WHERE  EXISTS (
  SELECT 1 FROM Compliance_Alerts ca
  WHERE  ca.ProjectID = rp.ProjectID
    AND  ca.Resolved  = FALSE
);

-- 6. UNION: Active + planning projects action list
SELECT Name, Status, 'Needs Active Monitoring' AS Action
FROM   Road_Projects WHERE Status = 'Under_Construction'
UNION
SELECT Name, Status, 'Needs Initial Setup'
FROM   Road_Projects WHERE Status IN ('Planning', 'Approved')
ORDER  BY Status, Name;

-- 7. VIEW queries
SELECT * FROM v_Active_Alerts;
SELECT * FROM v_Budget_Spending;
SELECT * FROM v_Inspector_Workload;

-- 8. Call stored procedures
-- CALL sp_AddAlert(1, 'CO2_ppm', '400 ppm', 430.5, '+7.6%', 'Warning', 'mongo_doc_010');
-- CALL sp_ResolveAlert(1);
-- CALL sp_SuspendProject(6, 15000.00);

-- ============================================================
-- END OF SCRIPT
-- ============================================================
SELECT 'RoadGuard database setup complete!' AS Status;
