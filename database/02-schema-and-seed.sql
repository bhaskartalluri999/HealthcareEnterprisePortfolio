USE HealthcarePortfolio;
GO

IF OBJECT_ID('dbo.Payments','U') IS NOT NULL DROP TABLE dbo.Payments;
IF OBJECT_ID('dbo.ClaimDetails','U') IS NOT NULL DROP TABLE dbo.ClaimDetails;
IF OBJECT_ID('dbo.Claims','U') IS NOT NULL DROP TABLE dbo.Claims;
IF OBJECT_ID('dbo.Providers','U') IS NOT NULL DROP TABLE dbo.Providers;
IF OBJECT_ID('dbo.Members','U') IS NOT NULL DROP TABLE dbo.Members;
IF OBJECT_ID('dbo.EtlErrorLog','U') IS NOT NULL DROP TABLE dbo.EtlErrorLog;
IF OBJECT_ID('dbo.EtlBatchLog','U') IS NOT NULL DROP TABLE dbo.EtlBatchLog;
GO

CREATE TABLE dbo.Members (
    MemberId int IDENTITY(1,1) CONSTRAINT PK_Members PRIMARY KEY,
    MemberNumber varchar(20) NOT NULL CONSTRAINT UQ_Members_MemberNumber UNIQUE,
    FirstName nvarchar(80) NOT NULL,
    LastName nvarchar(80) NOT NULL,
    DateOfBirth date NULL,
    IsActive bit NOT NULL CONSTRAINT DF_Members_IsActive DEFAULT(1),
    CreatedAt datetime2(0) NOT NULL CONSTRAINT DF_Members_CreatedAt DEFAULT SYSUTCDATETIME()
);

CREATE TABLE dbo.Providers (
    ProviderId int IDENTITY(1,1) CONSTRAINT PK_Providers PRIMARY KEY,
    Npi varchar(10) NOT NULL CONSTRAINT UQ_Providers_Npi UNIQUE,
    ProviderName nvarchar(160) NOT NULL,
    Specialty nvarchar(100) NULL,
    IsActive bit NOT NULL CONSTRAINT DF_Providers_IsActive DEFAULT(1)
);

CREATE TABLE dbo.Claims (
    ClaimId bigint IDENTITY(1,1) CONSTRAINT PK_Claims PRIMARY KEY,
    ClaimNumber varchar(30) NOT NULL CONSTRAINT UQ_Claims_ClaimNumber UNIQUE,
    MemberId int NOT NULL,
    ProviderId int NOT NULL,
    ClaimDate date NOT NULL,
    ReceivedAt datetime2(0) NOT NULL CONSTRAINT DF_Claims_ReceivedAt DEFAULT SYSUTCDATETIME(),
    ClaimStatus varchar(20) NOT NULL,
    CONSTRAINT FK_Claims_Members FOREIGN KEY(MemberId) REFERENCES dbo.Members(MemberId),
    CONSTRAINT FK_Claims_Providers FOREIGN KEY(ProviderId) REFERENCES dbo.Providers(ProviderId),
    CONSTRAINT CK_Claims_Status CHECK(ClaimStatus IN ('Pending','Approved','Rejected','Paid'))
);

CREATE TABLE dbo.ClaimDetails (
    ClaimDetailId bigint IDENTITY(1,1) CONSTRAINT PK_ClaimDetails PRIMARY KEY,
    ClaimId bigint NOT NULL,
    ProcedureCode varchar(12) NOT NULL,
    BilledAmount decimal(12,2) NOT NULL,
    AllowedAmount decimal(12,2) NOT NULL,
    PaidAmount decimal(12,2) NOT NULL,
    CONSTRAINT FK_ClaimDetails_Claims FOREIGN KEY(ClaimId) REFERENCES dbo.Claims(ClaimId),
    CONSTRAINT CK_ClaimDetails_Amounts CHECK(BilledAmount >= 0 AND AllowedAmount >= 0 AND PaidAmount >= 0)
);

CREATE TABLE dbo.Payments (
    PaymentId bigint IDENTITY(1,1) CONSTRAINT PK_Payments PRIMARY KEY,
    ClaimId bigint NOT NULL,
    PaymentDate date NOT NULL,
    PaymentAmount decimal(12,2) NOT NULL,
    PaymentStatus varchar(20) NOT NULL,
    CONSTRAINT FK_Payments_Claims FOREIGN KEY(ClaimId) REFERENCES dbo.Claims(ClaimId)
);

CREATE TABLE dbo.EtlBatchLog (
    BatchId bigint IDENTITY(1,1) PRIMARY KEY,
    SourceName nvarchar(100) NOT NULL,
    StartedAt datetime2(0) NOT NULL DEFAULT SYSUTCDATETIME(),
    CompletedAt datetime2(0) NULL,
    RowsRead int NOT NULL DEFAULT 0,
    RowsInserted int NOT NULL DEFAULT 0,
    RowsRejected int NOT NULL DEFAULT 0,
    BatchStatus varchar(20) NOT NULL DEFAULT 'Running',
    ErrorMessage nvarchar(2000) NULL
);

CREATE TABLE dbo.EtlErrorLog (
    EtlErrorId bigint IDENTITY(1,1) PRIMARY KEY,
    BatchId bigint NULL,
    SourceRow nvarchar(max) NULL,
    ErrorMessage nvarchar(2000) NOT NULL,
    CreatedAt datetime2(0) NOT NULL DEFAULT SYSUTCDATETIME()
);
GO

INSERT dbo.Members(MemberNumber,FirstName,LastName,DateOfBirth) VALUES
('M10001','Jordan','Lee','1980-04-12'),
('M10002','Taylor','Morgan','1975-09-23'),
('M10003','Casey','Patel','1990-01-05'),
('M10004','Avery','Brooks','1988-11-17');

INSERT dbo.Providers(Npi,ProviderName,Specialty) VALUES
('1234567890','Northside Family Clinic','Family Medicine'),
('2345678901','Lakeside Cardiology','Cardiology'),
('3456789012','Metro Orthopedics','Orthopedics');

INSERT dbo.Claims(ClaimNumber,MemberId,ProviderId,ClaimDate,ClaimStatus) VALUES
('CLM-100001',1,1,'2026-01-05','Paid'),
('CLM-100002',1,2,'2026-01-18','Approved'),
('CLM-100003',2,1,'2026-02-03','Pending'),
('CLM-100004',3,3,'2026-02-11','Rejected'),
('CLM-100005',4,2,'2026-03-02','Paid');

INSERT dbo.ClaimDetails(ClaimId,ProcedureCode,BilledAmount,AllowedAmount,PaidAmount) VALUES
(1,'99213',180,120,120),(1,'80053',90,55,55),
(2,'93000',250,175,0),(3,'99214',220,140,0),
(4,'73562',300,190,0),(5,'93010',160,110,110);

INSERT dbo.Payments(ClaimId,PaymentDate,PaymentAmount,PaymentStatus) VALUES
(1,'2026-01-25',175,'Completed'),(5,'2026-03-15',110,'Completed');
GO
