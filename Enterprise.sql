CREATE DATABASE MovieBooking;
USE MovieBooking;
Show tables;

#CREATING TABLES. 

CREATE TABLE Users (
    User_ID INT AUTO_INCREMENT,
    Name VARCHAR(100) NOT NULL,
    Email VARCHAR(100) NOT NULL UNIQUE,
    Phone VARCHAR(20),
    Registration_Date DATE NOT NULL,
    CONSTRAINT PK_Users PRIMARY KEY (User_ID)
);

CREATE TABLE Movies (
    Movie_ID INT AUTO_INCREMENT,
    Title VARCHAR(150) NOT NULL,
    Genre VARCHAR(50) NOT NULL,
    Duration_Min INT NOT NULL,
    Rating VARCHAR(10),
    CONSTRAINT PK_Movies PRIMARY KEY (Movie_ID)
);

CREATE TABLE Theaters (
    Theater_ID INT AUTO_INCREMENT,
    Name VARCHAR(100) NOT NULL,
    Location VARCHAR(150) NOT NULL,
    Total_Screens INT NOT NULL,
    CONSTRAINT PK_Theaters PRIMARY KEY (Theater_ID)
);

CREATE TABLE Screens (
    Screen_ID INT AUTO_INCREMENT,
    Theater_ID INT NOT NULL,
    Screen_Number INT NOT NULL,
    Seating_Capacity INT NOT NULL,
    CONSTRAINT PK_Screens PRIMARY KEY (Screen_ID),
    CONSTRAINT FK_Screens_Theaters FOREIGN KEY (Theater_ID) 
        REFERENCES Theaters(Theater_ID) ON DELETE CASCADE
);

CREATE TABLE Showtimes (
    Showtime_ID INT AUTO_INCREMENT,
    Movie_ID INT NOT NULL,
    Screen_ID INT NOT NULL,
    Start_Time DATETIME NOT NULL,
    Base_Price DECIMAL(6, 2) NOT NULL,
    CONSTRAINT PK_Showtimes PRIMARY KEY (Showtime_ID),
    CONSTRAINT FK_Showtimes_Movies FOREIGN KEY (Movie_ID) 
        REFERENCES Movies(Movie_ID) ON DELETE CASCADE,
    CONSTRAINT FK_Showtimes_Screens FOREIGN KEY (Screen_ID) 
        REFERENCES Screens(Screen_ID) ON DELETE CASCADE
);

CREATE TABLE Bookings (
    Booking_ID INT AUTO_INCREMENT,
    User_ID INT NOT NULL,
    Showtime_ID INT NOT NULL,
    Booking_Time DATETIME NOT NULL,
    Total_Amount DECIMAL(8, 2) NOT NULL,
    CONSTRAINT PK_Bookings PRIMARY KEY (Booking_ID),
    CONSTRAINT FK_Bookings_Users FOREIGN KEY (User_ID) 
        REFERENCES Users(User_ID) ON DELETE CASCADE,
    CONSTRAINT FK_Bookings_Showtimes FOREIGN KEY (Showtime_ID) 
        REFERENCES Showtimes(Showtime_ID) ON DELETE CASCADE
);

CREATE TABLE PaymentDetails (
    Payment_ID INT AUTO_INCREMENT,
    Booking_ID INT NOT NULL UNIQUE, -- UNIQUE constraint ensures the 1:1 relationship
    Payment_Method VARCHAR(50) NOT NULL,
    Transaction_Status VARCHAR(30) NOT NULL,
    Paid_Amount DECIMAL(8, 2) NOT NULL,
    CONSTRAINT PK_PaymentDetails PRIMARY KEY (Payment_ID),
    CONSTRAINT FK_PaymentDetails_Bookings FOREIGN KEY (Booking_ID) 
        REFERENCES Bookings(Booking_ID) ON DELETE CASCADE
);


# Initial creation only for reference. 
-- CREATE TABLE Showtimes_Unnormalized (
    Showtime_ID INT NOT NULL,
    Movie_ID INT NOT NULL,
    Start_Time DATETIME NOT NULL,
    Base_Price DECIMAL(5, 2) NOT NULL,
    Screen_Number INT NOT NULL,
    Theater_Name VARCHAR(100) NOT NULL,
    Theater_Location VARCHAR(255) NOT NULL,
    Theater_Total_Screens INT NOT NULL,
    PRIMARY KEY (Showtime_ID)
-- );


#INSERTING VALUES INTO THE TABLES

INSERT INTO Users (Name, Email, Phone, Registration_Date) VALUES
('Alex Mercer', 'alex.mercer@email.com', '+491521234567', '2026-01-15'),
('Sarah Connor', 'sarah.c@email.com', '+491527654321', '2026-02-20'),
('David Kim', 'dkim_data@email.com', '+491529876543', '2026-03-05'),
('Emma Watson', 'emma.w@email.com', '+491523344556', '2026-04-12'),
('Liam Neeson', 'liam.n@email.com', '+491525566778', '2026-05-19');

INSERT INTO Movies (Title, Genre, Duration_Min, Rating) VALUES
('Inception', 'Sci-Fi', 148, 'PG-13'),
('The Dark Knight', 'Action', 152, 'PG-13'),
('Toy Story', 'Animation', 81, 'G');

INSERT INTO Theaters (Name, Location, Total_Screens) VALUES
('CinePlex Alexanderplatz', 'Karl-Liebknecht-Str. 13, Berlin', 8),
('Astro Cinema Neukölln', 'Karl-Marx-Straße 9, Berlin', 4),
('Zoo Palast', 'Hardenbergstraße 29, Berlin', 7);

