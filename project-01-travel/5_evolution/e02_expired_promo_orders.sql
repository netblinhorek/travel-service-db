-- e02. Просроченные промокоды
--
-- Выведите заказы, в которых промокод применён после окончания срока его
-- действия: номер заказа, код, дата и время создания заказа и дата окончания
-- действия. valid_until — дата (DATE); промокод действует до конца дня
-- valid_until включительно, поэтому заказ, созданный в день valid_until в
-- любое время, не просрочен, а созданный на следующий день или позже —
-- просрочен.
--
-- Вывод (колонки строго в этом порядке): order_number, promo_code, created_at,
-- valid_until
-- Сортировка: order_number
--
-- Ваш SQL код здесь

select
    o.order_number,
    p.code as promo_code,
    o.created_at,
    p.valid_until
from orders o
join promo_codes p on o.promo_code = p.code
where o.created_at >= p.valid_until + 1
order by o.order_number;
