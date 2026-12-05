-- e01. Использование промокодов
--
-- Для каждого промокода выведите код, скидку в процентах, число заказов с этим
-- промокодом (независимо от оплаты и статуса заказа) и суммарную скидку:
-- ROUND(сумма по оплаченным заказам (сумма оплаты × процент / 100), 2);
-- оплаченный заказ — заказ со статусом paid, у него есть оплата. У
-- неиспользованного промокода число применений равно 0, суммарная скидка — 0;
-- если промокод применён только к неоплаченным заказам, суммарная скидка — 0.
--
-- Вывод (колонки строго в этом порядке): promo_code, discount_percent,
-- uses_count, total_discount
-- Сортировка: promo_code
-- Колонки с нулём: total_discount. Если значения нет, выведите 0 (NULL тоже
-- допустим).
--
-- Ваш SQL код здесь

select
    pc.code as promo_code,
    pc.discount_percent,
    count(o.id) as uses_count,
    round(sum(pay.amount * pc.discount_percent / 100.0), 2) as total_discount
from promo_codes pc
left join orders o on pc.code = o.promo_code
left join payments pay on o.id = pay.order_id
                      and o.status = 'paid'
group by pc.code, pc.discount_percent
order by pc.code;
