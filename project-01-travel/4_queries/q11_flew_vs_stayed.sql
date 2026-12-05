-- q11. Летал и жил
--
-- Для пользователя с email anna.volkova@tmail.test выведите города, куда он
-- летал (город прилёта билетов его заказов) и где при этом жил
-- (flew_and_stayed), и города, куда летал, но не жил (flew_only). Заказы
-- учитываются в любом статусе заказа.
--
-- Параметры:
--   user_email = anna.volkova@tmail.test
--   categories = flew_and_stayed, flew_only
--
-- Вывод (колонки строго в этом порядке): city_name, category
-- Сортировка: category, city_name
-- Баллы: 10
--
-- Ваш SQL код здесь

select distinct
    c.name as city_name,
    case
        when c.id in (
            select h.city_id
            from hotel_stays hs
            join orders o on hs.order_id = o.id
            join users u on o.user_id = u.id
            join hotels h on hs.hotel_id = h.id
            where u.email = 'anna.volkova@tmail.test'
        ) then 'flew_and_stayed'
        else 'flew_only'
    end as category
from cities c
where c.id in (
    select a.city_id
    from flight_tickets ft
    join orders o on ft.order_id = o.id
    join users u on o.user_id = u.id
    join flights f on ft.flight_id = f.id
    join routes r on f.route_id = r.id
    join airports a on r.to_iata = a.iata_code
    where u.email = 'anna.volkova@tmail.test'
)
order by category, city_name;