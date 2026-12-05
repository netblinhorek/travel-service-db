-- Перенесите данные из таблиц raw_* в ваши таблицы запросами INSERT ... SELECT.
-- Правила (подробно — PROJECT.md, раздел 8):
--   - никаких данных руками: ни email, ни номеров заказов, ни id в VALUES;
--     вручную можно задать только справочные значения (например, статусы);
--   - каждая сущность — ровно одна строка (DISTINCT);
--   - внешние ключи — через JOIN по натуральному ключу, а не числами 1, 2, 3;
--   - порядок вставки — по внешним ключам: сначала родители, потом дети;
--   - ничего не потерять: перенесите каждую строку выгрузки, NULL оставьте NULL;
--   - значения натуральных ключей (email, паспорт, номер рейса, IATA, названия) — как есть;
--   - таблицы raw_* не изменяйте и не удаляйте;
--   - файл выполняется целиком на чистой базе сразу после ddl.sql, без ошибок.
--
-- Ваш SQL код здесь

INSERT INTO countries (name)
SELECT DISTINCT country_name
FROM (
    SELECT from_country AS country_name FROM raw_flights
    UNION
    SELECT to_country FROM raw_flights
    UNION
    SELECT country FROM raw_hotels
    UNION
    SELECT from_country FROM raw_flight_orders
    UNION
    SELECT to_country FROM raw_flight_orders
    UNION
    SELECT hotel_country FROM raw_hotel_orders
) c
WHERE country_name IS NOT NULL;

INSERT INTO cities (country_id, name)
SELECT DISTINCT c.id, src.city_name
FROM (
    SELECT from_city AS city_name, from_country AS country_name FROM raw_flights
    UNION
    SELECT to_city, to_country FROM raw_flights
    UNION
    SELECT city, country FROM raw_hotels
    UNION
    SELECT from_city, from_country FROM raw_flight_orders
    UNION
    SELECT to_city, to_country FROM raw_flight_orders
    UNION
    SELECT hotel_city, hotel_country FROM raw_hotel_orders
) src
JOIN countries c ON c.name = src.country_name
WHERE src.city_name IS NOT NULL;

INSERT INTO airports (iata_code, city_id, name)
SELECT DISTINCT src.iata_code, ci.id, src.airport_name
FROM (
    SELECT from_iata AS iata_code, from_airport AS airport_name, from_city AS city_name, from_country AS country_name FROM raw_flights
    UNION
    SELECT to_iata, to_airport, to_city, to_country FROM raw_flights
    UNION
    SELECT from_iata, from_airport, from_city, from_country FROM raw_flight_orders
    UNION
    SELECT to_iata, to_airport, to_city, to_country FROM raw_flight_orders
) src
JOIN countries co ON co.name = src.country_name
JOIN cities ci ON ci.country_id = co.id AND ci.name = src.city_name;

INSERT INTO airlines (name)
SELECT DISTINCT airline_name
FROM (
    SELECT airline_name FROM raw_flights
    UNION
    SELECT airline_name FROM raw_flight_orders
) a
WHERE airline_name IS NOT NULL;

INSERT INTO routes (flight_no, airline_id, from_iata, to_iata)
SELECT DISTINCT
    src.flight_no,
    al.id,
    src.from_iata,
    src.to_iata
FROM (
    SELECT flight_no, airline_name, from_iata, to_iata FROM raw_flights
    UNION
    SELECT flight_no, airline_name, from_iata, to_iata FROM raw_flight_orders
) src
JOIN airlines al ON al.name = src.airline_name;

INSERT INTO flights (route_id, departure_at, arrival_at, base_price)
SELECT DISTINCT
    r.id,
    rf.departure_at,
    rf.arrival_at,
    rf.base_price
FROM raw_flights rf
JOIN routes r ON r.flight_no = rf.flight_no;

INSERT INTO hotels (city_id, name, stars, price_per_night)
SELECT DISTINCT
    ci.id,
    rh.hotel_name,
    rh.stars,
    rh.price_per_night
FROM raw_hotels rh
JOIN countries co ON co.name = rh.country
JOIN cities ci ON ci.country_id = co.id AND ci.name = rh.city;

