-- shok_47_cancel_letter
-- मालिक की माँग (2026-12-10): जो पत्र / सूचना कतार में है या भेजी जा रही है, उसे रद्द करने का विकल्प।
-- जो संदेश जा चुके वे जा चुके; बाकी (queued / sending) रद्द होते हैं और फिर कभी नहीं जाते।
-- रद्द कौन कर सकता है: जिसने बनाया, शोकपत्र का एडमिन, या संस्था का 'family.manage' वाला एडमिन।
alter table public.letters add column if not exists cancelled_at timestamptz;
alter table public.letters add column if not exists cancelled_by uuid references auth.users(id) on delete set null;

create or replace function public.shok_letter_cancel(p_letter uuid)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare l record; n int; s int;
begin
  select * into l from public.letters where id = p_letter for update;
  if l.id is null then raise exception 'यह पत्र नहीं मिला'; end if;
  if not (l.created_by = auth.uid() or public.is_admin()
          or (l.organization_id is not null and core.can(l.organization_id, 'family.manage'))) then
    raise exception 'इसे रद्द करने की अनुमति नहीं है';
  end if;
  if l.status not in ('queued', 'sending', 'pending_approval') then
    raise exception 'यह पत्र अभी भेजा नहीं जा रहा है, इसलिए रद्द करने को कुछ नहीं है';
  end if;
  update public.letter_recipients set status = 'failed', error = 'भेजना रद्द किया गया'
   where letter_id = p_letter and status in ('queued', 'sending');
  get diagnostics n = row_count;
  select count(*) into s from public.letter_recipients where letter_id = p_letter and status = 'sent';
  update public.letters
     set status = case when s > 0 then 'done' else 'failed' end,
         cancelled_at = now(), cancelled_by = auth.uid(), next_send_at = null, lock_until = null,
         last_error = 'भेजना रद्द किया गया: ' || n || ' संदेश नहीं भेजे गए' || case when s > 0 then ' (' || s || ' पहले जा चुके थे)' else '' end
   where id = p_letter;
  return jsonb_build_object('ok', true, 'cancelled', n, 'sent', s);
end $$;
revoke all on function public.shok_letter_cancel(uuid) from public, anon;
grant execute on function public.shok_letter_cancel(uuid) to authenticated;
