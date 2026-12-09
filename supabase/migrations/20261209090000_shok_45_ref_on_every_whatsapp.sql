-- shok_45_ref_on_every_whatsapp
-- मालिक का नियम (2026-12-09): WhatsApp से जाने वाले हर संदेश में Ref कोड रहे — सिर्फ़ लॉगिन OTP को छोड़कर।
-- पत्र / सूचना (send-letters), स्वागत और याद दिलाने वाले संदेश में पहले से था। बाकी तीन सीधे भेजने वाले
-- फ़ंक्शन (एडमिन अलर्ट, दिन में दो बार का सार, मंज़ूरी / अस्वीकार की सूचना, मंज़ूरी पर स्वागत) में अब जुड़ता है:
-- Vivid Relay का 'unique_code':'ref' हर संदेश के नीचे अलग "Ref: XXXXXX" जोड़ता है।
-- OTP अलग रास्ते (edge function whatsapp-otp-hook) से जाता है; उसे नहीं छुआ गया।
do $$
declare f text; d text; n text;
  old constant text := $q$jsonb_build_object('to', phone, 'text', p_text)$q$;
  new constant text := $q$jsonb_build_object('to', phone, 'text', p_text, 'unique_code', 'ref')$q$;
begin
  foreach f in array array['public.shok_send_whatsapp(text,text)', 'public.notify_admin_whatsapp(text)', 'public.notify_whatsapp_phone(text,text)'] loop
    d := pg_get_functiondef(f::regprocedure);
    if position($q$'unique_code'$q$ in d) > 0 then continue; end if;
    if position(old in d) = 0 then raise exception 'shok_45: % में संदेश बनाने वाली पंक्ति नहीं मिली', f; end if;
    n := replace(d, old, new);
    execute n;
  end loop;
end $$;
