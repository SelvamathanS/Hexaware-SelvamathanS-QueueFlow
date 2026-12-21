/* ============================================================================
   Day 8 - Set 2: Airline Seat Booking — Ranking & Revenue Report (SQL Server)
   File: ranking_report.sql
   Tasks:
     - Query 1: RANK() and DENSE_RANK() of passengers by fare per flight
     - Query 2: CTE version adding running total of revenue per flight via SUM() OVER
   ============================================================================ */

USE AirlineBookingDB;
GO

/* Query 1: RANK() vs DENSE_RANK() side-by-side */
SELECT f.flight_no,
       b.booking_id,
       p.full_name,
       b.fare_paid,
       RANK()       OVER (PARTITION BY b.flight_id ORDER BY b.fare_paid DESC) AS fare_rank,
       DENSE_RANK() OVER (PARTITION BY b.flight_id ORDER BY b.fare_paid DESC) AS fare_dense_rank
FROM dbo.Bookings AS b
INNER JOIN dbo.Flights    AS f ON b.flight_id    = f.flight_id
INNER JOIN dbo.Passengers AS p ON b.passenger_id = p.passenger_id
ORDER BY f.flight_no, fare_rank, b.booking_id;
GO

/* Query 2: CTE version + Running Total Revenue per Flight */
WITH RankedBookings AS (
    SELECT f.flight_no,
           b.booking_id,
           p.full_name,
           b.fare_paid,
           RANK()       OVER (PARTITION BY b.flight_id ORDER BY b.fare_paid DESC) AS fare_rank,
           DENSE_RANK() OVER (PARTITION BY b.flight_id ORDER BY b.fare_paid DESC) AS fare_dense_rank,
           SUM(b.fare_paid) OVER (
               PARTITION BY b.flight_id
               ORDER BY b.fare_paid DESC, b.booking_id
               ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
           ) AS running_revenue
    FROM dbo.Bookings AS b
    INNER JOIN dbo.Flights    AS f ON b.flight_id    = f.flight_id
    INNER JOIN dbo.Passengers AS p ON b.passenger_id = p.passenger_id
)
SELECT flight_no,
       booking_id,
       full_name,
       fare_paid,
       fare_rank,
       fare_dense_rank,
       running_revenue
FROM RankedBookings
ORDER BY flight_no, fare_rank, booking_id;
GO
