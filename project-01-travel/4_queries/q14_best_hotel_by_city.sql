-- q14. Лучший отель города
--
-- Для каждого города выведите отель с наивысшей средней оценкой отзывов
-- (округлите среднюю до 2 знаков). Если лучших несколько с одинаковой оценкой,
-- выведите все. Сравнивайте точные средние, округляйте только при выводе;
-- отели без отзывов и города без отзывов не выводятся.
--
-- Вывод (колонки строго в этом порядке): city_name, hotel_name, avg_rating
-- Сортировка: city_name, hotel_name
-- Баллы: 15
--
-- Ваш SQL код здесь

select
    c.name as city_name,
    h.name as hotel_name,
    round(avg(r.rating), 2) as avg_rating
from cities c
join hotels h on c.id = h.city_id
join reviews r on h.id = r.hotel_id
group by c.id, c.name, h.id, h.name
having avg(r.rating) = (
    select max(hotel_avg)
    from (
        select avg(r2.rating) as hotel_avg
        from hotels h2
        join reviews r2 on h2.id = r2.hotel_id
        where h2.city_id = c.id
        group by h2.id
    ) as city_hotels
)
order by city_name, hotel_name;