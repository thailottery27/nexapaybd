# Nexa Pay (Supabase Realtime + Vercel)

## ফাইল তালিকা
- `index.html` — ইউজার প্যানেল (রিয়েলটাইম আপডেটসহ)
- `admin/index.html` — অ্যাডমিন প্যানেল
- `config.js` — Supabase URL ও Anon Key বসানোর ফাইল
- `supabase_setup.sql` — Supabase SQL Editor-এ রান করার স্ক্রিপ্ট
- `vercel.json` — Vercel কনফিগারেশন

## সেটআপ ধাপ
1. Supabase-এ নতুন প্রজেক্ট তৈরি করে `supabase_setup.sql`-এর কোড SQL Editor-এ রান করুন।
2. `config.js`-এ আপনার **Project URL** এবং **anon / publishable key** বসান।
3. এই ফোল্ডারের সব ফাইল GitHub-এ পুশ করুন।
4. Vercel-এ GitHub রিপোজিটরি ইমপোর্ট করে Deploy করুন।
