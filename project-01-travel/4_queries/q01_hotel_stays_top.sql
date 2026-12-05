-- q01. Самые дорогие проживания
--
-- Выведите 10 самых дорогих проживаний в отелях: номер заказа, отель и город
-- одной строкой в формате «Отель, Город», дату заезда, количество ночей (выезд
-- минус заезд) и стоимость проживания. nights — целое число ночей (дата выезда
-- минус дата заезда); total_cost = nights × цена за ночь отеля.
--
-- Параметры:
--   limit = 10
--
-- Вывод (колонки строго в этом порядке): order_number, hotel_city, check_in,
-- nights, total_cost
-- Сортировка: total_cost DESC, order_number, check_in
-- Баллы: 5
--
-- Ваш SQL код здесь

select
    o.order_number,
    h.name || ', ' || c.name as hotel_city,
    hs.check_in,
    (hs.check_out - hs.check_in) as nights,
    (hs.check_out - hs.check_in) * hs.price_per_night as total_cost
from hotel_stays hs
join orders o on hs.order_id = o.id
join hotels h on hs.hotel_id = h.id
join cities c on h.city_id = c.id
order by total_cost desc, o.order_number, hs.check_in
limit 10;