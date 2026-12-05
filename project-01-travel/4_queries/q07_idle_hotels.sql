-- q07. Отели без заездов
--
-- Выведите отели, в которых не было ни одного заезда с 1 по 30 сентября 2026
-- года включительно: название отеля и город. Отели вообще без проживаний тоже
-- входят.
--
-- Параметры:
--   check_in_from = 2026-09-01
--   check_in_to = 2026-09-30
--
-- Вывод (колонки строго в этом порядке): hotel_name, city_name
-- Сортировка: hotel_name
-- Баллы: 10
--
-- Ваш SQL код здесь

select h.name as hotel_name,
       c.name as city_name
from hotels h
join cities c on h.city_id = c.id
where not exists (
    select 1
    from hotel_stays hs
    where hs.hotel_id = h.id
      and hs.check_in between '2026-09-01' and '2026-09-30'
)
order by h.name;