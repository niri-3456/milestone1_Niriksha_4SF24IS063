CREATE TABLE Users (
    user_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE Cities (
    city_id INT PRIMARY KEY,
    city_name VARCHAR(100) NOT NULL
);

CREATE TABLE Theatres (
    theatre_id INT PRIMARY KEY,
    theatre_name VARCHAR(100) NOT NULL,
    city_id INT,
    FOREIGN KEY (city_id) REFERENCES Cities(city_id)
);

CREATE TABLE Screens (
    screen_id INT PRIMARY KEY,
    theatre_id INT,
    screen_name VARCHAR(50),
    FOREIGN KEY (theatre_id) REFERENCES Theatres(theatre_id)
);

CREATE TABLE Seats (
    seat_id INT PRIMARY KEY,
    screen_id INT,
    seat_number VARCHAR(10),
    seat_type VARCHAR(20),
    FOREIGN KEY (screen_id) REFERENCES Screens(screen_id)
);

CREATE TABLE Movies (
    movie_id INT PRIMARY KEY,
    movie_name VARCHAR(100) NOT NULL,
    language VARCHAR(50),
    genre VARCHAR(50)
);

CREATE TABLE Shows (
    show_id INT PRIMARY KEY,
    movie_id INT,
    screen_id INT,
    show_time DATETIME,
    FOREIGN KEY (movie_id) REFERENCES Movies(movie_id),
    FOREIGN KEY (screen_id) REFERENCES Screens(screen_id)
);

CREATE TABLE Show_Seat_Pricing (
    show_id INT,
    seat_type VARCHAR(20),
    price DECIMAL(10,2),
    PRIMARY KEY (show_id, seat_type),
    FOREIGN KEY (show_id) REFERENCES Shows(show_id)
);

CREATE TABLE Bookings (
    booking_id INT PRIMARY KEY,
    booking_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    payment_status VARCHAR(20)
);

CREATE TABLE Booking_Users (
    booking_id INT,
    user_id INT,
    PRIMARY KEY (booking_id, user_id),
    FOREIGN KEY (booking_id) REFERENCES Bookings(booking_id),
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
);

CREATE TABLE Booking_Seats (
    booking_id INT,
    show_id INT,
    seat_id INT,
    user_id INT,
    PRIMARY KEY (booking_id, seat_id),
    FOREIGN KEY (booking_id) REFERENCES Bookings(booking_id),
    FOREIGN KEY (show_id) REFERENCES Shows(show_id),
    FOREIGN KEY (seat_id) REFERENCES Seats(seat_id),
    FOREIGN KEY (user_id) REFERENCES Users(user_id)
);

CREATE TABLE Show_Seat_Availability (
    show_id INT,
    seat_id INT,
    status VARCHAR(20),
    PRIMARY KEY (show_id, seat_id),
    FOREIGN KEY (show_id) REFERENCES Shows(show_id),
    FOREIGN KEY (seat_id) REFERENCES Seats(seat_id)
);

INSERT INTO Users VALUES
(1, 'Alice', 'alice@example.com'),
(2, 'Bob', 'bob@example.com'),
(3, 'Charlie', 'charlie@example.com');

INSERT INTO Cities VALUES
(1, 'Bangalore'),
(2, 'Mysore');

INSERT INTO Theatres VALUES
(1, 'PVR Orion', 1),
(2, 'INOX Mall', 2);

INSERT INTO Screens VALUES
(1, 1, 'Screen 1'),
(2, 1, 'Screen 2'),
(3, 2, 'Screen 1');

INSERT INTO Seats VALUES
(1, 1, 'A1', 'Regular'),
(2, 1, 'A2', 'Regular'),
(3, 1, 'A3', 'Premium'),
(4, 2, 'B1', 'Regular'),
(5, 3, 'C1', 'Premium');

INSERT INTO Movies VALUES
(1, 'Inception', 'English', 'Sci-Fi'),
(2, 'KGF', 'Kannada', 'Action');

INSERT INTO Shows VALUES
(1, 1, 1, '2026-05-01 10:00:00'),
(2, 2, 2, '2026-05-01 14:00:00');

INSERT INTO Show_Seat_Pricing VALUES
(1, 'Regular', 150.00),
(1, 'Premium', 250.00),
(2, 'Regular', 180.00),
(2, 'Premium', 300.00);

INSERT INTO Bookings VALUES
(1, '2026-04-30 09:00:00', 'SUCCESS'),
(2, '2026-04-30 10:00:00', 'PENDING');

INSERT INTO Booking_Users VALUES
(1, 1),
(1, 2),
(2, 3);

INSERT INTO Booking_Seats VALUES
(1, 1, 1, 1),
(1, 1, 2, 2),
(2, 2, 4, 3);

INSERT INTO Show_Seat_Availability VALUES
(1, 1, 'BOOKED'),
(1, 2, 'BOOKED'),
(1, 3, 'AVAILABLE'),
(2, 4, 'BOOKED'),
(2, 5, 'AVAILABLE');

SELECT 
    u.name,
    m.movie_name,
    t.theatre_name,
    s.show_time,
    se.seat_number
FROM Users u
JOIN Booking_Users bu ON u.user_id = bu.user_id
JOIN Bookings b ON bu.booking_id = b.booking_id
JOIN Booking_Seats bs ON b.booking_id = bs.booking_id
JOIN Shows s ON bs.show_id = s.show_id
JOIN Movies m ON s.movie_id = m.movie_id
JOIN Screens sc ON s.screen_id = sc.screen_id
JOIN Theatres t ON sc.theatre_id = t.theatre_id
JOIN Seats se ON bs.seat_id = se.seat_id
WHERE u.user_id = ?
AND b.booking_date BETWEEN ? AND ?;

SELECT 
    m.movie_name,
    COUNT(*) AS total_bookings
FROM Bookings b
JOIN Booking_Seats bs ON b.booking_id = bs.booking_id
JOIN Shows s ON bs.show_id = s.show_id
JOIN Movies m ON s.movie_id = m.movie_id
GROUP BY m.movie_name
ORDER BY total_bookings DESC
LIMIT 1;

SELECT 
    s.show_id,
    m.movie_name,
    s.show_time,
    COUNT(CASE WHEN sa.status = 'BOOKED' THEN 1 END) AS booked_seats,
    COUNT(CASE WHEN sa.status = 'AVAILABLE' THEN 1 END) AS available_seats
FROM Shows s
JOIN Movies m ON s.movie_id = m.movie_id
JOIN Screens sc ON s.screen_id = sc.screen_id
JOIN Theatres t ON sc.theatre_id = t.theatre_id
JOIN Show_Seat_Availability sa ON s.show_id = sa.show_id
WHERE t.theatre_id = ?
AND DATE(s.show_time) = ?
GROUP BY s.show_id, m.movie_name, s.show_time;

BEGIN;

SELECT seat_id 
FROM Show_Seat_Availability
WHERE show_id = ?
AND seat_id IN (?, ?, ?)
AND status = 'AVAILABLE'
FOR UPDATE;

INSERT INTO Bookings (booking_id, booking_date, payment_status)
VALUES (?, NOW(), 'PENDING');

INSERT INTO Booking_Users VALUES (?, ?);

INSERT INTO Booking_Seats (booking_id, show_id, seat_id, user_id)
VALUES (?, ?, ?, ?);

UPDATE Show_Seat_Availability
SET status = 'BOOKED'
WHERE show_id = ?
AND seat_id IN (?, ?, ?);

COMMIT;