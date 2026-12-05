-- q12. Лента активностей
--
-- Для пользователя с email ivan.sokolov@mail.test выведите единую ленту
-- активностей по дате: перелёты (дата вылета, номер рейса, цена билета) и
-- проживания (дата заезда, название отеля, стоимость). В колонке kind укажите
-- flight или hotel. Каждый билет и каждое проживание — отдельная строка ленты.
-- activity_at — дата и время; для проживания — полночь дня заезда.
--
-- Параметры:
--   user_email = ivan.sokolov@mail.test
--   kinds = flight, hotel
--
-- Вывод (колонки строго в этом порядке): activity_at, kind, title, amount
-- Сортировка: activity_at, kind, title, amount
-- Баллы: 10
--
-- Ваш SQL код здесь

select
    activity_at,
    kind,
    title,
    amount
from (
    select
        f.departure_at as activity_at,
        'flight' as kind,
        r.flight_no as title,
        ft.ticket_price as amount
    from flight_tickets ft
    join orders o on ft.order_id = o.id
    join users u on o.user_id = u.id
    join flights f on ft.flight_id = f.id
    join routes r on f.route_id = r.id
    where u.email = 'ivan.sokolov@mail.test'

    union all

    select
        hs.check_in as activity_at,
        'hotel' as kind,
        h.name as title,
        (hs.check_out - hs.check_in) * hs.price_per_night as amount
    from hotel_stays hs
    join orders o on hs.order_id = o.id
    join users u on o.user_id = u.id
    join hotels h on hs.hotel_id = h.id
    where u.email = 'ivan.sokolov@mail.test'
) as activities
order by activity_at, kind, title, amount;