-- q03. Московские рейсы октября
--
-- Выведите рейсы, вылетающие из московских аэропортов (SVO, DME, VKO) за
-- период с 1 по 31 октября 2026 года включительно с базовой ценой от 5000 до
-- 15000 включительно: номер рейса, время вылета, IATA вылета и прилёта,
-- базовая цена.
--
-- Параметры:
--   iata = SVO, DME, VKO
--   date_from = 2026-10-01
--   date_to = 2026-10-31
--   price_min = 5000
--   price_max = 15000
--
-- Вывод (колонки строго в этом порядке): flight_no, departure_at, from_iata,
-- to_iata, base_price
-- Сортировка: departure_at, flight_no
-- Баллы: 5
--
-- Ваш SQL код здесь

select r.flight_no, f.departure_at, r.from_iata, r.to_iata, f.base_price
from flights f
join routes r on r.id = f.route_id
where r.from_iata in ('SVO', 'DME', 'VKO')
  and f.departure_at >= '2026-10-01' and f.departure_at < '2026-11-01'
  and f.base_price between 5000 and 15000 
order by f.departure_at, r.flight_no;
