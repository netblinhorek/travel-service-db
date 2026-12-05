-- q02. Молчаливые низкие оценки
--
-- Выведите отзывы без текста с оценкой не выше 2, оставленные пользователями с
-- email вида «…@tmail.test»: email пользователя, название отеля, оценка и дата
-- отзыва. Текст отзыва отсутствует (NULL).
--
-- Параметры:
--   email_like = %@tmail.test
--   max_rating = 2
--
-- Вывод (колонки строго в этом порядке): user_email, hotel_name, rating,
-- reviewed_at
-- Сортировка: reviewed_at, user_email
-- Баллы: 5
--
-- Ваш SQL код здесь

select u.email as user_email, h.name as hotel_name, r.rating, r.reviewed_at
from reviews r
join users u on r.user_id = u.id
join hotels h on r.hotel_id = h.id
where u.email like '%@tmail.test'
  and r.rating <= 2
  and r.review_text is null
order by r.reviewed_at, u.email;

