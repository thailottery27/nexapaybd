-- Supabase SQL Editor-এ রান করুন
create table if not exists public.user_accounts (
  id uuid primary key default gen_random_uuid(),
  user_email text unique not null,
  balance numeric not null default 0,
  status text not null default 'active',
  updated_at timestamptz not null default now()
);

alter table public.user_accounts enable row level security;

-- রিয়েলটাইম পাবলিকেশনে টেবিল যুক্ত করুন
alter publication supabase_realtime add table public.user_accounts;

-- টেস্টের জন্য একটি স্যাম্পল ইউজার (চাইলে পরিবর্তন করুন)
insert into public.user_accounts (user_email, balance, status)
values ('user@example.com', 500, 'active')
on conflict (user_email) do nothing;
