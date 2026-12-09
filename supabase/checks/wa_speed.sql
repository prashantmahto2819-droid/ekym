-- WhatsApp भेजने की रफ़्तार: सेटिंग और पिछले 10 दिन में असल में क्या गया (IST)
do $$
declare r record;
begin
  for r in select key, value from public.app_settings where key in ('gap_min','gap_max','welcome_daily_cap','reminder_enabled','reminder_hourly_cap','relay_session','relay_session_backup') order by key loop
    raise notice 'SET %=%', r.key, r.value; end loop;
  for r in select name, provider, gap_min_s, gap_max_s, daily_limit, status, config->>'session' as s from public.comms_channels where kind='whatsapp' loop
    raise notice 'CH % % gap %-% daily % % session=%', r.name, r.provider, r.gap_min_s, r.gap_max_s, r.daily_limit, r.status, r.s; end loop;
  for r in select d, sum(l) l, sum(w) w, sum(c) c from (
      select (sent_at at time zone 'Asia/Kolkata')::date d, count(*) l, 0 w, 0 c from public.letter_recipients where status='sent' and sent_at > now()-interval '10 days' group by 1
      union all select (coalesce(sent_at, created_at) at time zone 'Asia/Kolkata')::date, 0, count(*), 0 from public.shok_phone_welcomes where status='sent' and coalesce(sent_at, created_at) > now()-interval '10 days' group by 1
      union all select (sent_at at time zone 'Asia/Kolkata')::date, 0, 0, count(*) from public.comms_messages where kind='whatsapp' and sent_at > now()-interval '10 days' group by 1) x group by d order by d loop
    raise notice 'DAY % letters=% welcomes=% k1=%', r.d, r.l, r.w, r.c; end loop;
  -- सबसे व्यस्त घंटे (पत्र)
  for r in select to_char(date_trunc('hour', sent_at at time zone 'Asia/Kolkata'),'DD Mon HH24:00') h, count(*) n, round(extract(epoch from max(sent_at)-min(sent_at))/greatest(count(*)-1,1)) gap
           from public.letter_recipients where status='sent' and sent_at > now()-interval '10 days' group by 1 order by n desc limit 8 loop
    raise notice 'HOUR % sent=% avg_gap_s=%', r.h, r.n, r.gap; end loop;
  for r in select status, count(*) n from public.letter_recipients where coalesce(sent_at, now()) > now()-interval '3 days' group by 1 loop raise notice 'LR3d %=%', r.status, r.n; end loop;
  for r in select left(error,90) e, count(*) n from public.letter_recipients where status='failed' and error is not null group by 1 order by n desc limit 5 loop raise notice 'ERR % x%', r.e, r.n; end loop;
  for r in select id, kind, status, left(coalesce(last_error,''),120) e, (created_at at time zone 'Asia/Kolkata')::timestamp(0) c from public.letters where created_at > now()-interval '10 days' order by created_at desc limit 8 loop
    raise notice 'LETTER % % % err=%', r.c, r.kind, r.status, r.e; end loop;
  for r in select count(*) filter (where last_sent_at > now()-interval '24 hours') d1, count(*) filter (where last_sent_at > now()-interval '10 days') d10 from public.shok_reminders loop raise notice 'REMINDERS 24h=% 10d=%', r.d1, r.d10; end loop;
  for r in select status, count(*) n from public.shok_phone_welcomes group by 1 loop raise notice 'WELCOME %=%', r.status, r.n; end loop;
end $$;
