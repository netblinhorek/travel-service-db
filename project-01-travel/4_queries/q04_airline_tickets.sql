-- q04. Билеты по авиакомпаниям
--
-- Для каждой авиакомпании выведите название, число проданных билетов и среднюю
-- цену билета (округлите до 2 знаков). Авиакомпании без билетов тоже должны
-- попасть в результат. Учитываются все билеты независимо от статуса заказа. У
-- авиакомпании без билетов tickets_count = 0, avg_ticket_price = NULL.
--
-- Вывод (колонки строго в этом порядке): airline_name, tickets_count,
-- avg_ticket_price
-- Сортировка: airline_name
-- Баллы: 10
--
-- Ваш SQL код здесь

select a.name as airline_name,
       count(ft.id) as tickets_count,
       round(avg(ft.ticket_price), 2) as avg_ticket_price
from airlines a
left join routes r on a.id = r.airline_id
left join flights f on r.id = f.route_id
left join flight_tickets ft on f.id = ft.flight_id
group by a.id, a.name
order by a.name;