-- Негативные тесты: для каждого правила напишите оператор (INSERT/UPDATE/DELETE),
-- который нарушает правило; база должна отклонить его с указанным SQLSTATE.
-- Оператор пишите под маркером «-- test: ...».
-- Правила S1 и S2 обязательны, S3 — по желанию.

-- test: R01
-- Два пассажира с одним номером паспорта
-- Ожидаемый SQLSTATE: 23505
-- Ваш SQL код здесь
insert into passengers (passport, last_name, first_name, middle_name, birth_date)
values ('4510 123456', 'Тестов', 'Тест', 'Тестович', '1990-01-01');
-- test: R02
-- Два пользователя с одним email
-- Ожидаемый SQLSTATE: 23505
-- Ваш SQL код здесь
insert into users (email, last_name, first_name, middle_name)
values ('anna.volkova@tmail.test', 'Тестова', 'Анна', 'Тестовна');
-- test: R03
-- Билет на несуществующий рейс
-- Ожидаемый SQLSTATE: 23503
-- Ваш SQL код здесь
insert into flight_tickets (order_id, flight_id, passenger_id, ticket_class, ticket_price)
values (
    (SELECT id FROM orders LIMIT 1),
    -999999,
    (SELECT id FROM passengers LIMIT 1),
    'economy',
    5000.00
);
-- test: R04
-- Прилёт не позже вылета
-- Ожидаемый SQLSTATE: 23514
-- Ваш SQL код здесь
insert into flights (route_id, departure_at, arrival_at, base_price)
values (
    (SELECT id FROM routes LIMIT 1),
    '2026-11-10 12:00:00',
    '2026-11-10 12:00:00',
    5000.00
);
-- test: R05
-- Выезд из отеля не позже заезда
-- Ожидаемый SQLSTATE: 23514
-- Ваш SQL код здесь
insert into hotel_stays (order_id, hotel_id, check_in, check_out, guests, price_per_night)
values (
    (SELECT id FROM orders LIMIT 1),
    (SELECT id FROM hotels LIMIT 1),
    '2026-11-10',
    '2026-11-09',
    1,
    5000.00
);
-- test: R06
-- Звёзды отеля вне 1..5
-- Ожидаемый SQLSTATE: 23514
-- Ваш SQL код здесь
insert into hotels (city_id, name, stars, price_per_night)
values (
    (SELECT id FROM cities LIMIT 1),
    'Тестовый отель',
    6,
    5000.00
);
-- test: R07
-- Оценка отзыва вне 1..5
-- Ожидаемый SQLSTATE: 23514
-- Ваш SQL код здесь
insert into reviews (user_id, hotel_id, rating, review_text, reviewed_at)
values (
    (SELECT id FROM users LIMIT 1),
    (SELECT id FROM hotels LIMIT 1),
    6,
    'Отличный отель!',
    '2026-11-10 12:00:00'
);
-- test: R08
-- Отрицательная или нулевая цена билета
-- Ожидаемый SQLSTATE: 23514
-- Ваш SQL код здесь
insert into flight_tickets (order_id, flight_id, passenger_id, ticket_class, ticket_price)
values (
    (SELECT id FROM orders LIMIT 1),
    (SELECT id FROM flights LIMIT 1),
    (SELECT id FROM passengers LIMIT 1),
    'economy',
    -1000.00
); 
-- test: R09
-- Вторая оплата одного и того же заказа
-- Ожидаемый SQLSTATE: 23505
-- Ваш SQL код здесь
insert into payments (order_id, payment_code, method, paid_at, amount)
values (
    (SELECT order_id FROM payments LIMIT 1),
    'TRX_DUPLICATE_TEST',
    'card',
    '2026-11-10 12:00:00',
    5000.00
);
-- test: R10
-- Заказ без пользователя
-- Ожидаемый SQLSTATE: 23502
-- Ваш SQL код здесь
insert into orders (user_id, order_number, created_at, status)
values (
    NULL,
    'ORD123456',
    '2026-11-10 12:00:00',
    'created'
);
-- test: R11
-- Статус заказа не из списка (created, paid, cancelled)
-- Ожидаемый SQLSTATE: 23514
-- Ваш SQL код здесь
insert into orders (user_id, order_number, created_at, status)
values (
    (SELECT id FROM users LIMIT 1),
    'ORD123457',
    '2026-11-10 12:00:00',
    'processing'
);
-- test: R12
-- Удаление рейса, на который проданы билеты
-- Ожидаемый SQLSTATE: 23503
-- Ваш SQL код здесь
delete from flights where id = (SELECT flight_id FROM flight_tickets LIMIT 1);
-- test: S1
-- Сформулируйте своё правило:
-- Отрицательная или нулевая сумма оплаты
-- Ожидаемый SQLSTATE: 23514
-- Ваш SQL код здесь
insert into payments (order_id, payment_code, method, paid_at, amount)
values (
    (SELECT id FROM orders WHERE status = 'created' LIMIT 1),
    'PAY123456',
    'card',
    '2026-11-10 12:00:00',
    -5000.00
);
-- test: S2
-- Сформулируйте своё правило:
-- Недопустимый класс билета (не из списка economy, comfort, business)
-- Ожидаемый SQLSTATE: 23514
-- Ваш SQL код здесь
insert into flight_tickets (order_id, flight_id, passenger_id, ticket_class, ticket_price)
values (
    (SELECT id FROM orders LIMIT 1),
    (SELECT id FROM flights LIMIT 1),
    (SELECT id FROM passengers LIMIT 1),
    'luxury',
    10000.00
);
-- test: S3
-- Сформулируйте своё правило (S3 — по желанию):
-- Аэропорт вылета совпадает с аэропортом прилёта
-- Ожидаемый SQLSTATE: 23514
-- Ваш SQL код здесь
insert into routes (flight_no, airline_id, from_iata, to_iata)
values (
    'TST000',
    (SELECT id FROM airlines LIMIT 1),
    'SVO',
    'SVO'
);