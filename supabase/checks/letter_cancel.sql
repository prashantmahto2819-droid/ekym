do $$
declare r record;
begin
  for r in select conname, pg_get_constraintdef(oid) d from pg_constraint where conrelid = 'public.letters'::regclass and contype = 'c' loop raise notice 'CHK % %', r.conname, left(r.d, 200); end loop;
  for r in select tgname from pg_trigger where tgrelid = 'public.letters'::regclass and not tgisinternal loop raise notice 'TRG %', r.tgname; end loop;
  raise notice 'fn=%', to_regprocedure('public.shok_letter_cancel(uuid)');
  for r in select kind, status, cancelled_at is not null c, left(coalesce(last_error,''),80) e from public.letters where created_at > now() - interval '4 days' loop raise notice 'L % % cancelled=% %', r.kind, r.status, r.c, r.e; end loop;
end $$;
