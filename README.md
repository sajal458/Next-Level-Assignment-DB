# EventHive

## Project Overview
EventHive is a PostgreSQL database project for an event booking platform.
It stores users, events and bookings, and answers practical questions such as who booked what, which events have never been booked, which tech events still have seats, and how much revenue each popular event has earned.

The project shows relational design (primary keys, foreign keys, constraints) together with the four core SQL query types: joins, existence checks, filtering and grouping.

---

## Design Considerations
- The database has three tables: users, events and bookings.
- A user can be an attendee or an organizer. Both roles can book tickets, but an organizer can only book tickets for events run by someone else.
- One user can book the same event more than once, and one event can be booked by many users.
- Roles and booking statuses use CHECK constraints, so the allowed values are enforced by the database.
- A booking keeps its total price as it was at the time of booking. A later change to an event's ticket price does not change old bookings.
- The number of available seats of an event always stays between zero and its capacity.
- Cancelling a booking keeps the record in the booking history. Cancelled bookings are excluded from ticket sales and revenue.
- Passwords are stored as hashes, never as plain text.
- Every table has `created_at` and `updated_at` timestamps that fill in automatically.
- Every table has a short alias in the queries to keep them readable.

---

## Database Tables

### Users Table
Stores the people who use the platform.

Attributes:
- id (Primary Key, auto-generated)
- name (required)
- email (Unique, required)
- password (required, hashed)
- role (attendee or organizer, default attendee)
- created_at, updated_at

---

### Events Table
Stores the events that organizers run.

Attributes:
- id (Primary Key, auto-generated)
- title (required, not unique because different events can share a title)
- description (required)
- category (required)
- date (required, date and time)
- location (required)
- total_seats (greater than 0)
- available_seats (between 0 and total_seats)
- price (0 or more, two decimal places)
- organizer_id (Foreign Key referencing Users)
- created_at, updated_at

---

### Bookings Table
Stores every time a user books tickets for an event. It links users and events.

Attributes:
- id (Primary Key, auto-generated)
- event_id (Foreign Key referencing Events)
- attendee_id (Foreign Key referencing Users)
- tickets_booked (1 or more)
- total_price (0 or more, fixed at booking time)
- status (confirmed or cancelled, default confirmed)
- created_at, updated_at

---

## Table Relationships

| Relationship | Forward | Reverse | Meaning |
|---|:---:|:---:|---|
| User organizes Events | 1:N | N:1 | An organizer can run zero or more events. Each event has one organizer. |
| User makes Bookings | 1:N | N:1 | A user can make zero or more bookings. Each booking belongs to one user. |
| Event receives Bookings | 1:N | N:1 | An event can have zero or more bookings. Each booking is for one event. |
| Users ↔ Events (attendance) | M:N | M:N | A user can attend many events and an event can have many attendees. The bookings table sits in the middle and holds the extra data such as tickets, price and status. |

---

## ERD
[EventHive ERD](https://drawsql.app/teams/sakhawat-hossain/diagrams/eventhive)

---

## queries.sql Explanation

All four queries are written in the queries.sql file, in order, and each one is labelled with a comment.

---

### Query 1: INNER JOIN
Requirement:
Show every booking with the attendee's name and the event's title, ordered by booking ID.

Explanation:
The bookings table is joined to users through attendee_id and to events through event_id, both with INNER JOIN.
Every booking has a valid user and a valid event because of the foreign keys, so no booking is lost.
Confirmed and cancelled bookings both appear, and ORDER BY booking ID gives the required order.
The stored total_price is shown, which is the price at the time of booking.

---

### Query 2: NOT EXISTS
Requirement:
Find events that have never received a booking.

Explanation:
For each event, the inner SELECT looks for any row in bookings that points to it.
NOT EXISTS keeps the event only when that search finds nothing.
An event whose only bookings were cancelled still has booking history, so it is not listed.
The result is sorted by event ID.

---

### Query 3: WHERE
Requirement:
List tech events that still have a free seat and start on or after 1 February 2027 at 09:00 (Dhaka time).

Explanation:
Three conditions are joined with AND: the category is tech, available_seats is at least 1, and the event date is on or after the fixed cutoff 2027-02-01 09:00 (the cutoff itself is included).
Event times are stored as Dhaka local time, so the cutoff is compared as the same local time.
A sold-out event or an event before the cutoff is filtered out.
The result is sorted by start time, then by event ID.

---

### Query 4: GROUP BY and HAVING
Requirement:
Find events with more than two confirmed bookings and show the number of confirmed bookings, the tickets sold and the revenue.

Explanation:
WHERE removes cancelled bookings before the grouping happens, because WHERE filters rows.
GROUP BY event ID makes one group per event, which keeps two events with the same title separate.
HAVING then removes groups with two or fewer confirmed bookings, because HAVING filters groups after COUNT and SUM are calculated.
Revenue is the sum of the stored booking totals.
The result is sorted by revenue (highest first), then by event ID.

---

## Key Features
- Clean three-table design with proper keys and constraints
- Booking price stored at the time of booking
- Cancelled bookings kept in the history but excluded from sales and revenue
- Use of INNER JOIN, NOT EXISTS, WHERE, GROUP BY, HAVING, COUNT and SUM
- Queries tested in PostgreSQL against a small sample dataset

---

## Viva Video
[EventHive Viva Video](https://drive.google.com/drive/folders/17lnPDHcsuqVkJ-55Ma2Qnyn-eV4R5TMM?usp=drive_link)

---

## Conclusion
EventHive shows how an event booking platform can be modelled with three related tables and queried with joins, existence checks, filters and grouped reports.
