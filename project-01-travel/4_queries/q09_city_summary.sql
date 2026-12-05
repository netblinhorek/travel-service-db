-- q09. Сводка по городам
--
-- Для каждого города, где был хотя бы один вылет или хотя бы одно проживание,
-- выведите число вылетов из него и число проживаний в нём (0, если нет).
-- departures_count — число рейсов по расписанию (в исходных данных —
-- raw_flights), вылетающих из аэропортов города, включая рейсы без проданных
-- билетов; stays_count — число проживаний в отелях города в любом статусе
-- заказа.
--
-- Вывод (колонки строго в этом порядке): city_name, departures_count,
-- stays_count
-- Сортировка: city_name
-- Колонки с нулём: departures_count, stays_count. Если значения нет, выведите
-- 0 (NULL тоже допустим).
-- Баллы: 10
--
-- Ваш SQL код здесь

select
    c.name as city_name,
    case when cd.departures_count is null then 0 else cd.departures_count end as departures_count,
    case when cs.stays_count is null then 0 else cs.stays_count end as stays_count
from cities c
left join (
    select a.city_id,
           count(*) as departures_count
    from flights f
    join routes r on f.route_id = r.id
    join airports a on r.from_iata = a.iata_code
    group by a.city_id
) cd on c.id = cd.city_id
left join (
    select h.city_id,
           count(*) as stays_count
    from hotel_stays hs
    join hotels h on hs.hotel_id = h.id
    group by h.city_id
) cs on c.id = cs.city_id
where cd.departures_count is not null
   or cs.stays_count is not null
order by c.name;