INSERT INTO Screens (Theater_ID, Screen_Number, Seating_Capacity) VALUES
(1, 1, 150), 
(1, 2, 200), 
(2, 1, 80);

INSERT INTO Showtimes (Movie_ID, Screen_ID, Start_Time, Base_Price) VALUES
(1, 1, '2026-06-15 14:30:00', 12.00),
(2, 2, '2026-06-15 19:00:00', 15.00),
(3, 3, '2026-06-16 11:00:00', 9.50);

INSERT INTO Bookings (User_ID, Showtime_ID, Booking_Time, Total_Amount) VALUES
(1, 1, '2026-06-14 10:15:00', 24.00), -- Alex bought 2 tickets for Inception (2 * 12.00)
(2, 2, '2026-06-14 14:22:00', 45.00), -- Sarah bought 3 tickets for Dark Knight (3 * 15.00)
(3, 3, '2026-06-15 09:05:00', 9.50),  -- David bought 1 ticket for Toy Story (1 * 9.50)
(4, 1, '2026-06-15 12:00:00', 12.00), -- Emma Watson bought 1 ticket for Inception (1 * 12.00)
(5, 2, '2026-06-15 13:45:00', 30.00); -- Liam Neeson bought 2 tickets for The Dark Knight (2 * 15.00)


INSERT INTO PaymentDetails (Booking_ID, Payment_Method, Transaction_Status, Paid_Amount) VALUES
(1, 'Credit Card', 'Completed', 24.00),
(2, 'PayPal', 'Completed', 45.00),
(3, 'Apple Pay', 'Completed', 9.50),
(4, 'Credit Card', 'Completed', 12.00),
(5, 'Google Pay', 'Completed', 30.00);


#CREATING VIEWS

-- TOTAL BOOKINGS AND SPENDING PER CUSTOMER

CREATE VIEW CustomerBookingSummary AS
SELECT 
    u.User_ID,
    u.Name,
    COUNT(b.Booking_ID) AS Total_Bookings_Made,
    IFNULL(SUM(b.Total_Amount), 0.00) AS Total_Amount_Spent
FROM Users u
LEFT JOIN Bookings b ON u.User_ID = b.User_ID
GROUP BY u.User_ID, u.Name;

SELECT * FROM CustomerBookingSummary;

-- DAILY SALES REVENUE PATTERNS

CREATE VIEW DailyRevenueTrends AS
SELECT 
    DATE(Booking_Time) AS Revenue_Date,
    COUNT(Booking_ID) AS Total_Transactions,
    SUM(Total_Amount) AS Daily_Gross_Revenue
FROM Bookings
GROUP BY DATE(Booking_Time)
ORDER BY Revenue_Date ASC;

SELECT * FROM DailyRevenueTrends;

#ESSENTIAL SQL QUERRYING AND ANALYTICS

-- JOIN AND GROUP BY
SELECT 
    m.Title AS Movie_Title,
    m.Genre,
    COUNT(b.Booking_ID) AS Total_Tickets_Sold,
    SUM(b.Total_Amount) AS Total_Revenue
FROM Movies m
INNER JOIN Showtimes s ON m.Movie_ID = s.Movie_ID
INNER JOIN Bookings b ON s.Showtime_ID = b.Showtime_ID
GROUP BY m.Movie_ID, m.Title, m.Genre
ORDER BY Total_Revenue DESC;

-- CASE (DYNAMIC CUSTOMER SEGMENTATION)
SELECT 
    u.Name AS Customer_Name,
    u.Email,
    SUM(b.Total_Amount) AS Lifetime_Value,
    CASE 
        WHEN SUM(b.Total_Amount) >= 40.00 THEN 'High Spender (VIP)'
        WHEN SUM(b.Total_Amount) BETWEEN 15.00 AND 39.99 THEN 'Medium Spender'
        ELSE 'Low Spender (Casual)'
    END AS Customer_Tier
FROM Users u
LEFT JOIN Bookings b ON u.User_ID = b.User_ID
GROUP BY u.User_ID, u.Name, u.Email
ORDER BY Lifetime_Value DESC;

-- WINDOW FUNCTION (RANKING MOST PROFITABLE SHOWTIMES)

SELECT 
    b.Showtime_ID,
    m.Title AS Movie_Title,
    s.Start_Time,
    SUM(b.Total_Amount) AS Showtime_Revenue,
    RANK() OVER (ORDER BY SUM(b.Total_Amount) DESC) AS Financial_Performance_Rank
FROM Bookings b
INNER JOIN Showtimes s ON b.Showtime_ID = s.Showtime_ID
INNER JOIN Movies m ON s.Movie_ID = m.Movie_ID
GROUP BY b.Showtime_ID, m.Title, s.Start_Time;

-- SLOW QUERY

SELECT Showtime_ID, Start_Time, Base_Price 
FROM Showtimes 
WHERE Movie_ID = (
    SELECT Movie_ID 
    FROM Movies 
    WHERE Title = 'Inception'
)
AND Start_Time >= '2026-06-15 00:00:00';

-- IMPROVEMENT
-- Step 1: Create a permanent, pre-joined table to act as a cache
CREATE TABLE PreComputedShowtimes AS
SELECT 
    s.Showtime_ID,
    m.Title AS Movie_Title,
    s.Start_Time,
    s.Base_Price
FROM Showtimes s
INNER JOIN Movies m ON s.Movie_ID = m.Movie_ID;

-- Step 2: Query this flat table directly (No JOIN logic required at runtime)
SELECT Showtime_ID, Start_Time, Base_Price
FROM PreComputedShowtimes
WHERE Movie_Title = 'Inception'
  AND Start_Time >= '2026-06-15 00:00:00';


