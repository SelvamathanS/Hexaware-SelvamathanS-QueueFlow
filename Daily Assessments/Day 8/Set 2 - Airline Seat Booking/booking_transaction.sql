/* ============================================================================
   Day 8 - Set 2: Airline Seat Booking (SQL Server 2025 / T-SQL)
   File: booking_transaction.sql
   Demonstrates:
     - Atomic seat check, booking insert, and seat status update inside one txn
     - Error handling with TRY...CATCH, ROLLBACK, THROW
     - Two-session concurrency walkthrough under READ COMMITTED vs SERIALIZABLE
       (and UPDLOCK / HOLDLOCK best practice)
   ============================================================================ */

IF DB_ID(N'AirlineBookingDB') IS NULL
    CREATE DATABASE AirlineBookingDB;
GO

USE AirlineBookingDB;
GO

/* ----------------------------- DDL (Reset) -------------------------------- */
IF OBJECT_ID(N'dbo.usp_BookSeat', N'P') IS NOT NULL DROP PROCEDURE dbo.usp_BookSeat;
IF OBJECT_ID(N'dbo.Bookings',     N'U') IS NOT NULL DROP TABLE dbo.Bookings;
IF OBJECT_ID(N'dbo.Seats',        N'U') IS NOT NULL DROP TABLE dbo.Seats;
IF OBJECT_ID(N'dbo.Passengers',   N'U') IS NOT NULL DROP TABLE dbo.Passengers;
IF OBJECT_ID(N'dbo.Flights',      N'U') IS NOT NULL DROP TABLE dbo.Flights;
GO

CREATE TABLE dbo.Flights (
    flight_id      INT         NOT NULL PRIMARY KEY,
    flight_no      VARCHAR(10) NOT NULL UNIQUE,
    origin         CHAR(3)     NOT NULL,
    destination    CHAR(3)     NOT NULL,
    departure_time DATETIME2   NOT NULL
);

CREATE TABLE dbo.Passengers (
    passenger_id INT         NOT NULL PRIMARY KEY,
    full_name    VARCHAR(60) NOT NULL,
    email        VARCHAR(80) NOT NULL
);

CREATE TABLE dbo.Seats (
    seat_id    INT         NOT NULL PRIMARY KEY,
    flight_id  INT         NOT NULL FOREIGN KEY REFERENCES dbo.Flights(flight_id),
    seat_no    VARCHAR(5)  NOT NULL,
    seat_class VARCHAR(15) NOT NULL,
    status     VARCHAR(15) NOT NULL CHECK (status IN ('Available', 'Booked', 'Blocked')),
    CONSTRAINT UQ_FlightSeat UNIQUE (flight_id, seat_no)
);

CREATE TABLE dbo.Bookings (
    booking_id     INT           NOT NULL PRIMARY KEY,
    flight_id      INT           NOT NULL FOREIGN KEY REFERENCES dbo.Flights(flight_id),
    seat_id        INT           NOT NULL FOREIGN KEY REFERENCES dbo.Seats(seat_id),
    passenger_id   INT           NOT NULL FOREIGN KEY REFERENCES dbo.Passengers(passenger_id),
    fare_paid      DECIMAL(10,2) NOT NULL CHECK (fare_paid > 0),
    booking_status VARCHAR(15)   NOT NULL DEFAULT 'Confirmed',
    booked_at      DATETIME2     NOT NULL DEFAULT SYSDATETIME()
);
GO

/* ------------------------------ Seed Data --------------------------------- */
INSERT INTO dbo.Flights (flight_id, flight_no, origin, destination, departure_time) VALUES
    (1, 'AI101', 'BLR', 'DEL', '2026-10-20T09:00:00'),
    (2, 'AI204', 'MAA', 'BOM', '2026-10-20T14:30:00');

INSERT INTO dbo.Passengers (passenger_id, full_name, email) VALUES
    (1, 'Asha',   'asha@example.com'),
    (2, 'Bala',   'bala@example.com'),
    (3, 'Chitra', 'chitra@example.com'),
    (4, 'Dev',    'dev@example.com'),
    (5, 'Esha',   'esha@example.com'),
    (6, 'Farhan', 'farhan@example.com'),
    (7, 'Gita',   'gita@example.com'),
    (8, 'Hari',   'hari@example.com');

INSERT INTO dbo.Seats (seat_id, flight_id, seat_no, seat_class, status) VALUES
    (1, 1, '1A',  'Business', 'Booked'),
    (2, 1, '1B',  'Business', 'Booked'),
    (3, 1, '12A', 'Economy',  'Booked'),
    (4, 1, '12B', 'Economy',  'Booked'),
    (5, 1, '12C', 'Economy',  'Available'),  -- Contested seat for concurrency demo
    (6, 2, '2A',  'Business', 'Booked'),
    (7, 2, '10A', 'Economy',  'Booked'),
    (8, 2, '10B', 'Economy',  'Booked'),
    (9, 2, '10C', 'Economy',  'Booked');

