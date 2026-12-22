-- NexaPay Supabase Setup SQL (portal_state live sync + full permissions)
-- 1. portal_state টেবিল তৈরি
create table if not exists public.portal_state (
  id text primary key,
  payload jsonb not null default '{}'::jsonb,
  updated_at bigint not null default 0
);

-- 2. প্রাথমিক 'live' রো তৈরি
insert into public.portal_state (id, payload, updated_at)
values ('live', '{}'::jsonb, 0)
on conflict (id) do nothing;

-- 3. RLS চালু করা
alter table public.portal_state enable row level security;

-- 4. Schema, Table ও Sequence-এ স্পষ্ট GRANT
grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on table public.portal_state to anon, authenticated;

-- 5. anon ও authenticated রোলের জন্য সম্পূর্ণ পলিসি
drop policy if exists "portal_state_select_all" on public.portal_state;
create policy "portal_state_select_all"
  on public.portal_state
  for select
  to anon, authenticated
  using (true);

drop policy if exists "portal_state_insert_all" on public.portal_state;
create policy "portal_state_insert_all"
  on public.portal_state
  for insert
  to anon, authenticated
  with check (true);

drop policy if exists "portal_state_update_all" on public.portal_state;
create policy "portal_state_update_all"
  on public.portal_state
  for update
  to anon, authenticated
  using (true)
  with check (true);

-- 6. Realtime Publication-এ portal_state যুক্ত করা
do $$
begin
  if not exists (
    select 1
    from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'portal_state'
  ) then
    alter publication supabase_realtime add table public.portal_state;
  end if;
end $$;

-- 7. Realtime-এ পুরোনো ও নতুন রো দুটোই পাঠানোর জন্য REPLICA IDENTITY FULL
alter table public.portal_state replica identity full;
