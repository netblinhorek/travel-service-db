-- q13. Первые заказы
--
-- Для каждого пользователя, сделавшего заказы, выведите его самый первый
-- заказ: email, номер заказа, дата создания. При равенстве created_at берите
-- заказ с меньшим номером.
--
-- Вывод (колонки строго в этом порядке): user_email, order_number, created_at
-- Сортировка: user_email
-- Баллы: 10
--
-- Ваш SQL код здесь

select
    user_email,
    order_number,
    created_at
from (
    select
        u.email as user_email,
        o.order_number,
        o.created_at,
        row_number() over (
            partition by u.id
            order by o.created_at, o.order_number
        ) as rn
    from users u
    join orders o on u.id = o.user_id
) as ranked_orders
where rn = 1
order by user_email;
