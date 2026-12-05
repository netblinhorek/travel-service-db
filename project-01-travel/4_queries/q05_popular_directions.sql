-- q05. Популярные направления
--
-- Выведите направления (город вылета, город прилёта), на которые в октябре
-- 2026 года (по дате вылета) куплено строго больше 3 билетов только в заказах
-- в статусе paid, с числом пассажиров. Сначала самые популярные.
-- passengers_count — число билетов (каждый билет — один пассажир на одном
-- рейсе); направление — пара «город вылета → город прилёта» (аэропорты одного
-- города объединяются).
--
-- Параметры:
--   departure_month = 2026-10
--   order_status = paid
--   min_passengers_exclusive = 3
--
-- Вывод (колонки строго в этом порядке): from_city, to_city, passengers_count
-- Сортировка: passengers_count DESC, from_city, to_city
-- Баллы: 10
--
-- Ваш SQL код здесь

select
    dep_city.name as from_city,
    arr_city.name as to_city,
    count(ft.id) as passengers_count
from flight_tickets ft
join orders o on ft.order_id = o.id
join flights f on ft.flight_id = f.id
join routes r on f.route_id = r.id
join airports dep_airport on r.from_iata = dep_airport.iata_code
join cities dep_city on dep_airport.city_id = dep_city.id
join airports arr_airport on r.to_iata = arr_airport.iata_code
join cities arr_city on arr_airport.city_id = arr_city.id
where o.status = 'paid'
  and f.departure_at >= '2026-10-01'
  and f.departure_at < '2026-11-01'
group by dep_city.name, arr_city.name
having count(ft.id) > 3
order by passengers_count desc, from_city, to_city;