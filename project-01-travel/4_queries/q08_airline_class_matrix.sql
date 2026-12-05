-- q08. Матрица авиакомпания × класс
--
-- Постройте матрицу «авиакомпания × класс билета» (economy, comfort,
-- business): для каждой пары выведите число проданных билетов, включая нули.
-- Учитываются все билеты независимо от статуса заказа.
--
-- Параметры:
--   classes = economy, comfort, business
--
-- Вывод (колонки строго в этом порядке): airline_name, ticket_class,
-- tickets_count
-- Сортировка: airline_name, ticket_class
-- Баллы: 10
--
-- Ваш SQL код здесь

select a.name as airline_name,
       c.ticket_class,
       count(ft.id) as tickets_count
from airlines a
cross join (
    select 'economy' as ticket_class
    union all
    select 'comfort'
    union all
    select 'business'
) as c
left join routes r on r.airline_id = a.id
left join flights f on f.route_id = r.id
left join flight_tickets ft on ft.flight_id = f.id
                            and ft.ticket_class = c.ticket_class
group by a.name, c.ticket_class
order by a.name, c.ticket_class;
