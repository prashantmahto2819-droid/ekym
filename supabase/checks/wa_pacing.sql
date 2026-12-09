do $$
declare r record;
begin
  for r in select key, value from public.app_settings where key in ('gap_min','gap_max','send_hourly_cap','send_daily_cap','welcome_daily_cap') order by key loop raise notice 'SET %=%', r.key, r.value; end loop;
  for r in select kind, status, (next_send_at at time zone 'Asia/Kolkata')::timestamp(0) n, left(coalesce(last_error,''),70) e from public.letters where status in ('queued','sending') loop raise notice 'LETTER % % next=% %', r.kind, r.status, r.n, r.e; end loop;
  raise notice 'welcome one per run=%', (pg_get_functiondef('public.shok_send_phone_welcomes()'::regprocedure) like '%limit least(1, cap%');
end $$;
