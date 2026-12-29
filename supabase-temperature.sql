-- Temperature / Температура: замеры температуры. Run once in Supabase SQL editor (safe to re-run).
create table if not exists temperature_entries (
  id          bigint primary key,
  created_at  timestamptz default now(),
  child       text not null check (child in ('lev','mark')),
  date        date not null,
  time        text not null,                  -- 'HH:MM'
  temp_c      numeric(3,1) not null check (temp_c between 34 and 43),
  method      text check (method in ('armpit','ear','forehead','rectal')),
  medicine    text check (medicine in ('nurofen','paracetamol','cefekon')),  -- null = не давали
  med_dose    text,                           -- '5 ml', '6 ml', '1 pc' на момент приёма
  med_at      timestamptz,                    -- когда дали
  note        text default ''
);
create index if not exists temperature_entries_child_date on temperature_entries(child, date);
alter table temperature_entries enable row level security;
drop policy if exists "public_all" on temperature_entries;
create policy "public_all" on temperature_entries for all using (true) with check (true);
-- С 30.10.2026 новые таблицы не попадают в Data API сами: права нужны явно
grant select, insert, update, delete on temperature_entries to anon, authenticated;
do $$ begin
  alter publication supabase_realtime add table temperature_entries;
exception when duplicate_object then null; end $$;
