/* ------------------------------------------------------------------
   Wedgewood Pacific – SQL Server build (with FKs)
   - Creates DB, tables, FK constraints, helpful indexes
   - Seeds data with trimmed department names (so FKs validate)
   - Safe to re-run: drops tables in dependency order first
------------------------------------------------------------------- */

IF DB_ID(N'wedgewoodpacific') IS NULL
    CREATE DATABASE wedgewoodpacific;
GO
USE wedgewoodpacific;
GO

/* Drop existing tables in dependency order */
IF OBJECT_ID(N'dbo.[COMPUTER_ASSIGNMENT]', 'U') IS NOT NULL DROP TABLE dbo.[COMPUTER_ASSIGNMENT];
IF OBJECT_ID(N'dbo.[ASSIGNMENT]', 'U')         IS NOT NULL DROP TABLE dbo.[ASSIGNMENT];
IF OBJECT_ID(N'dbo.[COMPUTER]', 'U')           IS NOT NULL DROP TABLE dbo.[COMPUTER];
IF OBJECT_ID(N'dbo.[PROJECT]', 'U')            IS NOT NULL DROP TABLE dbo.[PROJECT];
IF OBJECT_ID(N'dbo.[EMPLOYEE]', 'U')           IS NOT NULL DROP TABLE dbo.[EMPLOYEE];
IF OBJECT_ID(N'dbo.[DEPARTMENT]', 'U')         IS NOT NULL DROP TABLE dbo.[DEPARTMENT];
GO

/* =========================
   Tables
   ========================= */

CREATE TABLE dbo.[DEPARTMENT] (
    DepartmentName   VARCHAR(35)  NOT NULL,
    BudgetCode       VARCHAR(30)  NULL,
    OfficeNumber     VARCHAR(15)  NOT NULL,
    DepartmentPhone  VARCHAR(12)  NOT NULL,
    CONSTRAINT PK_DEPARTMENT PRIMARY KEY (DepartmentName)
);

CREATE TABLE dbo.[EMPLOYEE] (
    EmployeeNumber  INT            NOT NULL IDENTITY(1,1),
    FirstName       VARCHAR(25)    NOT NULL,
    LastName        VARCHAR(25)    NOT NULL,
    Department      VARCHAR(35)    NULL,     -- FK to DEPARTMENT.DepartmentName
    Position        VARCHAR(35)    NULL,
    Supervisor      INT            NULL,     -- self-FK to EMPLOYEE.EmployeeNumber
    OfficePhone     VARCHAR(12)    NULL,
    EmailAddress    VARCHAR(100)   NOT NULL,
    CONSTRAINT PK_EMPLOYEE PRIMARY KEY (EmployeeNumber)
)
;
ALTER TABLE dbo.[EMPLOYEE] WITH CHECK
ADD CONSTRAINT [FK_EMPLOYEE_SUPERVISOR]
FOREIGN KEY ([Supervisor]) REFERENCES dbo.[EMPLOYEE]([EmployeeNumber]) ON DELETE NO ACTION ON UPDATE NO ACTION;

CREATE TABLE dbo.[PROJECT] (
    ProjectID     INT            NOT NULL,
    ProjectName   VARCHAR(50)    NOT NULL,
    Department    VARCHAR(35)    NOT NULL,   -- FK to DEPARTMENT.DepartmentName
    MaxHours      DECIMAL(9,2)   NOT NULL,
    StartDate     DATETIME2(0)   NULL,
    EndDate       DATETIME2(0)   NULL,
    CONSTRAINT PK_PROJECT PRIMARY KEY (ProjectID)
);

CREATE TABLE dbo.[COMPUTER] (
    SerialNumber    INT            NOT NULL,
    Make            VARCHAR(12)    NOT NULL,
    Model           VARCHAR(24)    NOT NULL,
    ProcessorType   VARCHAR(24)    NULL,
    ProcessorSpeed  DECIMAL(4,1)   NOT NULL,  -- e.g., 3.5
    MainMemory      VARCHAR(15)    NOT NULL,
    DiskSize        VARCHAR(15)    NOT NULL,
    CONSTRAINT PK_COMPUTER PRIMARY KEY (SerialNumber)
);

CREATE TABLE dbo.[ASSIGNMENT] (
    ProjectID       INT           NOT NULL,  -- FK to PROJECT.ProjectID
    EmployeeNumber  INT           NOT NULL,  -- FK to EMPLOYEE.EmployeeNumber
    HoursWorked     DECIMAL(9,2)  NULL,
    CONSTRAINT PK_ASSIGNMENT PRIMARY KEY (ProjectID, EmployeeNumber)
);

