-- CampusPortalDB_Create.sql (auto-run by DbInitializer)
USE [master];
IF DB_ID(N'CampusPortalDB') IS NULL
BEGIN
    CREATE DATABASE [CampusPortalDB];
END
GO
USE [CampusPortalDB];
GO

-- Users
IF OBJECT_ID('Users') IS NULL
BEGIN
CREATE TABLE Users (
    UserId INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(150) NOT NULL,
    Email NVARCHAR(200) NOT NULL UNIQUE,
    PasswordHash NVARCHAR(256) NOT NULL,
    Role NVARCHAR(20) NOT NULL,
    Department NVARCHAR(100) NULL,
    CreatedAt DATETIME DEFAULT GETDATE()
);
END
GO

-- Complaints
IF OBJECT_ID('Complaints') IS NULL
BEGIN
CREATE TABLE Complaints (
    ComplaintId INT IDENTITY(1,1) PRIMARY KEY,
    Title NVARCHAR(200) NOT NULL,
    Description NVARCHAR(MAX) NOT NULL,
    Category NVARCHAR(100) NOT NULL,
    Department NVARCHAR(100) NULL,
    CreatedBy INT NOT NULL,
    RoleCreatedBy NVARCHAR(20) NOT NULL,
    AssignedTo INT NULL,
    Status NVARCHAR(50) NOT NULL DEFAULT 'Pending',
    Priority NVARCHAR(20) NOT NULL DEFAULT 'Normal',
    AttachmentPath NVARCHAR(255) NULL,
    Remarks NVARCHAR(MAX) NULL,
    CreatedAt DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_Complaints_Users FOREIGN KEY (CreatedBy) REFERENCES Users(UserId)
);
END
GO

-- ComplaintComments
IF OBJECT_ID('ComplaintComments') IS NULL
BEGIN
CREATE TABLE ComplaintComments (
    CommentId INT IDENTITY(1,1) PRIMARY KEY,
    ComplaintId INT NOT NULL,
    CommentBy INT NOT NULL,
    CommentText NVARCHAR(MAX) NOT NULL,
    CommentedAt DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_Comments_Complaints FOREIGN KEY (ComplaintId) REFERENCES Complaints(ComplaintId),
    CONSTRAINT FK_Comments_Users FOREIGN KEY (CommentBy) REFERENCES Users(UserId)
);
END
GO

-- LostFound
IF OBJECT_ID('LostFound') IS NULL
BEGIN
CREATE TABLE LostFound (
    ItemId INT IDENTITY(1,1) PRIMARY KEY,
    Title NVARCHAR(200) NOT NULL,
    Description NVARCHAR(MAX) NOT NULL,
    Location NVARCHAR(200),
    Type NVARCHAR(10) NOT NULL,
    ReportedBy INT NOT NULL,
    ContactInfo NVARCHAR(200),
    IsClaimed BIT DEFAULT 0,
    IsApproved BIT DEFAULT 1,
    CreatedAt DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_LostFound_Users FOREIGN KEY (ReportedBy) REFERENCES Users(UserId)
);
END
GO

-- Feedback
IF OBJECT_ID('Feedback') IS NULL
BEGIN
CREATE TABLE Feedback (
    FeedbackId INT IDENTITY(1,1) PRIMARY KEY,
    UserId INT NOT NULL,
    Facility NVARCHAR(100) NOT NULL,
    Rating TINYINT NOT NULL,
    Comments NVARCHAR(MAX),
    AdminReply NVARCHAR(MAX) NULL,
    CreatedAt DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_Feedback_Users FOREIGN KEY (UserId) REFERENCES Users(UserId)
);
END
GO

-- Resources
IF OBJECT_ID('Resources') IS NULL
BEGIN
CREATE TABLE Resources (
    ResourceId INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(150) NOT NULL,
    Location NVARCHAR(150) NULL,
    Capacity INT NULL,
    IsActive BIT DEFAULT 1
);
END
GO

-- Bookings
IF OBJECT_ID('Bookings') IS NULL
BEGIN
CREATE TABLE Bookings (
    BookingId INT IDENTITY(1,1) PRIMARY KEY,
    ResourceId INT NOT NULL,
    BookedBy INT NOT NULL,
    Title NVARCHAR(200) NOT NULL,
    Purpose NVARCHAR(300) NULL,
    StartDateTime DATETIME NOT NULL,
    EndDateTime DATETIME NOT NULL,
    Status NVARCHAR(50) NOT NULL DEFAULT 'Pending',
    AdminRemarks NVARCHAR(MAX) NULL,
    CreatedAt DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_Bookings_Resources FOREIGN KEY (ResourceId) REFERENCES Resources(ResourceId),
    CONSTRAINT FK_Bookings_Users FOREIGN KEY (BookedBy) REFERENCES Users(UserId)
);
END
GO

-- Seed admin and sample users/resources (if not existing)
IF NOT EXISTS (SELECT 1 FROM Users WHERE Email='admin@system.com')
BEGIN
INSERT INTO Users (FullName, Email, PasswordHash, Role, Department)
VALUES ('Global Admin', 'admin@system.com', 'e86f78a8a3caf0b60d8e74e5942aa6d86dc150cd3c03338aef25b7d2d7e3acc7', 'Admin', 'Administration');
END
GO

IF NOT EXISTS (SELECT 1 FROM Users WHERE Email='anita.sharma@college.edu')
BEGIN
INSERT INTO Users (FullName, Email, PasswordHash, Role, Department)
VALUES ('Dr. Anita Sharma', 'anita.sharma@college.edu', 'e86f78a8a3caf0b60d8e74e5942aa6d86dc150cd3c03338aef25b7d2d7e3acc7', 'Faculty', 'Computer Science');
END
GO

IF NOT EXISTS (SELECT 1 FROM Users WHERE Email='rajat@student.edu')
BEGIN
INSERT INTO Users (FullName, Email, PasswordHash, Role, Department)
VALUES ('Rajat Kumar', 'rajat@student.edu', 'e86f78a8a3caf0b60d8e74e5942aa6d86dc150cd3c03338aef25b7d2d7e3acc7', 'Student', 'Computer Science');
END
GO

IF NOT EXISTS (SELECT 1 FROM Resources WHERE Name='Lab A - Computer Lab')
BEGIN
INSERT INTO Resources (Name, Location, Capacity) VALUES
('Lab A - Computer Lab','Block 1 - Lab Wing',40),
('Seminar Hall 1','Main Building',150),
('Auditorium','Central Block',500),
('Classroom 101','Block A',60);
END
GO
