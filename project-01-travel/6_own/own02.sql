-- Вопрос: Для каждого пассажира, летавшего хотя бы один раз, найдите его самый
-- дорогой авиабилет (если максимальная цена достигается на нескольких билетах -
-- выведите все). Выведите паспорт пассажира, фамилию и имя одной строкой через
-- пробел, номер рейса, дату и время вылета, класс обслуживания и стоимость билета.
--
-- Требование: запрос должен использовать оконную функцию (OVER).
-- Свои запросы не должны использовать таблицы и колонки промокодов: во втором прогоне smoke alter.sql не выполняется.
--
-- Ваш SQL код здесь

select 
    passport, 
    passenger_name, 
    flight_no, 
    departure_at, 
    ticket_class, 
    ticket_price
from (
    select
        p.passport,
        p.last_name || ' ' || p.first_name as passenger_name,
        r.flight_no,
        f.departure_at,
        ft.ticket_class,
        ft.ticket_price,
        rank() over (
            partition by p.id
            order by ft.ticket_price desc
        ) as price_rank
    from passengers p
    join flight_tickets ft on ft.passenger_id = p.id
    join flights f on ft.flight_id = f.id
    join routes r on f.route_id = r.id
) as ranked_tickets
where price_rank = 1
order by passport, departure_at, flight_no;