CREATE TABLE dbo.[COMPUTER_ASSIGNMENT] (
    SerialNumber     INT            NOT NULL, -- FK to COMPUTER.SerialNumber
    EmployeeNumber   INT            NOT NULL, -- FK to EMPLOYEE.EmployeeNumber
    DateAssigned     DATETIME2(0)   NOT NULL,
    DateReassigned   DATETIME2(0)   NULL,
    CONSTRAINT PK_COMPUTER_ASSIGNMENT PRIMARY KEY (SerialNumber, EmployeeNumber, DateAssigned)
);
GO

/* =========================
   Foreign Keys
   ========================= */

ALTER TABLE dbo.[PROJECT] WITH CHECK
ADD CONSTRAINT FK_PROJECT_DEPARTMENT
    FOREIGN KEY (Department) REFERENCES dbo.[DEPARTMENT](DepartmentName);

ALTER TABLE dbo.[ASSIGNMENT] WITH CHECK
ADD CONSTRAINT FK_ASSIGNMENT_EMPLOYEE
    FOREIGN KEY (EmployeeNumber) REFERENCES dbo.[EMPLOYEE](EmployeeNumber);

ALTER TABLE dbo.[ASSIGNMENT] WITH CHECK
ADD CONSTRAINT FK_ASSIGNMENT_PROJECT
    FOREIGN KEY (ProjectID) REFERENCES dbo.[PROJECT](ProjectID);

ALTER TABLE dbo.[COMPUTER_ASSIGNMENT] WITH CHECK
ADD CONSTRAINT FK_COMP_ASSIGNMENT_COMPUTER
    FOREIGN KEY (SerialNumber) REFERENCES dbo.[COMPUTER](SerialNumber);

ALTER TABLE dbo.[COMPUTER_ASSIGNMENT] WITH CHECK
ADD CONSTRAINT FK_COMP_ASSIGNMENT_EMPLOYEE
    FOREIGN KEY (EmployeeNumber) REFERENCES dbo.[EMPLOYEE](EmployeeNumber);
GO

/* Helpful supporting indexes (optional but nice for lookups/joins) */
CREATE INDEX IX_DEPARTMENT_BudgetCode        ON dbo.[DEPARTMENT](BudgetCode);
CREATE INDEX IX_EMPLOYEE_Department          ON dbo.[EMPLOYEE](Department);
CREATE INDEX IX_EMPLOYEE_Supervisor          ON dbo.[EMPLOYEE](Supervisor);
CREATE INDEX IX_ASSIGNMENT_EmployeeNumber    ON dbo.[ASSIGNMENT](EmployeeNumber);
CREATE INDEX IX_ASSIGNMENT_ProjectID         ON dbo.[ASSIGNMENT](ProjectID);
CREATE INDEX IX_PROJECT_Department           ON dbo.[PROJECT](Department);
GO

/* =========================
   Seed Data (trimmed values)
   ========================= */

INSERT INTO dbo.[DEPARTMENT] (DepartmentName, BudgetCode, OfficeNumber, DepartmentPhone) VALUES
('Accounting','BC-500-10','BLDG01-120','360-285-8405'),
('Administration','BC-100-10','BLDG01-210','360-285-8100'),
('Finance','BC-400-10','BLDG01-110','360-285-8400'),
('Human Resources','BC-300-10','BLDG01-230','360-285-8300'),
('InfoSystems','BC-700-10','BLDG02-210','360-285-8600'),
('Legal','BC-200-10','BLDG01-220','360-285-8200'),
('Sales and Marketing','BC-600-10','BLDG01-250','360-285-8500'),
('Production','BC-900-10','BLDG02-110','360-285-8800'),
('Research and Development','BC-800-10','BLDG02-250','360-285-8700'),
('Testing',NULL,'BLDG02-250','360-285-8701');

