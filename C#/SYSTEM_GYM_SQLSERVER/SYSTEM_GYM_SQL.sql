-- ១. បង្កើត Database ថ្មី
CREATE DATABASE GymDB;
GO

USE GymDB;
GO

-- =========================================================
-- ២. បង្កើតតារាង USERS (សម្រាប់ Admin, Receptionist, Trainer)
-- =========================================================
CREATE TABLE Users (
    UserID INT IDENTITY(1,1) PRIMARY KEY,
    Username NVARCHAR(50) NOT NULL UNIQUE,
    PasswordHash NVARCHAR(255) NOT NULL, -- រក្សាទុក Password
    FullName NVARCHAR(100) NOT NULL,
    Role NVARCHAR(20) NOT NULL DEFAULT 'Receptionist' 
        CHECK (Role IN ('Admin', 'Receptionist', 'Trainer')),
    IsActive BIT DEFAULT 1,
    CreatedAt DATETIME DEFAULT GETDATE()
);

-- =========================================================
-- ៣. បង្កើតតារាង MEMBERS (ព័ត៌មានអតិថិជន + Account សម្រាប់ Login)
-- =========================================================
CREATE TABLE Members (
    MemberID INT IDENTITY(1,1) PRIMARY KEY,
    FirstName NVARCHAR(50) NOT NULL,
    LastName NVARCHAR(50) NOT NULL,
    Gender NVARCHAR(10) CHECK (Gender IN ('Male', 'Female', 'Other')),
    DateOfBirth DATE NULL,
    Phone NVARCHAR(20) NOT NULL,
    Email NVARCHAR(100) NULL,
    Address NVARCHAR(255) NULL,
    PhotoPath NVARCHAR(255) NULL,
    
    -- ព័ត៌មាន Login សម្រាប់ Customer/Member
    Username NVARCHAR(50) NULL UNIQUE,
    PasswordHash NVARCHAR(255) NULL,
    
    CreatedAt DATETIME DEFAULT GETDATE()
);

-- =========================================================
-- ៤. បង្កើតតារាង MEMBERSHIP PLANS (កញ្ចប់សេវាកម្ម Gym)
-- =========================================================
CREATE TABLE MembershipPlans (
    PlanID INT IDENTITY(1,1) PRIMARY KEY,
    PlanName NVARCHAR(50) NOT NULL,
    DurationMonths INT NOT NULL CHECK (DurationMonths > 0),
    Fee DECIMAL(10, 2) NOT NULL CHECK (Fee >= 0),
    Description NVARCHAR(255) NULL
);

-- =========================================================
-- ៥. បង្កើតតារាង SUBSCRIPTIONS (ការជាវកញ្ចប់របស់សមាជិក)
-- =========================================================
CREATE TABLE Subscriptions (
    SubscriptionID INT IDENTITY(1,1) PRIMARY KEY,
    MemberID INT NOT NULL,
    PlanID INT NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    Status NVARCHAR(20) DEFAULT 'Active' 
        CHECK (Status IN ('Active', 'Expired', 'Cancelled')),
        
    CONSTRAINT FK_Subscriptions_Members 
        FOREIGN KEY (MemberID) REFERENCES Members(MemberID) ON DELETE CASCADE,
    CONSTRAINT FK_Subscriptions_Plans 
        FOREIGN KEY (PlanID) REFERENCES MembershipPlans(PlanID)
);

-- =========================================================
-- ៦. បង្កើតតារាង ATTENDANCE (វត្តមានចូលហាត់ប្រចាំថ្ងៃ)
-- =========================================================
CREATE TABLE Attendance (
    AttendanceID INT IDENTITY(1,1) PRIMARY KEY,
    MemberID INT NOT NULL,
    CheckInTime DATETIME DEFAULT GETDATE(),
    
    CONSTRAINT FK_Attendance_Members 
        FOREIGN KEY (MemberID) REFERENCES Members(MemberID) ON DELETE CASCADE
);

-- =========================================================
-- ៧. បង្កើតតារាង PAYMENTS (ប្រវត្តិនៃការបង់ប្រាក់)
-- =========================================================
CREATE TABLE Payments (
    PaymentID INT IDENTITY(1,1) PRIMARY KEY,
    SubscriptionID INT NOT NULL,
    AmountPaid DECIMAL(10, 2) NOT NULL CHECK (AmountPaid >= 0),
    PaymentDate DATETIME DEFAULT GETDATE(),
    PaymentMethod NVARCHAR(30) DEFAULT 'Cash' 
        CHECK (PaymentMethod IN ('Cash', 'Credit Card', 'Bank Transfer', 'Other')),
        
    CONSTRAINT FK_Payments_Subscriptions 
        FOREIGN KEY (SubscriptionID) REFERENCES Subscriptions(SubscriptionID) ON DELETE CASCADE
);
GO

-- =========================================================
-- ៨. INDEXES (សម្រាប់ជួយឲ្យ Search / Query ដើរលឿន)
-- =========================================================
CREATE INDEX IX_Subscriptions_MemberID ON Subscriptions(MemberID);
CREATE INDEX IX_Attendance_MemberID ON Attendance(MemberID);
CREATE INDEX IX_Payments_SubscriptionID ON Payments(SubscriptionID);
GO

-- =========================================================
-- ៩. បញ្ចូល DATA គំរូ (SEED DATA)
-- =========================================================

-- បញ្ចូល Account សម្រាប់ Admin និង Staff
INSERT INTO Users (Username, PasswordHash, FullName, Role) VALUES
('admin', 'admin123', 'System Administrator', 'Admin'),
('staff', 'staff123', 'Gym Receptionist', 'Receptionist');

-- បញ្ចូលកញ្ចប់ Membership
INSERT INTO MembershipPlans (PlanName, DurationMonths, Fee, Description) VALUES 
('Monthly Pass', 1, 30.00, 'កញ្ចប់ហាត់ ១ខែ'),
('Quarterly Pass', 3, 80.00, 'កញ្ចប់ហាត់ ៣ខែ (បញ្ចុះតម្លៃ ១០%)'),
('Annual Membership', 12, 280.00, 'កញ្ចប់ហាត់ ១ឆ្នាំ (ថែម Locker ឥតគិតថ្លៃ)');

-- បញ្ចូល អតិថិជនគំរូ (មាន Account Login ខ្លួនឯង)
INSERT INTO Members (FirstName, LastName, Gender, Phone, Email, Username, PasswordHash) VALUES
('Sok', 'Dara', 'Male', '012345678', 'dara@gmail.com', 'dara123', 'user123'),
('Keo', 'Reaksmey', 'Female', '098765432', 'bopha@gmail.com', 'reaksmey123', 'user123');

-- បញ្ចូល Subscription គំរូឲ្យអតិថិជន Sok Dara
INSERT INTO Subscriptions (MemberID, PlanID, StartDate, EndDate, Status) VALUES
(1, 1, GETDATE(), DATEADD(month, 1, GETDATE()), 'Active');

-- បញ្ចូល Payment គំរូ
INSERT INTO Payments (SubscriptionID, AmountPaid, PaymentMethod) VALUES
(1, 30.00, 'Cash');
GO

SELECT UserID, Username, FullName, Role 
FROM Users 
WHERE Username = 'admin' AND PasswordHash = 'admin123' AND IsActive = 1;

SELECT MemberID, FirstName, LastName, Phone, Email 
FROM Members 
WHERE Username = 'dara123' AND PasswordHash = 'user123';

