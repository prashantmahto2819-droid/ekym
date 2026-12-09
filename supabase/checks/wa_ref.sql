-- हर सीधे भेजने वाले फ़ंक्शन में Ref कोड है या नहीं
do $$
declare r record;
begin
  for r in select p.proname, (pg_get_functiondef(p.oid) ilike '%unique_code%') as has_ref from pg_proc p join pg_namespace n on n.oid = p.pronamespace
           where n.nspname = 'public' and p.prokind = 'f' and p.prosrc ilike '%/send%' and p.prosrc ilike '%http_post%' and p.prosrc ilike '%''text''%' loop
    raise notice '% ref=%', r.proname, r.has_ref;
  end loop;
end $$;