-- EMPLOYEE uses IDENTITY; enable explicit insert to preserve given IDs
SET IDENTITY_INSERT dbo.[EMPLOYEE] ON;
INSERT INTO dbo.[EMPLOYEE] (EmployeeNumber, FirstName, LastName, Department, Position, Supervisor, OfficePhone, EmailAddress) VALUES
(1,'Mary','Jacobs','Administration','CEO',NULL,'360-285-8110','Mary.Jacobs@WP.com'),
(2,'Rosalie','Jackson','Administration','Admin Assistant',1,'360-285-8120','Rosalie.Jackson@WP.com'),
(3,'Richard','Bandalone','Legal','Attorney',1,'360-285-8210','Richard.Banalone@WP.com'),
(4,'George','Smith','Human Resources','HR3',1,'360-285-8310','George.Smith@WP.com'),
(5,'Alan','Adams','Human Resources','HR1',4,'360-285-8320','Alan.Adams@WP.com'),
(6,'Ken','Evans','Finance','CFO',1,'360-285-8410','Ken.Evans@WP.com'),
(7,'Mary','Abernathy','Finance','FA3',6,'360-285-8420','Mary.Abernathy@WP.com'),
(8,'Tom','Caruthers','Accounting','FA2',6,'360-285-8430','Tom.Caruthers@WP.com'),
(9,'Heather','Jones','Accounting','FA2',6,'360-285-8440','Heather.Jones@WP.com'),
(10,'Ken','Numoto','Sales and Marketing','SM3',1,'360-285-8510','Ken.Numoto@WP.com'),
(11,'Linda','Granger','Sales and Marketing','SM2',10,'360-285-8520','Linda.Granger@WP.com'),
(12,'James','Nestor','InfoSystems','CIO',1,'360-285-8610','James.Nestor@WP.com'),
(13,'Rick','Brown','InfoSystems','IS2',12,NULL,'Rick.Brown@WP.com'),
(14,'Mike','Nguyen','Research and Development','CTO',1,'360-285-8710','Mike.Nguyen@WP.com'),
(15,'Jason','Sleeman','Research and Development','RD3',14,'360-285-8720','Jason.Sleeman@WP.com'),
(16,'Mary','Smith','Production','OPS3',1,'360-285-8810','Mary.Smith@WP.com'),
(17,'Tom','Jackson','Production','OPS2',16,'360-285-8820','Tom.Jackson@WP.com'),
(18,'George','Jones','Production','OPS2',17,'360-285-8830','George.Jones@WP.com'),
(19,'Julia','Hayakawa','Production','OPS1',17,NULL,'Julia.Hayakawa.WP.com'),
(20,'Sam','Stewart','Production','OPS1',17,NULL,'Sam.Stewart.WP.com'),
(21,'Jack','Bauer',NULL,'Spec',NULL,NULL,'jack.bauer@wp.com');
SET IDENTITY_INSERT dbo.[EMPLOYEE] OFF;

INSERT INTO dbo.[PROJECT] (ProjectID, ProjectName, Department, MaxHours, StartDate, EndDate) VALUES
(1000,'2019 Q3 Production Plan','Production',100,'2019-05-10 00:00:00','2019-06-15 00:00:00'),
(1100,'2019 Q3 Marketing Plan','Sales and Marketing',135,'2019-05-10 00:00:00','2019-06-15 00:00:00'),
(1200,'2019 Q3 Portfolio Analysis','Finance',120,'2019-07-05 00:00:00','2019-07-25 00:00:00'),
(1300,'2019 Q3 Tax Preparation','Accounting',145,'2019-08-10 00:00:00','2019-10-15 00:00:00'),
(1400,'2019 Q4 Production Plan','Production',100,'2019-08-10 00:00:00','2019-09-15 00:00:00'),
(1500,'2019 Q4 Marketing Plan','Sales and Marketing',135,'2019-08-10 00:00:00','2019-09-15 00:00:00'),
(1600,'2019 Q4 Portfolio Analysis','Finance',140,'2019-10-05 00:00:00',NULL);

INSERT INTO dbo.[COMPUTER] (SerialNumber, Make, Model, ProcessorType, ProcessorSpeed, MainMemory, DiskSize) VALUES
(9871234,'HP','ProDesk 600 G3','Intel i5-7600',3.5,'16.0 GBytes','1.0 TBytes'),
(9871235,'HP','ProDesk 600 G3','Intel i5-7600',3.5,'16.0 GBytes','1.0 TBytes'),
(9871236,'HP','ProDesk 600 G3','Intel i5-7600',3.5,'16.0 GBytes','1.0 TBytes'),
(9871237,'HP','ProDesk 600 G3','Intel i5-7600',3.5,'16.0 GBytes','1.0 TBytes'),
(9871238,'HP','ProDesk 600 G3','Intel i5-7600',3.5,'16.0 GBytes','1.0 TBytes'),
(9871239,'HP','ProDesk 600 G3','Intel i5-7600',3.5,'16.0 GBytes','1.0 TBytes'),
(9871240,'HP','ProDesk 600 G3','Intel i5-7600',3.5,'16.0 GBytes','1.0 TBytes'),
(9871241,'HP','ProDesk 600 G3','Intel i5-7600',3.5,'16.0 GBytes','1.0 TBytes'),
(9871242,'HP','ProDesk 600 G3','Intel i5-7600',3.5,'16.0 GBytes','1.0 TBytes'),
(9871243,'HP','ProDesk 600 G3','Intel i5-7600',3.5,'16.0 GBytes','1.0 TBytes'),
(6541001,'Dell','OptiPlex 7060','Intel i7-8700',3.6,'32.0 GBytes','2.0 TBytes'),
(6541002,'Dell','OptiPlex 7060','Intel i7-8700',3.6,'32.0 GBytes','2.0 TBytes'),
(6541003,'Dell','OptiPlex 7060','Intel i7-8700',3.6,'32.0 GBytes','2.0 TBytes'),
(6541004,'Dell','OptiPlex 7060','Intel i7-8700',3.6,'32.0 GBytes','2.0 TBytes'),
(6541005,'Dell','OptiPlex 7060','Intel i7-8700',3.6,'32.0 GBytes','2.0 TBytes'),
(6541006,'Dell','OptiPlex 7060','Intel i7-8700',3.6,'32.0 GBytes','2.0 TBytes'),
(6541007,'Dell','OptiPlex 7060','Intel i7-8700',3.6,'32.0 GBytes','2.0 TBytes'),
(6541008,'Dell','OptiPlex 7060','Intel i7-8700',3.6,'32.0 GBytes','2.0 TBytes'),
(6541009,'Dell','OptiPlex 7060','Intel i7-8700',3.6,'32.0 GBytes','2.0 TBytes'),
(6541010,'Dell','OptiPlex 7060','Intel i7-8700',3.6,'32.0 GBytes','2.0 TBytes');

