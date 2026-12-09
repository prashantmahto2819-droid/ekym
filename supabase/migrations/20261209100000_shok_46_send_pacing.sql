-- shok_46_send_pacing
-- 2026-12-09: एक सूचना के 74 संदेश ~50 मिनट में गए (औसत 40 सेकंड पर एक) और WhatsApp ने भेजने वाले नंबर पर 24 घंटे की रोक लगा दी।
-- कारण: send-letters में अधिकतम अंतराल 25 सेकंड पर अटका था, इसलिए सेटिंग का 30–90 सेकंड माना ही नहीं जा रहा था।
-- अब: (1) letters.next_send_at — अगला संदेश इस समय से पहले नहीं (लंबे अंतराल, घंटे / दिन की सीमा और रोक के बाद के ठहराव के लिए)
--     (2) सेटिंग send_hourly_cap / send_daily_cap  (3) धीमे डिफ़ॉल्ट  (4) स्वागत संदेश भी धीमे।
alter table public.letters add column if not exists next_send_at timestamptz;

insert into public.app_settings(key, value) values ('send_hourly_cap', '30'), ('send_daily_cap', '200') on conflict (key) do nothing;
update public.app_settings set value = '60'  where key = 'gap_min' and coalesce(nullif(value, '')::int, 0) < 60;
update public.app_settings set value = '150' where key = 'gap_max' and coalesce(nullif(value, '')::int, 0) < 150;
update public.app_settings set value = '40'  where key = 'welcome_daily_cap' and coalesce(nullif(value, '')::int, 0) > 40;

-- जो पत्र / सूचना अभी कतार में हैं: नंबर पर लगी 24 घंटे की रोक निकलने तक ठहरे रहें, फिर नई (धीमी) रफ़्तार से जाएँ
update public.letters set next_send_at = now() + interval '24 hours'
 where status in ('queued', 'sending') and (next_send_at is null or next_send_at < now() + interval '24 hours');

-- स्वागत संदेश: हर 2 मिनट में 3 की जगह 1
do $$
declare d text; n text;
begin
  d := pg_get_functiondef('public.shok_send_phone_welcomes()'::regprocedure);
  n := replace(d, 'limit least(3, cap', 'limit least(1, cap');
  if n <> d then execute n; else raise notice 'shok_46: welcome batch pattern not found (already changed?)'; end if;
end $$;
