-- إضافة أعمدة الإحداثيات لتتبع المندوب والعميل على Google Maps
alter table public.orders
  add column if not exists customer_lat double precision,
  add column if not exists customer_lng double precision,
  add column if not exists driver_lat double precision,
  add column if not exists driver_lng double precision;
