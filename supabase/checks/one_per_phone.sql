-- एक पत्र में एक नंबर की एक ही पंक्ति (सब कुछ वापस हो जाता है)
do $$
declare l uuid; n int; kept text; own uuid;
begin
  select id into l from public.letters order by created_at limit 1;
  select id into own from public.members where is_head limit 1;
  insert into public.letter_recipients(letter_id, recipient_name, phone, status, via_member_id) values
    (l, 'पुत्र क', '919999900001', 'queued', own), (l, 'पिता', '919999900001', 'queued', null), (l, 'पुत्र ख', '919999900001', 'queued', own),
    (l, 'अकेला', '919999900002', 'queued', null);
  select count(*), max(recipient_name) filter (where phone = '919999900001') into n, kept from public.letter_recipients where letter_id = l and phone like '9199999000%';
  raise notice 'rows=% (चाहिए 2) kept=% (चाहिए पिता)', n, kept;
  insert into public.letter_recipients(letter_id, recipient_name, phone, status) values (l, 'दूसरी बार', '919999900002', 'queued');
  select count(*) into n from public.letter_recipients where letter_id = l and phone = '919999900002';
  raise notice 'second insert rows=% (चाहिए 1)', n;
  insert into public.letter_recipients(letter_id, recipient_name, phone, status) values (l, 'बदला नंबर', '919999900003', 'queued');
  update public.letter_recipients set phone = '919999900001' where letter_id = l and phone = '919999900003';
  select status into kept from public.letter_recipients where letter_id = l and recipient_name = 'बदला नंबर';
  raise notice 'reroute onto used phone → status=% (चाहिए failed)', kept;
end $$;
