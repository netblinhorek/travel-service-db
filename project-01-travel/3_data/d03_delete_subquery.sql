-- d03. Удаление отзывов без проживания
--
-- Удалите отзывы пользователей, которые ни разу не жили в отеле, о котором
-- оставили отзыв (используйте DELETE с подзапросом). Заказы учитываются в
-- любом статусе заказа.
--
-- Ваш SQL код здесь
delete from reviews r
where not exists (
    select 1
    from orders o
    join hotel_stays hs on o.id = hs.order_id
    where hs.hotel_id = r.hotel_id and o.user_id = r.user_id
);