INSERT INTO dbo.[COMPUTER_ASSIGNMENT] (SerialNumber, EmployeeNumber, DateAssigned, DateReassigned) VALUES
(9871234,12,'2019-09-15 00:00:00','2019-10-21 00:00:00'),
(9871235,13,'2019-09-15 00:00:00','2019-10-21 00:00:00'),
(9871236,14,'2019-09-15 00:00:00','2019-10-21 00:00:00'),
(9871237,15,'2019-09-15 00:00:00','2019-10-21 00:00:00'),
(9871238,6 ,'2019-09-15 00:00:00','2019-10-21 00:00:00'),
(9871239,7 ,'2019-09-15 00:00:00','2019-10-21 00:00:00'),
(9871240,8 ,'2019-09-15 00:00:00','2019-10-21 00:00:00'),
(9871241,9 ,'2019-09-15 00:00:00','2019-10-21 00:00:00'),
(9871242,16,'2019-09-15 00:00:00','2019-10-21 00:00:00'),
(9871243,17,'2019-09-15 00:00:00','2019-10-21 00:00:00'),
(6541001,12,'2019-10-21 00:00:00',NULL),
(6541002,13,'2019-10-21 00:00:00',NULL),
(6541003,14,'2019-10-21 00:00:00',NULL),
(6541004,15,'2019-10-21 00:00:00',NULL),
(6541005,6 ,'2019-10-21 00:00:00',NULL),
(6541006,7 ,'2019-10-21 00:00:00',NULL),
(6541007,8 ,'2019-10-21 00:00:00',NULL),
(6541008,9 ,'2019-10-21 00:00:00',NULL),
(6541009,16,'2019-10-21 00:00:00',NULL),
(6541010,17,'2019-10-21 00:00:00',NULL),
(9871234,1 ,'2019-10-21 00:00:00',NULL),
(9871235,2 ,'2019-10-21 00:00:00',NULL),
(9871236,3 ,'2019-10-21 00:00:00',NULL),
(9871237,4 ,'2019-10-21 00:00:00',NULL),
(9871238,5 ,'2019-10-21 00:00:00',NULL),
(9871239,10,'2019-10-21 00:00:00',NULL),
(9871240,11,'2019-10-21 00:00:00',NULL),
(9871241,18,'2019-10-21 00:00:00',NULL),
(9871242,19,'2019-10-21 00:00:00',NULL),
(9871243,20,'2019-10-21 00:00:00',NULL);

INSERT INTO dbo.[ASSIGNMENT] (ProjectID, EmployeeNumber, HoursWorked) VALUES
(1000,1,30),(1000,6,50),(1000,10,50),(1000,16,75),(1000,17,75),
(1100,1,30),(1100,6,75),(1100,10,55),(1100,11,55),
(1200,3,20),(1200,6,40),(1200,7,45),(1200,8,45),
(1300,3,25),(1300,6,40),(1300,8,50),(1300,9,50),
(1400,1,30),(1400,6,50),(1400,10,50),(1400,16,75),(1400,17,75),
(1500,1,30),(1500,6,75),(1500,10,55),(1500,11,55),
(1600,3,20),(1600,6,40),(1600,7,45),(1600,8,45);
GO

/* Quick verification: list FKs */
SELECT fk.name AS FK_Name,
       OBJECT_SCHEMA_NAME(fk.parent_object_id) + '.' + OBJECT_NAME(fk.parent_object_id) AS [Table],
       OBJECT_SCHEMA_NAME(fk.referenced_object_id) + '.' + OBJECT_NAME(fk.referenced_object_id) AS [References]
FROM sys.foreign_keys fk
ORDER BY [Table], FK_Name;
