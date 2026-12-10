-- हाल के पत्र / सूचना: कितने गए, कितने बाकी, कब
do $$
declare r record;
begin
  for r in select l.id, l.kind, l.status, coalesce(l.title, l.deceased_name) t, (l.created_at at time zone 'Asia/Kolkata')::timestamp(0) c,
                  (l.next_send_at at time zone 'Asia/Kolkata')::timestamp(0) nx, left(coalesce(l.last_error,''),160) e,
                  count(*) filter (where x.status='sent') s, count(*) filter (where x.status in ('queued','sending')) q, count(*) filter (where x.status='failed') f,
                  (min(x.sent_at) at time zone 'Asia/Kolkata')::timestamp(0) s1, (max(x.sent_at) at time zone 'Asia/Kolkata')::timestamp(0) s2,
                  count(*) filter (where x.delivered_at is not null) dl, count(*) filter (where x.read_at is not null) rd
           from public.letters l join public.letter_recipients x on x.letter_id = l.id where l.created_at > now() - interval '4 days' group by l.id order by l.created_at loop
    raise notice 'L % [%] % created=% sent=% queued=% failed=% first=% last=% next=% delivered=% read=% note=%', r.kind, r.status, left(r.t,40), r.c, r.s, r.q, r.f, r.s1, r.s2, r.nx, r.dl, r.rd, r.e;
  end loop;
  for r in select to_char(date_trunc('hour', sent_at at time zone 'Asia/Kolkata'),'DD Mon HH24:00') h, count(*) n from public.letter_recipients where status='sent' and sent_at > now()-interval '36 hours' group by 1 order by min(sent_at) loop
    raise notice 'HOUR % sent=%', r.h, r.n; end loop;
  for r in select left(error,100) e, count(*) n from public.letter_recipients where status='failed' and coalesce(sent_at, now()) > now()-interval '4 days' group by 1 loop raise notice 'FAIL % x%', r.e, r.n; end loop;
  for r in select key, value from public.app_settings where key in ('gap_min','gap_max','send_hourly_cap','send_daily_cap','relay_session','relay_session_backup') order by key loop raise notice 'SET %=%', r.key, r.value; end loop;
end $$;
