-- shok_48_one_message_per_phone
-- मालिक का नियम (2026-12-14): एक शोकपत्र / सूचना एक मोबाइल नंबर पर एक ही बार जाए।
-- पहले: जिन सदस्यों का अपना नंबर नहीं होता उनका कार्ड पुत्र / मुखिया / परिवार के मुख्य नंबर पर जाता है, इसलिए एक ही
-- नंबर पर एक पत्र के कई कार्ड पहुँच जाते थे (9 दिसंबर की सूचना में 10 नंबरों पर दो-दो)।
-- अब: पाने वालों की सूची बनते ही हर पत्र में हर नंबर की एक ही पंक्ति रखी जाती है। कौन-सी रखी जाए:
--   1) जिसका वह अपना नंबर है  2) मुखिया  3) जो पहले बनी।  जो संदेश जा चुका / जा रहा है वह हमेशा रहता है।
create or replace function public.trg_letter_recipient_one_per_phone() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  delete from public.letter_recipients d
   using (
     select r.id,
            row_number() over (partition by r.letter_id, r.phone
                               order by (r.status in ('sent', 'sending')) desc, (r.via_member_id is null) desc,
                                        coalesce(m.is_head, false) desc, r.created_at, r.id) as rn
       from public.letter_recipients r
       left join public.members m on m.id = r.member_id
      where r.letter_id in (select distinct letter_id from new_rows)
        and r.phone is not null and r.phone <> ''
        and r.status in ('queued', 'sending', 'sent')
   ) x
   where d.id = x.id and x.rn > 1 and d.status = 'queued';
  return null;
end $$;
drop trigger if exists trg_letter_recipient_one_per_phone on public.letter_recipients;
create trigger trg_letter_recipient_one_per_phone after insert on public.letter_recipients
  referencing new table as new_rows for each statement execute function public.trg_letter_recipient_one_per_phone();

-- नंबर बाद में बदले (WhatsApp न होने पर दूसरा नंबर): अगर उस नंबर पर यही पत्र पहले से है तो यह पंक्ति नहीं जाती
create or replace function public.trg_letter_recipient_phone_once() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if new.phone is distinct from old.phone and new.phone is not null and new.status in ('queued', 'sending')
     and exists (select 1 from public.letter_recipients o where o.letter_id = new.letter_id and o.id <> new.id
                  and o.phone = new.phone and o.status in ('queued', 'sending', 'sent')) then
    new.status := 'failed';
    new.error := 'इस नंबर पर यही पत्र पहले से जा रहा है (एक नंबर पर एक ही बार)';
  end if;
  return new;
end $$;
drop trigger if exists trg_letter_recipient_phone_once on public.letter_recipients;
create trigger trg_letter_recipient_phone_once before update of phone on public.letter_recipients
  for each row execute function public.trg_letter_recipient_phone_once();
