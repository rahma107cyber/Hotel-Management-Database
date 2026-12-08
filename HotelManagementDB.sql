-- Hotel Management Database
-- Microsoft SQL Server (T-SQL)
-- Fictional sample data for learning purposes only.

IF DB_ID(N'HotelManagementDB') IS NULL
    CREATE DATABASE HotelManagementDB;
GO
USE HotelManagementDB;
GO

DROP TABLE IF EXISTS Payments;
DROP TABLE IF EXISTS Reservations;
DROP TABLE IF EXISTS Guests;
DROP TABLE IF EXISTS Rooms;
DROP TABLE IF EXISTS Hotels;
GO

CREATE TABLE Hotels (
    HotelID INT IDENTITY(1,1) PRIMARY KEY,
    HotelName NVARCHAR(100) NOT NULL,
    City NVARCHAR(80) NOT NULL,
    Phone NVARCHAR(25) NULL
);

CREATE TABLE Rooms (
    RoomID INT IDENTITY(1,1) PRIMARY KEY,
    HotelID INT NOT NULL,
    RoomNumber NVARCHAR(10) NOT NULL,
    RoomType NVARCHAR(40) NOT NULL,
    PricePerNight DECIMAL(10,2) NOT NULL CHECK (PricePerNight >= 0),
    RoomStatus NVARCHAR(20) NOT NULL DEFAULT 'Available'
        CHECK (RoomStatus IN ('Available', 'Maintenance', 'Inactive')),
    CONSTRAINT FK_Rooms_Hotels FOREIGN KEY (HotelID) REFERENCES Hotels(HotelID),
    CONSTRAINT UQ_Room_Hotel_Number UNIQUE (HotelID, RoomNumber)
);

CREATE TABLE Guests (
    GuestID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(120) NOT NULL,
    Email NVARCHAR(120) NULL,
    Phone NVARCHAR(25) NULL
);

CREATE TABLE Reservations (
    ReservationID INT IDENTITY(1,1) PRIMARY KEY,
    GuestID INT NOT NULL,
    RoomID INT NOT NULL,
    CheckInDate DATE NOT NULL,
    CheckOutDate DATE NOT NULL,
    ReservationStatus NVARCHAR(20) NOT NULL DEFAULT 'Confirmed'
        CHECK (ReservationStatus IN ('Pending', 'Confirmed', 'Cancelled', 'Completed')),
    CONSTRAINT FK_Reservations_Guests FOREIGN KEY (GuestID) REFERENCES Guests(GuestID),
    CONSTRAINT FK_Reservations_Rooms FOREIGN KEY (RoomID) REFERENCES Rooms(RoomID),
    CONSTRAINT CK_Reservation_Dates CHECK (CheckOutDate > CheckInDate)
);

CREATE TABLE Payments (
    PaymentID INT IDENTITY(1,1) PRIMARY KEY,
    ReservationID INT NOT NULL,
    PaymentDate DATE NOT NULL,
    Amount DECIMAL(10,2) NOT NULL CHECK (Amount >= 0),
    PaymentMethod NVARCHAR(30) NOT NULL
        CHECK (PaymentMethod IN ('Cash', 'Card', 'Bank Transfer')),
    PaymentStatus NVARCHAR(20) NOT NULL DEFAULT 'Paid'
        CHECK (PaymentStatus IN ('Pending', 'Paid', 'Refunded')),
    CONSTRAINT FK_Payments_Reservations FOREIGN KEY (ReservationID)
        REFERENCES Reservations(ReservationID)
);
GO

INSERT INTO Hotels (HotelName, City, Phone) VALUES
(N'Sea View Hotel', N'Alexandria', '03-5550101'),
(N'Garden Palace', N'Cairo', '02-5550202');

INSERT INTO Rooms (HotelID, RoomNumber, RoomType, PricePerNight, RoomStatus) VALUES
(1, '101', 'Single', 900.00, 'Available'),
(1, '102', 'Double', 1400.00, 'Available'),
(1, '201', 'Suite', 2500.00, 'Maintenance'),
(2, '11', 'Single', 1100.00, 'Available'),
(2, '12', 'Double', 1650.00, 'Available');

INSERT INTO Guests (FullName, Email, Phone) VALUES
(N'Ahmed Ali', 'ahmed.example@email.com', '01000000001'),
(N'Mona Hassan', 'mona.example@email.com', '01000000002'),
(N'Omar Samy', 'omar.example@email.com', '01000000003');

INSERT INTO Reservations
(GuestID, RoomID, CheckInDate, CheckOutDate, ReservationStatus) VALUES
(1, 1, '2026-12-10', '2026-12-13', 'Confirmed'),
(2, 2, '2026-12-15', '2026-12-17', 'Pending'),
(3, 4, '2026-12-05', '2026-12-07', 'Completed');

INSERT INTO Payments
(ReservationID, PaymentDate, Amount, PaymentMethod, PaymentStatus) VALUES
(1, '2026-12-08', 2700.00, 'Card', 'Paid'),
(2, '2026-12-08', 500.00, 'Cash', 'Pending'),
(3, '2026-12-05', 2200.00, 'Bank Transfer', 'Paid');
GO

-- 1. List all hotels and their rooms.
SELECT h.HotelName, h.City, r.RoomNumber, r.RoomType, r.PricePerNight, r.RoomStatus
FROM Hotels AS h
INNER JOIN Rooms AS r ON r.HotelID = h.HotelID
ORDER BY h.HotelName, r.RoomNumber;

-- 2. Show reservations with guest and room details.
SELECT rs.ReservationID, g.FullName, h.HotelName, r.RoomNumber,
       rs.CheckInDate, rs.CheckOutDate, rs.ReservationStatus
FROM Reservations AS rs
JOIN Guests AS g ON g.GuestID = rs.GuestID
JOIN Rooms AS r ON r.RoomID = rs.RoomID
JOIN Hotels AS h ON h.HotelID = r.HotelID;

-- 3. Total paid amount for each reservation.
SELECT rs.ReservationID, g.FullName,
       SUM(CASE WHEN p.PaymentStatus = 'Paid' THEN p.Amount ELSE 0 END) AS TotalPaid
FROM Reservations AS rs
JOIN Guests AS g ON g.GuestID = rs.GuestID
LEFT JOIN Payments AS p ON p.ReservationID = rs.ReservationID
GROUP BY rs.ReservationID, g.FullName;

-- 4. Count rooms by type.
SELECT RoomType, COUNT(*) AS RoomCount
FROM Rooms
GROUP BY RoomType;

-- 5. Find currently available rooms in each hotel.
SELECT h.HotelName, r.RoomNumber, r.RoomType, r.PricePerNight
FROM Rooms AS r
JOIN Hotels AS h ON h.HotelID = r.HotelID
WHERE r.RoomStatus = 'Available';
GO
