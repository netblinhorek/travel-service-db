-- Вопрос: Для каждой страны, в отелях которой есть оплаченные проживания,
-- выведите количество бронирований, среднюю длительность проживания в ночах
-- и суммарную выручку от проживаний, отсортировав по убыванию выручки и названию страны.
--
-- Требование: запрос должен использовать JOIN.
-- Свои запросы не должны использовать таблицы и колонки промокодов: во втором прогоне smoke alter.sql не выполняется.
--
-- Ваш SQL код здесь

select
    co.name as country_name,
    count(hs.id) as stays_count,
    round(avg(hs.check_out - hs.check_in), 2) as avg_nights,
    round(sum((hs.check_out - hs.check_in) * hs.price_per_night), 2) as total_revenue
from hotel_stays hs
join orders o on o.id = hs.order_id
join hotels h on h.id = hs.hotel_id
join cities ci on ci.id = h.city_id
join countries co on co.id = ci.country_id
where o.status = 'paid'
group by co.name
order by total_revenue desc, co.name;