INSERT INTO dbo.Bookings (booking_id, flight_id, seat_id, passenger_id, fare_paid) VALUES
    (101, 1, 1, 1, 15000.00),
    (102, 1, 2, 2,  7500.00),  -- Tied fare on AI101
    (103, 1, 3, 3,  7500.00),  -- Tied fare on AI101
    (104, 1, 4, 4,  5000.00),
    (201, 2, 6, 5, 12000.00),
    (202, 2, 7, 6,  5200.00),  -- Tied fare on AI204
    (203, 2, 8, 7,  5200.00),  -- Tied fare on AI204
    (204, 2, 9, 8,  4800.00);
GO

/* ---------------------- Stored Procedure: Book Seat ----------------------- */
CREATE PROCEDURE dbo.usp_BookSeat
    @BookingId   INT,
    @FlightId    INT,
    @SeatId      INT,
    @PassengerId INT,
    @FarePaid    DECIMAL(10,2)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @SeatStatus VARCHAR(15);

    BEGIN TRY
        BEGIN TRANSACTION;

        -- UPDLOCK + HOLDLOCK takes an update/range lock immediately, preventing
        -- two concurrent sessions from both reading 'Available' before updating.
        SELECT @SeatStatus = status
        FROM dbo.Seats WITH (UPDLOCK, HOLDLOCK)
        WHERE seat_id   = @SeatId
          AND flight_id = @FlightId;

        IF @SeatStatus IS NULL
            THROW 51001, 'Seat does not exist on the specified flight.', 1;

        IF @SeatStatus <> 'Available'
            THROW 51002, 'Seat is already booked or blocked.', 1;

        INSERT INTO dbo.Bookings (booking_id, flight_id, seat_id, passenger_id, fare_paid, booking_status)
        VALUES (@BookingId, @FlightId, @SeatId, @PassengerId, @FarePaid, 'Confirmed');

        UPDATE dbo.Seats
        SET status = 'Booked'
        WHERE seat_id   = @SeatId
          AND flight_id = @FlightId
          AND status    = 'Available';

        IF @@ROWCOUNT <> 1
            THROW 51003, 'Seat update conflict; booking rolled back.', 1;

        COMMIT TRANSACTION;
        PRINT 'Seat booked successfully.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END;
GO

/* ============================================================================
   TWO-SESSION CONCURRENCY SIMULATION WALKTHROUGH
   Run in two separate SSMS / sqlcmd windows targeting seat_id = 5 (AI101 12C)
   ============================================================================

   --- SCENARIO A: READ COMMITTED (WITHOUT UPDLOCK/HOLDLOCK) -> RACE CONDITION ---
   -- [Session A]
   SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
   BEGIN TRAN;
   SELECT status FROM dbo.Seats WHERE seat_id = 5;   -- Reads 'Available', releases S-lock immediately!
   -- (pause 10 seconds)

   -- [Session B] (during pause)
   SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
   BEGIN TRAN;
   SELECT status FROM dbo.Seats WHERE seat_id = 5;   -- Also reads 'Available'!
   INSERT INTO dbo.Bookings (booking_id, flight_id, seat_id, passenger_id, fare_paid)
   VALUES (106, 1, 5, 7, 5500.00);                   -- Succeeds!
   UPDATE dbo.Seats SET status = 'Booked' WHERE seat_id = 5;
   COMMIT;

   -- [Session A] (resumes)
   INSERT INTO dbo.Bookings (booking_id, flight_id, seat_id, passenger_id, fare_paid)
   VALUES (105, 1, 5, 6, 5500.00);                   -- DOUBLE-BOOKED if no UNIQUE(seat_id) constraint!
   UPDATE dbo.Seats SET status = 'Booked' WHERE seat_id = 5;
   COMMIT;

   --- SCENARIO B: SERIALIZABLE (or UPDLOCK + HOLDLOCK in usp_BookSeat) -> SAFE ---
   -- [Session A]
   SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
   BEGIN TRAN;
   SELECT status FROM dbo.Seats WHERE seat_id = 5;   -- Holds range/S-lock until COMMIT/ROLLBACK.
   -- (pause 10 seconds)

   -- [Session B] (during pause)
   SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
   BEGIN TRAN;
   SELECT status FROM dbo.Seats WHERE seat_id = 5;   -- Reads 'Available' (compatible S-lock).
   UPDATE dbo.Seats SET status = 'Booked' WHERE seat_id = 5;
   -- Both hold S-lock and want X-lock -> SQL Server detects DEADLOCK (Error 1205) and
   -- kills one victim cleanly, OR with WITH (UPDLOCK, HOLDLOCK) Session B simply WAITS
   -- for Session A to commit, then reads 'Booked' and throws 51002 with ZERO deadlocks!
*/

-- Quick single-session verification test (commented so seat 5 stays Available for demo):
-- EXEC dbo.usp_BookSeat @BookingId = 105, @FlightId = 1, @SeatId = 5, @PassengerId = 6, @FarePaid = 5500.00;
GO
