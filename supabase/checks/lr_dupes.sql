do $$
declare r record;
begin
  for r in select tgname, pg_get_triggerdef(oid) d from pg_trigger where tgrelid='public.letter_recipients'::regclass and not tgisinternal loop raise notice 'TRG % | %', r.tgname, left(r.d,160); end loop;
  for r in select column_name from information_schema.columns where table_schema='public' and table_name='letter_recipients' order by ordinal_position loop raise notice 'COL %', r.column_name; end loop;
  for r in select l.kind, (l.created_at at time zone 'Asia/Kolkata')::date d, l.status, count(*) n, count(distinct x.phone) ph, max(c) mx from public.letters l join (select letter_id, phone, count(*) over (partition by letter_id, phone) c from public.letter_recipients) x on x.letter_id=l.id group by l.id order by l.created_at desc limit 12 loop
    raise notice 'L % % % rows=% phones=% max_same_phone=%', r.d, r.kind, r.status, r.n, r.ph, r.mx; end loop;
end $$;
