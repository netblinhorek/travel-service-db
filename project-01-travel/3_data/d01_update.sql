-- d01. Отмена неоплаченных заказов
--
-- Переведите в статус cancelled все заказы в статусе created без оплаты,
-- созданные раньше 2026-10-01. Оплаченные и более новые заказы затрагивать
-- нельзя.
--
-- Ваш SQL код здесь

update orders o
set status = 'cancelled'
where o.status = 'created'
  and o.created_at < '2026-10-01'
  and not exists (
    select 1
    from payments p
    where p.order_id = o.id
);
