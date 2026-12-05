-- Создайте схему базы данных: все таблицы, первичные и внешние ключи, ограничения
-- (UNIQUE, NOT NULL, CHECK) и типы данных по вашей ER-диаграмме.
--
-- Общее требование: оплата (payment) — отдельная сущность, а не поле заказа;
-- пассажир и пользователь — разные сущности (пассажир ≠ пользователь).
-- Правила целостности из negative_tests.sql должны обеспечиваться самой схемой.
--
-- Ваш SQL код здесь

create table countries (
    id serial primary key,
    name varchar(100) not null unique
);

create table cities (
    id serial primary key,
    country_id integer not null references countries(id) on delete restrict, -- нельзя удалить страну, пока в ней есть города
    name varchar(100) not null,
    constraint uq_city_country unique(country_id, name)
);

create table airports (
    iata_code char(3) primary key check (iata_code ~ '^[A-Z]{3}$'),
    city_id integer not null references cities(id) on delete restrict, -- нельзя удалить город, пока к нему привязаны аэропорты
    name varchar(100) not null
);

create table airlines (
    id serial primary key,
    name varchar(150) not null unique
);

create table routes (
    id serial primary key,
    flight_no varchar(20) not null unique,
    airline_id integer not null references airlines(id) on delete restrict, -- нельзя удалить авиакомпанию, пока за ней закреплены маршруты
    from_iata char(3) not null references airports(iata_code) on delete restrict, -- нельзя удалить аэропорт вылета, используемый в маршрутах
    to_iata char(3) not null references airports(iata_code) on delete restrict, -- нельзя удалить аэропорт прилёта, используемый в маршрутах
    constraint chk_routes_diff_airports check (from_iata <> to_iata)
);

create table flights (
    id serial primary key,
    route_id integer not null references routes(id) on delete restrict, -- нельзя удалить маршрут, по которому запланированы вылеты
    departure_at timestamp not null,
    arrival_at timestamp not null,
    base_price numeric(10, 2) not null check (base_price > 0),
    constraint uq_flights_route_dep unique (route_id, departure_at),
    constraint chk_flights_arrival_after_dep check (arrival_at > departure_at)
);

create table hotels (
    id serial primary key,
    city_id integer not null references cities(id) on delete restrict, -- нельзя удалить город, пока в нём числятся отели
    name varchar(150) not null,
    stars integer not null check (stars between 1 and 5),
    price_per_night numeric(10, 2) not null check (price_per_night > 0),
    constraint uq_hotel_city_name unique(city_id, name)
);

create table users (
    id serial primary key,
    email varchar(255) not null unique,
    last_name varchar(100) not null,
    first_name varchar(100) not null,
    middle_name varchar(100)
);

create table user_phones (
    id serial primary key,
    user_id integer not null references users(id) on delete cascade, -- при удалении пользователя его контактные телефоны удаляются каскадно
    phone varchar(30) not null,
    is_primary boolean not null default true,
    constraint uq_user_phones_user_phone unique(user_id, phone)
);

create table passengers (
    id serial primary key,
    passport varchar(20) not null unique,
    last_name varchar(100) not null,
    first_name varchar(100) not null,
    middle_name varchar(100),
    birth_date date not null
);

create table orders (
    id serial primary key,
    user_id integer not null references users(id) on delete restrict, -- нельзя удалить пользователя, у которого есть история заказов
    order_number varchar(20) not null unique,
    created_at timestamp not null,
    status varchar(20) not null default 'created' check (status in ('created', 'paid', 'cancelled'))
);

create table payments (
    id serial primary key,
    order_id integer not null unique references orders(id) on delete cascade, -- оплата не существует без заказа и удаляется вместе с ним
    payment_code varchar(50) not null unique,
    method varchar(20) not null check (method in ('card', 'sbp', 'wallet')),
    paid_at timestamp not null,
    amount numeric(10, 2) not null check (amount > 0)
);

create table flight_tickets (
    id serial primary key,
    order_id integer not null references orders(id) on delete cascade, -- позиции заказа (билеты) удаляются каскадно при удалении заказа
    flight_id integer not null references flights(id) on delete restrict, -- нельзя удалить рейс, на который уже оформлены билеты
    passenger_id integer not null references passengers(id) on delete restrict, -- нельзя удалить пассажира, пока у него есть оформленные билеты
    ticket_class varchar(20) not null default 'economy' check (ticket_class in ('economy', 'comfort', 'business')),
    ticket_price numeric(10, 2) not null check (ticket_price > 0),
    constraint uq_ticket_order_flight_passenger unique (order_id, flight_id, passenger_id)
);

create table hotel_stays (
    id serial primary key,
    order_id integer not null references orders(id) on delete cascade, -- позиции заказа (бронирования отелей) удаляются каскадно при удалении заказа
    hotel_id integer not null references hotels(id) on delete restrict, -- нельзя удалить отель, по которому есть истории бронирований
    check_in date not null,
    check_out date not null,
    guests integer not null default 1 check (guests > 0),
    price_per_night numeric(10, 2) not null check (price_per_night > 0),
    constraint chk_hotel_stays_checkout_after_checkin check (check_out > check_in)
);

create table reviews (
    id serial primary key,
    user_id integer not null references users(id) on delete cascade, -- при удалении пользователя его отзывы удаляются
    hotel_id integer not null references hotels(id) on delete cascade, -- при удалении отеля отзывы о нём удаляются вместе с ним
    rating integer not null check (rating between 1 and 5),
    review_text text,
    reviewed_at timestamp not null
);