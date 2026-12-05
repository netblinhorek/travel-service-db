-- q06. Маршруты пассажира
--
-- Выведите все билеты пассажира с паспортом 4510 123456 в порядке вылета:
-- время вылета, номер рейса, IATA и город вылета, IATA и город прилёта, класс
-- билета. Паспорт указан в том формате, в котором он хранится в исходных
-- данных raw.
--
-- Параметры:
--   passport = 4510 123456
--
-- Вывод (колонки строго в этом порядке): departure_at, flight_no, from_iata,
-- from_city, to_iata, to_city, ticket_class
-- Сортировка: departure_at
-- Баллы: 10
--
-- Ваш SQL код здесь

select
    f.departure_at,
    r.flight_no,
    r.from_iata,
    dep_city.name as from_city,
    r.to_iata,
    arr_city.name as to_city,
    ft.ticket_class
from flight_tickets ft
join passengers p on ft.passenger_id = p.id
join flights f on ft.flight_id = f.id
join routes r on f.route_id = r.id
join airports dep_airport on r.from_iata = dep_airport.iata_code
join cities dep_city on dep_airport.city_id = dep_city.id
join airports arr_airport on r.to_iata = arr_airport.iata_code
join cities arr_city on arr_airport.city_id = arr_city.id
where p.passport = '4510 123456'
order by f.departure_at;