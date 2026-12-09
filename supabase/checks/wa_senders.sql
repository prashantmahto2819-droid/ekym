-- कौन-से DB फ़ंक्शन सीधे Vivid Relay को संदेश भेजते हैं, और 'text' कैसे बनता है
do $$
declare r record; m text;
begin
  for r in select n.nspname, p.proname, p.oid, pg_get_functiondef(p.oid) as def from pg_proc p join pg_namespace n on n.oid = p.pronamespace
           where p.prokind = 'f' and n.nspname in ('public','core','comms') and p.prosrc ilike '%/send%' and p.prosrc ilike '%http_post%' loop
    raise notice 'FN %.%(%) ref=%', r.nspname, r.proname, pg_get_function_identity_arguments(r.oid), (r.def ilike '%Ref: %' or r.def ilike '%wa_ref%');
    for m in select (regexp_matches(r.def, '[^\n]*''text''[^\n]*', 'g'))[1] loop raise notice '   | %', left(btrim(m), 230); end loop;
  end loop;
end $$;
