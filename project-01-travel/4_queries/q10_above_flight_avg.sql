-- q10. Билеты дороже средней по рейсу
--
-- Выведите билеты, цена которых выше средней цены билетов своего рейса: номер
-- рейса, время вылета, паспорт пассажира, цена билета и средняя цена билетов
-- рейса (округлите до 2 знаков). Сравнение выполняйте с неокруглённой средней
-- ценой рейса; в колонке flight_avg_price выводится средняя, округлённая до 2
-- знаков. Рейс — конкретный вылет (номер рейса + дата и время вылета).
--
-- Вывод (колонки строго в этом порядке): flight_no, departure_at,
-- passenger_passport, ticket_price, flight_avg_price
-- Сортировка: flight_no, departure_at, passenger_passport, ticket_price
-- Баллы: 10
--
-- Ваш SQL код здесь

select
    r.flight_no,
    f.departure_at,
    p.passport as passenger_passport,
    ft.ticket_price,
    round(fa.raw_avg_price, 2) as flight_avg_price
from flight_tickets ft
join flights f on ft.flight_id = f.id
join routes r on f.route_id = r.id
join passengers p on ft.passenger_id = p.id
join (
    select
        flight_id,
        avg(ticket_price) as raw_avg_price
    from flight_tickets
    group by flight_id
) fa on fa.flight_id = f.id
where ft.ticket_price > fa.raw_avg_price
order by r.flight_no, f.departure_at, p.passport, ft.ticket_price;