INSERT INTO users (email, last_name, first_name, middle_name)
SELECT DISTINCT
    src.user_email,
    split_part(src.user_full_name, ' ', 1),
    split_part(src.user_full_name, ' ', 2),
    NULLIF(split_part(src.user_full_name, ' ', 3), '')
FROM (
    SELECT user_email, user_full_name FROM raw_flight_orders
    UNION
    SELECT user_email, user_full_name FROM raw_hotel_orders
    UNION
    SELECT user_email, user_full_name FROM raw_reviews
) src;

INSERT INTO user_phones (user_id, phone, is_primary)
SELECT DISTINCT u.id, src.phone, src.is_primary
FROM (
    SELECT user_email, user_phone_main AS phone, TRUE AS is_primary
    FROM raw_flight_orders
    WHERE user_phone_main IS NOT NULL
    UNION
    SELECT user_email, user_phone_extra, FALSE
    FROM raw_flight_orders
    WHERE user_phone_extra IS NOT NULL
    UNION
    SELECT user_email, user_phone_main, TRUE
    FROM raw_hotel_orders
    WHERE user_phone_main IS NOT NULL
    UNION
    SELECT user_email, user_phone_extra, FALSE
    FROM raw_hotel_orders
    WHERE user_phone_extra IS NOT NULL
) src
JOIN users u ON u.email = src.user_email;

INSERT INTO passengers (passport, last_name, first_name, middle_name, birth_date)
SELECT DISTINCT
    passenger_passport,
    split_part(passenger_full_name, ' ', 1),
    split_part(passenger_full_name, ' ', 2),
    NULLIF(split_part(passenger_full_name, ' ', 3), ''),
    passenger_birth_date
FROM raw_flight_orders;

INSERT INTO orders (user_id, order_number, created_at, status)
SELECT DISTINCT
    u.id,
    src.order_number,
    src.order_created_at,
    src.order_status
FROM (
    SELECT order_number, order_created_at, order_status, user_email FROM raw_flight_orders
    UNION
    SELECT order_number, order_created_at, order_status, user_email FROM raw_hotel_orders
) src
JOIN users u ON u.email = src.user_email;

INSERT INTO payments (order_id, payment_code, method, paid_at, amount)
SELECT DISTINCT
    o.id,
    src.payment_id,
    src.payment_method,
    src.paid_at,
    src.payment_amount
FROM (
    SELECT order_number, payment_id, payment_method, paid_at, payment_amount
    FROM raw_flight_orders
    WHERE payment_id IS NOT NULL
    UNION
    SELECT order_number, payment_id, payment_method, paid_at, payment_amount
    FROM raw_hotel_orders
    WHERE payment_id IS NOT NULL
) src
JOIN orders o ON o.order_number = src.order_number;

INSERT INTO flight_tickets (order_id, flight_id, passenger_id, ticket_class, ticket_price)
SELECT
    o.id,
    f.id,
    p.id,
    rfo.ticket_class,
    rfo.ticket_price
FROM raw_flight_orders rfo
JOIN orders o ON o.order_number = rfo.order_number
JOIN routes r ON r.flight_no = rfo.flight_no
JOIN flights f ON f.route_id = r.id AND f.departure_at = rfo.departure_at
JOIN passengers p ON p.passport = rfo.passenger_passport;

INSERT INTO hotel_stays (order_id, hotel_id, check_in, check_out, guests, price_per_night)
SELECT
    o.id,
    h.id,
    rho.check_in,
    rho.check_out,
    rho.guests,
    rho.price_per_night
FROM raw_hotel_orders rho
JOIN orders o ON o.order_number = rho.order_number
JOIN countries co ON co.name = rho.hotel_country
JOIN cities ci ON ci.country_id = co.id AND ci.name = rho.hotel_city
JOIN hotels h ON h.city_id = ci.id AND h.name = rho.hotel_name;

INSERT INTO reviews (user_id, hotel_id, rating, review_text, reviewed_at)
SELECT
    u.id,
    h.id,
    rr.rating,
    rr.review_text,
    rr.reviewed_at
FROM raw_reviews rr
JOIN users u ON u.email = rr.user_email
JOIN cities ci ON ci.name = rr.hotel_city
JOIN hotels h ON h.city_id = ci.id AND h.name = rr.hotel_name;