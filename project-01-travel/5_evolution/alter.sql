-- Эволюция схемы: промокоды
--
-- Сервис запускает промокоды. Промокод — это код (уникален), скидка в
-- процентах (целое число от 1 до 50) и срок действия: дата начала valid_from и
-- дата окончания valid_until (тип DATE, valid_from не позже valid_until).
-- valid_until — дата, а не момент времени: промокод действует до конца дня
-- valid_until включительно, то есть заказ, созданный в день valid_until в
-- любое время, ещё в сроке. К заказу можно применить не больше одного
-- промокода (у заказа промокода может и не быть). В alter.sql добавьте
-- промокоды из списка промокодов ниже и примените их к заказам по списку
-- применений ниже (номер заказа → код). Промокод BLACKFRIDAY50 — акция,
-- которая ещё не началась (valid_from позже «сегодня», 2026-11-01), поэтому
-- заказов с ним пока нет: ни одного применения у него быть не должно.
--
-- Промокоды (code, discount_percent, valid_from, valid_until):
--   NEWYEAR10, 10, 2026-01-01, 2026-01-10
--   MAYDAY15, 15, 2026-04-25, 2026-05-02
--   SUMMER20, 20, 2026-06-01, 2026-08-31
--   AUTUMN5, 5, 2026-10-01, 2026-10-31
--   BLACKFRIDAY50, 50, 2026-11-27, 2026-11-30
--
-- Применение к заказам (номер заказа -> код):
--   TP-10001 -> NEWYEAR10
--   TP-10010 -> NEWYEAR10
--   TP-10013 -> NEWYEAR10
--   TP-10016 -> NEWYEAR10
--   TP-10053 -> MAYDAY15
--   TP-10054 -> MAYDAY15
--   TP-10057 -> MAYDAY15
--   TP-10060 -> MAYDAY15
--   TP-10061 -> MAYDAY15
--   TP-10097 -> SUMMER20
--   TP-10113 -> SUMMER20
--   TP-10125 -> SUMMER20
--   TP-10159 -> AUTUMN5
--   TP-10162 -> AUTUMN5
--
-- Ваш SQL код здесь

create table promo_codes (
    code varchar(20) primary key,
    discount_percent int not null check (discount_percent between 1 and 50),
    valid_from date not null,
    valid_until date not null check (valid_until >= valid_from)
);
insert into promo_codes (code, discount_percent, valid_from, valid_until) values
    ('NEWYEAR10', 10, '2026-01-01', '2026-01-10'),
    ('MAYDAY15', 15, '2026-04-25', '2026-05-02'),
    ('SUMMER20', 20, '2026-06-01', '2026-08-31'),
    ('AUTUMN5', 5, '2026-10-01', '2026-10-31'),
    ('BLACKFRIDAY50', 50, '2026-11-27', '2026-11-30');

alter table orders add column promo_code varchar(20) references promo_codes(code);
update orders set promo_code = 'NEWYEAR10' where order_number in ('TP-10001', 'TP-10010', 'TP-10013', 'TP-10016');
update orders set promo_code = 'MAYDAY15' where order_number in ('TP-10053', 'TP-10054', 'TP-10057', 'TP-10060', 'TP-10061');
update orders set promo_code = 'SUMMER20' where order_number in ('TP-10097', 'TP-10113', 'TP-10125');
update orders set promo_code = 'AUTUMN5' where order_number in ('TP-10159', 'TP-10162');