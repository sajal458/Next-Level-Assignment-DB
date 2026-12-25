
-- Query 2
select b.id as booking_id,u.name as attendee_name,e.id as event_id,e.title as event_title,b.tickets_booked,b.total_price,b.status
from bookings b
inner join users u on u.id=b.attendee_id
inner join events e on e.id=b.event_id
order by b.id asc;




-- Query 2
select e.id as event_id,e.title,e.category
from events e
where not exists(
  select *
    from bookings b
    where b.event_id=e.id
)
order by e.id asc;


-- Query 3

select e.id as event_id, e.title as title, e.available_seats as available_seats, e.price as price
from events e
where e.category= 'tech'
  and e.available_seats >= 1
  and e.date>= '2027-02-01 09:00:00'
order by e.date asc, e.id asc;

-- Query 4

select e.id as event_id,e.title as title,count(b.id) as confirmed_bookings,sum(b.tickets_booked) as tickets_sold,sum(b.total_price) as revenue
from events e
inner join bookings b on b.event_id = e.id
where b.status = 'confirmed'
group by e.id, e.title
having count(b.id) > 2
order by revenue desc, e.id asc;

