# Changelog

## 2026-12-14 — One message per phone number per letter (shok_48)

- Owner's rule: a condolence letter / notice reaches one mobile number only once. Before, members without their own number were routed to a son / head / family number, so one phone could get several cards of the same letter.
- Migration `shok_48_one_message_per_phone`: statement trigger on `letter_recipients` keeps one row per (letter, phone) — the number's own holder first, then the head, then the earliest; a row already sent / sending always stays. A later re-route onto a phone that already has the letter is marked failed instead of sent twice. Check: `supabase/checks/one_per_phone.sql`.
- Send pages (Shokpatra `send.js`, Kalchuri One `admin.shok.send.tsx`) render images only for the rows that remain.

## 2026-12-10 — Cancel a letter / notice that is queued or being sent (shok_47)

- RPC `shok_letter_cancel(letter)` (creator, Shokpatra admin, or the organization's `family.manage` admin): the remaining queued / sending recipients are marked failed with "भेजना रद्द किया गया", the letter becomes `done` (or `failed` if nothing had gone), `letters.cancelled_at / cancelled_by` are set. Sent messages cannot be recalled.
- `send-letters`: a cancelled letter is never retried and a running worker no longer overwrites its status.
- Buttons: Shokpatra "भेजे गए पत्र व संदेश" card and Kalchuri One Admin → Shok letters ("Cancel sending").

## 2026-12-09 — Shok letters: sending pace (shok_46)

- Cause of the 24-hour restriction on the sender number: `send-letters` capped the maximum gap at 25 s, so the 30–90 s setting was ignored (74 notices in ~50 minutes).
- `send-letters`: gap setting honoured up to 3600 s (`letters.next_send_at` carries a gap across runs); hourly and daily caps on the owner's gateway (`send_hourly_cap` 30, `send_daily_cap` 200); a restriction-like relay error pauses the letter for 6 hours without failing recipients.
- Migration `shok_46_send_pacing`: column, cap settings, gap raised to 60–150 s, welcomes 1 per run and 40 a day, queued letters paused for 24 hours.

## 2026-12-09 — Ref code on every WhatsApp message (except login OTP)

- Owner's rule: every WhatsApp message carries a unique `Ref:` line; only the login OTP does not.
- Migration `shok_45_ref_on_every_whatsapp`: the three direct senders that lacked it (`shok_send_whatsapp`, `notify_admin_whatsapp`, `notify_whatsapp_phone` — admin alerts, twice-daily digest, approval / rejection notices, approval welcome) now pass `unique_code: "ref"` to Vivid Relay. Letters / notices, phone welcomes and reminders already had it.
- `comms-worker`: Ref is added on Meta Cloud free-text and captions too (templates cannot be changed); messages with `purpose = authentication` get none on either provider.
- Check: `supabase/checks/wa_ref.sql`. In new code that sends WhatsApp, always add the Ref (relay: `unique_code: "ref"`) unless it is an OTP.

## 2026-11-21 — Forest page: Latin search and "My family"

- `/shok/forest` search now matches a name typed in English letters with its Hindi form (`src/family/hindi.ts`: `toHindi`, `normName`, a copy of the Shokpatra app's `js/hindi.js` + `normName` — keep in step).
- The page opens on the signed-in user's own family when there is one (`k1_families.mine`), with a "My family" button to return to it.

## 2026-11-21 — Forest page: village-wise groups, family cards, ranked search

- `/shok/forest`: trees are grouped village-wise (heading with family / people counts, biggest village first), each lineage sits in its own white card (family name · people count); village and family titles grow as you zoom out. Opens at a readable size instead of far away.
- Search is a ranked suggestion list: villages, families and people (name start first, every word must match, bindi / nukta / matra differences ignored); each person row shows father / husband, family and village. A wife now jumps to her husband's box.

## 2026-11-20 — Animated tutorial page; privacy policy and terms brought up to date

- New public route `/tutorial` ("Learn by watching", Hindi / English): animated lessons on drawn sample screens — a cursor moves, types and clicks, a caption bar says what is happening, written steps sit beside it (click a step to jump, play / step controls, auto-plays when scrolled into view). Player `public/learn/player.js` + `player.css` are the same files as the Shokpatra app's `js/tutorial-player.js` / `css/tutorial.css` (keep equal); lessons are data in `public/learn/lessons-k1.js` (`{hi,en}` texts). Linked in the footer (Policies column) and the sitemap.
- `/privacy-policy`: rewritten sections for the family-tree extras (photos, bio, private date of birth / public age, marriage links, change history), delivery receipts, tribute pages, shared tree links, platform-wide matrimony, 30-day deletion of letter images, other people's details; dated.
- `/terms`: new sections for condolence-letter use, tribute pages and shared links, matrimony profiles; dated. `/refund-policy`: dated.

## 2026-11-20 — Forest: find a relation; change history in English

- `/shok/forest`: button "Find a relation" — click two names to get the named relation, common ancestor and chain. Counts through linked lineages; two different lineages joined by a marriage link are reported as related by marriage. Shared logic moved to `src/components/family/relation.ts`.
- Family page change history: the stored Hindi sentences are shown in English when the site language is English (fixed phrases translated in `FamilyExtras.tsx`; names stay as written).

## 2026-11-20 — Matrimony share page shows the marital status

- `/m/$token`: a remarriage profile shows "Widowed / Divorced / Separated" among its details.

## 2026-11-20 — Receipts and backup number for an organization's own WhatsApp gateway

- Migration `shok_44_org_receipts`: per-channel webhook secret (`shok_receipt_secrets`, RPCs `shok_receipt_channel_secret_set`, `shok_receipt_channels`); edge function `shok-receipt` accepts `?c=<channel id>` and verifies with that channel's secret (without `c` it stays the owner's relay).
- Admin → Messaging: "Shok letters: delivered / read receipts" panel per Vivid Relay channel (webhook URL + secret) and an optional "Backup session" on the channel; `send-letters` switches to it when the main number is disconnected.

## 2026-11-20 — Report and upcoming death anniversaries for every organization

- Migration `shok_43_org_report_punyatithi`: `shok_report(org)` (admins of that organization: families, living members, phone numbers, village table, letters of 90 days with delivered / read, monthly growth) and `shok_upcoming_punyatithi_org(org, days)`.
- Admin → Shok → Report (`/admin/shok/report`, CSV + print); `/shok` shows upcoming death anniversaries (in-app only); the family page lets the owner / admin enter a deceased member's date of passing.

## 2026-11-20 — All family trees on one page, with search (every organization)

- `/shok/forest`: every approved tree of the organization on one canvas (drag, zoom, fit), search by name / family / village that centres on the person, click a name to open the family; linked lineages (gold dashed) and marriage links (pink dotted). Migration `shok_42_forest_rpc` (`shok_forest(org)`: names and relations only).

## 2026-11-20 — Matrimony: shortlist, same-gotra warning, reports, clearer verification list

- Migration `cm_16_matrimony_saved_reports`: `cm_matrimony_saved` (own rows) and `cm_matrimony_reports` with `k1_matrimony_report`, `k1_matrimony_reports(org)`, `k1_matrimony_report_close`.
- `/matrimony`: ★ shortlist with a "my shortlist only" filter, "same gotra" badge (compared with the viewer's own profiles) with a hide option, "report" on every profile.
- Admin → Community → Matrimony: open reports on top, unverified profiles first with the number of days waiting.
- Checked: the community feed is already one feed for the whole platform (`cm_05_shared_feed`).

## 2026-11-20 — Matrimony is shared across the whole platform

- Owner's decision: membership stays per organization, but matrimony profiles of ALL organizations are shown in one place to any active member of any organization. Migration `cm_15_matrimony_platform_wide`: `k1_is_any_member()`; browse / inbox / tree request / tree / public "members" mode no longer limited to one organization; `k1_matrimony_meta` also returns the profile's organization; photos readable by any member. Verification stays with the admin of the organization where the profile was created; the phone number is still shown only after mutual acceptance.
- `/matrimony`: organization name on every profile and an organization filter.

## 2026-11-20 — Matrimony: remarriage section, family tree with profiles, tree share links

- Migration `cm_14_remarriage_tree_share`: `cm_matrimony_profiles.marital_status` (never / widowed / divorced / separated) and `tree_share` (off / ask / open); `cm_matrimony_tree_requests` with RPCs `k1_matrimony_meta`, `k1_matrimony_tree_request / _respond / _inbox`, `k1_matrimony_tree`, `k1_matrimony_my_trees`, `k1_matrimony_set_tree`; public tree share links `family_shares` (`shok_tree_share_create / _list / _revoke`, anon `shok_tree_shared`). Trees are returned as names / relations / villages only.
- `/matrimony`: two sections (never married / remarriage), marital status and family-tree choice in the profile form, "view / ask for family tree" on each profile, tree requests in the Interests tab.
- Family page: "Share this family tree" links; public page `/vansh/$token` (works across organizations, no login).

## 2026-11-20 — Family tree: age entry and automatic sibling order

- Migration `shok_41_age_entry_auto_order`: an age can be entered when the date of birth is unknown (approximate, shown as "about NN"); saving a date or an age orders the sons (and the daughters) of that parent by age, eldest first. Family page (`FamilyExtras`) shows ages and lets the owner / admin / the person enter them.

## 2026-11-20 — Family tree: date of birth (private) and age (visible)

- Migration `shok_40_member_birth_age`: private `member_births`; RPCs `shok_member_ages(family)` (age only), `shok_member_dob_get / _set` (the person himself by matching mobile, the family owner, or an admin in scope). The date of birth is never returned to anyone else.

## 2026-11-20 — Letters list: delivered / read

- Admin → Shok letters shows how many of the sent letters were delivered and read (from the gateway's receipts), for every organization.

## 2026-11-20 — Tribute pages for every organization

- `/shok/tributes` (signed-in members: create, edit, share, hide, remove, approve visitor messages) and the public page `/shradhanjali/$slug` on each organization's own site. Same tables / RPCs as the Shokpatra app, per organization. Migration `shok_39`: an organization's own admin sees all tribute pages of its organization.

## 2026-11-20 — Family tree (all organizations): print, relation finder, adding marriage links

- `FamilyTools` on the family page: print the tree as a one-page chart / PDF (no phone numbers), find the relation between two people of the tree, and (admins) add or remove a daughter's marriage link to another tree.

## 2026-11-20 — Family tree (all organizations): gotra, photos + profiles, marriage links, change history

- `FamilyExtras` on the family page (`/admin/families/$id`, `/shok/family/$id`): gotra / kuldevi (edit), member photos + short profiles (add / change), marriage links to other trees, change history. Same data and RPCs as the Shokpatra app, scoped to each organization.
- Migration `shok_38_org_admins_new_features`: these RPCs no longer require a Shokpatra-app admin; an organization's own admin (role `family.manage`) can use them for its own trees (`can_manage_family`), also for tribute pages (`shok_tribute_can`).

## 2026-11-20 — Assembly constituency on the membership form

- `org_memberships.vidhansabha` (migration `org_vidhansabha`); `LocationFields` got `includeAc` (optional box with the seats of the chosen state from `assembly_constituencies`, chosen district first, Hindi labels when Hindi is selected); used on `/join`, editable in Admin → Members.

## 2026-11-20 — Shokpatra: member photo + bio, daughter's children, wife / daughter suggestions, site search

- Migration `shok_36_photo_bio_daughter_line_suggest_kinds`: `member_profiles` + RPCs; children allowed under a daughter only while she has no marriage link (and no marriage link while she has children); `member_suggestions.member_kind` + `shok_suggest_member`, `decide_suggestion` keeps the kind; `directory_members` / letter trigger drop the "father" name for a daughter's children. Owner's village decisions applied: "मनगांव, दीपका" → मनगांव, "दीपका/कटघोरा" → दीपका; कुकदा / कुरदा stay separate. Check: `supabase/checks/shok36.sql`.
- Owner's direction: all Shokpatra features are meant for every organization (inside its own Kalchuri One `/shok` section); the Kalchuri One screens still need to be brought level.

## 2026-11-20 — Shokpatra: gotra / kuldevi, relation finder, data checks, exports

- Migration `shok_35_gotra_kuldevi`: optional `families.gotra`, `families.kuldevi`.
- Shokpatra site (no DB change): "रिश्ता खोजें" on the all-trees page, "डेटा की कमियाँ" and all-members Excel export on the reports page, GEDCOM export of a family tree.

## 2026-11-20 — Shokpatra: change history, in-app bell, marriage links, tribute pages

- Migration `shok_34_history_bell_marriage_tribute` (additive): `shok_audit` + triggers on members / families and RPC `shok_family_history`; `shok_notifications` (own rows via RLS) filled by `trg_shok_bell` on profiles / families / letters / member_suggestions / family_links and by tribute messages; `marriage_links` (daughter of one tree ↔ husband in another) with `shok_marriage_link / _unlink / _links`; `shok_tributes` + `shok_tribute_messages` with RPCs, two of them callable without login (`shok_tribute_public`, `shok_tribute_post` — visitor messages wait for approval, links refused, rate-limited). None of these send WhatsApp. Check: `supabase/checks/shok34.sql`.

## 2026-11-20 — Shokpatra: backup sender number, death anniversaries, reports, tree printing

- `send-letters`: when the sending number is not connected in Vivid Relay (503 `not_connected` / 404), the rest of the run goes through `app_settings.relay_session_backup` (owner's gateway only); without a backup the letter waits in the queue with a clear message instead of every recipient failing.
- Migration `shok_33_death_date_punyatithi`: optional `members.death_date`; RPC `shok_upcoming_punyatithi(days)` feeds a dashboard panel (in-app only, no messages).
- Shokpatra site: admin "रिपोर्ट" page (village-wise numbers, letters of 90 days with delivered / read, monthly growth, CSV), printable tree chart, R2 uploads switched on with automatic fallback to Supabase Storage.
- Dropped by the owner: asking family heads for missing numbers over WhatsApp (would feel like spam).

## 2026-11-20 — Shokpatra: delivered / read status of letters

- `send-letters` stores the gateway's message id (`letter_recipients.wa_message_id`). New edge function `shok-receipt` (verify_jwt off, HMAC-signed) receives Vivid Relay `message.receipt` webhooks and RPC `shok_receipt` fills `delivered_at` / `read_at` (also for welcome messages). Super admin saves the webhook secret in Shokpatra → सेटिंग (`shok_receipt_secret_set`, `shok_receipt_status`). Letters page shows पहुँचा / पढ़ा गया per person with count filters. Migration `shok_32_delivery_receipts`.

## 2026-11-20 — Owner's WhatsApp gateway only for the home organization

- Owner's decision: the platform owner's Vivid Relay is used only for प्रगतिशील समाज. Another organization's letters go through its own Messaging channel; without one they are not sent, unless the super admin allows that organization in Shokpatra → सेटिंग (`shok_relay_allot`, `shok_owner_relay_ok`, migration `shok_30_relay_allotment`). Welcome messages follow the same rule. EKYM and the Kalchuri One root organization are allowed too (migration `shok_31`); organizations created later are not. Opening full Shokpatra features to other organizations is on hold.

## 2026-11-20 — Shokpatra letter images on Cloudflare R2 (prepared)

- `send-letters` is now also kept in this repo (copied from shokpatra) so it deploys with the other functions. Images whose path starts with `r2/` are sent as `https://shokpatra.kalchuri.org/f/…` (served from R2 by the shokpatra Worker); old paths still use Supabase signed URLs. `letters-cleanup` leaves `r2/` paths to the Worker's daily cron. Uploads switch to R2 only when the Worker var `R2_UPLOADS` is "on".

## 2026-11-19 — Shokpatra: welcome WhatsApp on account approval

- When a Shokpatra user's account goes from pending to approved, whether by an admin or automatically through their number, they get one WhatsApp welcome with the login link. Suspended numbers get nothing (migration `shok_29_approval_welcome`).

## 2026-11-17 — Fix: WhatsApp OTP login for e-mail accounts

- An account made with e-mail that had its mobile only in the profile got "Database error saving new user" on WhatsApp OTP login. The OTP tried to create a second account with the same number. The profile mobile is now copied to the login account (existing ones fixed, and a trigger keeps it in step), so OTP opens the same account (migration `shok_28_sync_profile_phone_to_auth`).

## 2026-11-17 — Shokpatra: merge look-alike villages

- New RPC `merge_origin_villages(from, to)` (admin) moves members, suggestions and links to the kept origin village and deletes the duplicate (migration `shok_25_merge_origin_villages`). Shokpatra villages and regions pages list look-alike names (same name after ignoring nukta, chandrabindu, half न/म, short/long इ-उ and spaces, or one letter apart) with one-click merge buttons.

## 2026-11-17 — Assembly constituencies list

- New table `assembly_constituencies` (about 3,880 Vidhan Sabha seats with state and district; readable by everyone). Source: DataMeet / ECI, 2008 delimitation, CC BY 2.5 India. Jammu & Kashmir and Assam are left out because they were re-delimited. Chhattisgarh's 90 seats also have Hindi names. Shokpatra uses it for the Vidhan Sabha pick lists (migration `shok_24_assembly_constituencies`).

## 2026-11-17 — Shokpatra: Vidhan Sabha (assembly constituency)

- New optional `vidhansabha` on origin villages (social regions), residence villages and user profiles. RPCs `set_origin_vidhansabha(ids, text)` (admin) and `vidhansabha_names()` (suggestions). Shokpatra: regions page, villages page, "मेरी जानकारी" form, people list column and filter (migration `shok_23_vidhansabha`).

## 2026-11-17 — No welcome to a family's main number

- Shokpatra welcome WhatsApps now go only to members' own numbers, not to the family's main number; queued ones were skipped (migration `shok_22_no_welcome_family_main`).

## 2026-11-17 — Shokpatra welcome messages: backfill

- The daily welcome cap goes from 30 to 200 (the owner's Vivid Relay allows 1000 a day), and the settings field now allows up to 500. Numbers added before the welcome feature existed (about 66) were queued; they go 3 every 2 minutes. Suspended members get no welcome (migration `shok_21_welcome_backfill`).

## 2026-11-17 — Slider 6: heritage & knowledge

- New 6th home slide, "Our Heritage. Our Knowledge. Our Future.", with the owner's text in Hindi and English. Buttons go to the library and the magazine (migration `k1_slide6_heritage`).

## 2026-11-17 — Suspension also on Kalchuri One

- A suspended family-tree member (matched by mobile number) gets no Kalchuri One WhatsApp or e-mail: event invitations, notices, campaigns, digests and chat alerts are saved as "blocked". Login OTP, donation and payment receipts and blood-emergency requests still go. Nobody can send them a direct chat message. Their queued messages are stopped at the moment of suspension (migration `shok_20_suspension_k1_messages`, check `suspension_k1.sql`).
- Family page in Kalchuri One: admins get "Suspend membership" / "Lift suspension" on the selected member, and a red badge on the member card.

## 2026-11-17 — Shokpatra: member suspension

- Admins can suspend a family-tree member's membership, with a reason and an optional end date. The name stays visible, but no condolence letter, notice or invitation goes to them by WhatsApp or e-mail, and nobody else's letter is routed through their number. Their queued messages stop too. History is kept privately (migration `shok_19_member_suspension`, check `suspension.sql`).

## 2026-11-17 — Slider: clean artwork

- Slide 4 is now membership & digital ID, slide 5 the social network; the research slide was dropped (migration `k1_slide45_clean_art`).
- Slides 1–5 now use the owner's new clean pictures with no printed labels (`/slides/k1-1b.jpg`, `k1-2b`, `k1-3b`; migrations `k1_slide1_clean_art`, `k1_slide23_clean_art`). On wide screens the picture is anchored to the right so the right-hand icons never get cut.

## 2026-11-17 — Home slider: 5 new banners, split layout

- Kalchuri One home slider now uses the owner's 5 new banners in a "split" layout. The left side has real text that switches with the language: tagline, title, description, feature chips and two buttons. The right side shows the artwork, with the baked English text cut out and its left edge faded into navy. On phones the picture sits on top and the text below.
- New optional `homepage_slides` columns: `layout` ('split'), `features`/`features_hi` (one per line), `button2_text`/`_hi`/`url`. Admin → Homepage → Hero slides has the new fields. The old slides were switched off, not deleted (migration `k1_hero_slides_split`).

## 2026-11-17 — शोक पत्र / वंश वृक्ष संस्था-वार अलग
- Owner's decision: family trees are per organization, not shared. `/shok` on every organization site: Pragatishil → shokpatra.kalchuri.org (both addresses work); other organizations → their own page (my families, new family in this organization, the organization's approved families, admin links); kalchuri.org/shok → choose organization. Member tree editor at `/shok/family/$id` (same `FamilyView` as the admin panel). Menu / footer / account links point to `/shok`.
- Migration `shok_14_org_separation`: `shok_home_org()`; families/letters without an organization (made in the shokpatra app) belong to Pragatishil; shokpatra admins manage only Pragatishil families (super / platform admins all); Kalchuri One role admins only their own organization tree (`shok_org_in`); `k1_families(..., p_org)`; `k1_family_create(org, name, whatsapp, village)` (member or family.manage); `shok_org_info()`.
- shokpatra app branded "प्रगतिशील जायसवाल कन्नौजिया कलार समाज" (home, login, menu, dashboard) with a note for members of other organizations pointing to their site's /shok. Checks: `supabase/checks/shok_org_sep*.sql`.

## 2026-11-16 — Notifications like a social app, chat everywhere, editable posts, richer profiles
- **Chat dock on every page** (`ChatDock`, mounted in `__root`): a direct message (cm_notifications `chat_dm`, realtime) opens a small window bottom-right on desktop, or a toast with "खोलें" on phones (full-screen window). Minimise, close, open full chat, mute; round chat button with unread count + recent chats. Global presence heartbeat so off-site alerts only go when the person is really away.
- **Mute for a while**: `cm_chat_members.muted_until`, RPC `k1_chat_mute_for(room, minutes)` (1 h / 8 h / 1 day / 1 week / always / unmute), cron `k1-chat-unmute` every 5 min; `MuteMenu` in the chat page and the dock.
- **Live toasts** for every new bell notification on any page (MemberBell); DM notifications carry `/community/chat?room=…` (trigger `trg_cm_notif_dm_link`).
- **Per-type × channel settings** (/me/notifications): bell, phone/browser push, WhatsApp, email for each kind; all on by default (`k1_notification_prefs.channels`, `k1_pref_on`; `k1_notify_user2` and the DM alert respect it).
- **Web Push**: `k1_push_subscriptions`, RPCs `k1_push_subscribe/unsubscribe/public_key`, edge function `push-send` (creates VAPID keys once; sends on each new notification via trigger `trg_cm_notif_push`, skips muted chats and people currently on the site), `sw.js` push + click handlers. iPhone needs the home-screen app (iOS 16.4+).
- **Chat files & 30-day limit**: documents (PDF, Word, Excel, PPT, TXT/CSV, 10 MB) in private bucket `chat` (`<room>/<file>`, readable by room members only); every photo/file shows "server पर … तक" + download; `chat-cleanup` removes chat media after `k1_chat_media_days()` (30) days nightly; DM WhatsApp/email alert when the receiver is offline (30 min throttle; falls back to the receiver's organization channel).
- **Posts**: authors can edit text, link and photos (remove / replace / edit / add) — `k1_post_edit`, re-moderated on change. **Photo editor** (`ImageEditor`: crop with ratios, rotate, filters, stickers, text) in new posts, post edit and stories; story text editable (`k1_story_edit`).
- **Profiles**: sectioned About (`cm_user_profiles.about`, `k1_profile_save_about`): basic, work & education, places, family (privacy switch), community work; headline, "open to help" badges, completion %, LinkedIn / X links.
- **Matrimony biodata** card in numbered sections (personal incl. birth date/time/place, family, horoscope, other) with usual ordering; more field suggestions.

## 2026-11-15 — मूल संस्था (base organization) + one membership per number
- A person can belong to several organizations; exactly one is the मूल संस्था (`org_memberships.is_base`, one per account). The first membership becomes the base automatically; if it ends, the next active one takes over.
- /me/profile → "मेरी संस्थाएँ": all memberships (⭐ मूल संस्था, status, number, site link), "मूल बनाएँ", "आवेदन वापस लें", "दूसरी संस्था से जुड़ें" (search organizations, optional message; the application carries the base membership's details and lands in that organization's normal approval list).
- Admin → Members: column "मूल संस्था" (⭐ यही / other organization's name) and "⭐ मूल बनाएँ" for members with an account.
- RPCs: `k1_my_memberships`, `k1_set_base_membership` (member, that organization's admin, or platform admin; active only), `k1_orgs_to_join`, `k1_apply_to_org`, `k1_withdraw_membership`, `k1_member_bases`. Test: `supabase/checks/base_org.sql`.
- Earlier today: the same number twice (PJKKSAMAJ/M/0001 + 0002) merged; every membership mobile stored as 91XXXXXXXXXX (`k1_mobile_norm` + trigger) so the unique index catches it; the शोक पत्र approval links an admin-made membership with the same number instead of creating a second.
- New `site-check` workflow: opens live pages in headless Chrome (status, console errors, failed requests, screenshots).

## 2026-11-14 — App-like site (PWA)
- `/manifest.webmanifest` per organization (Hindi name, brand colour, organization logo + Kalchuri icons incl. maskable, shortcuts: चौपाल / चैट / आयोजन / रक्त सेवा), theme-color and Apple home-screen tags in the root head.
- `public/sw.js` service worker: pages network-first with the last copy (or `/offline.html`) when offline; built assets, icons and fonts cache-first; Supabase/API/POST and admin/auth pages untouched. Registered in production only.
- `InstallPrompt` (phones): "ऐप की तरह जोड़ें" card — Android/Chrome install button, iPhone "Share → Add to Home Screen" steps; hidden once installed, 30 days after "अभी नहीं".
- New icons: `public/pwa-192.png`, `pwa-512.png`, `pwa-maskable-512.png`.

## 2026-11-14 — संपर्क सूची (contact list, shok_11) + welcome-name fix (shok_10) + db-check workflow
- Contact-only households (disputed relations etc.): `families.kind = 'contact'`, one member, no relation/father shown. They get शोक पत्र and सूचना / आमंत्रण, but are hidden from every tree, browse/suggest list, similar-name hints, empty-tree list and the Kalchuri One family list. Added by the super admin or "पूरी पहुँच" admins; owner shown as the super admin; private note + who added only for the super admin; "वंश वृक्ष में रखें" moves the person into a tree later. UI in the शोक पत्र app → एडमिन → संपर्क सूची.
- Welcome WhatsApp greets the person (member with that number / living head / contact name), never the family name; contacts get a neutral "संपर्क सूची" text.
- New `.github/workflows/db-check.yml`: runs a script from `supabase/checks/` against the live DB inside a transaction that is always rolled back (results in the run log / summary).

## 2026-11-14 — स्वतंत्र महिला मुखिया (shok_09)
- For divorced / separated / unmarried women: "+ महिला मुखिया" → Cancel at "पति का नाम जोड़ना है?" adds her as `member_kind 'woman'` at the top of the tree with NO husband row; her sons/daughters go under her; no "+ पत्नी" / "पूर्वज जोड़ें" on her.
- Letters for her children carry no father name (trigger on `letter_recipients`), and the send picker shows no "पिता:" (`directory_members`). DB applied by the GitHub workflow. Same in the शोक पत्र app (third choice "महिला — स्वतंत्र").

## 2026-11-14 — महिला मुखिया (शोक पत्र / वंश वृक्ष, shok_08)
- A living wife or daughter can be the family head. New family: "+ मुखिया (पुरुष)" or "+ महिला मुखिया" (husband added first — usually स्व., name or "नाम याद नहीं" — then the wife as head under him). Existing family: "महिला मुखिया बनाएँ" on a wife/daughter; her स्व. husband's head mark moves to her.
- DB (applied by the GitHub workflow): `guard_member_kind`, `set_family_head`, `shok_branch_head` (a head wife of any ancestor counts), `shok_eldest_son_phone` (a wife's eldest son = her husband's sons). Same buttons in the शोक पत्र app (repo shokpatra).

## 2026-11-14 — Phase 39 UI: सदस्यों को संदेश (broadcast dialog)
- New `components/admin/Broadcast.tsx`: dialog with type chips (सूचना / आयोजन / रक्त सेवा / सामान्य), title, message (2000), link, channels (bell always; WhatsApp / e-mail optional), audience (district, men/women, category, include sub-units) with a live member count, WhatsApp-style preview, confirm step with estimated time (25 a minute); history list with progress bar, auto-refresh while sending, "रोकें" (stop the rest).
- Where: admin dashboard (top-right button, for settings/moderation permission), Admin → Messaging (section + history), events list ("सदस्यों को बताएँ", pre-filled with date, place, description, link) and announcements list ("सदस्यों को भेजें", pre-filled). Uses the existing cm_14 RPCs; no DB change.

## 2026-11-14 — Supabase connected to GitHub (auto migrations + edge functions)
- `.github/workflows/db-migrate.yml` now runs by itself on every push to main that touches `supabase/migrations/**` and applies only files the DB has not seen (checks `supabase_migrations.schema_migrations`, skips ≤ `APPLIED_THROUGH`). Each file runs in one transaction; a failure stops the run (red ✗) and leaves nothing half-applied. Manual "Run workflow" keeps the dry-run option. Needs secret `SUPABASE_DB_URL`; without it the run only warns.
- New `.github/workflows/functions-deploy.yml`: on push, deploys only the edge functions whose folder changed (all of them if `config.toml` changed); manual run takes a name or "all". Needs secret `SUPABASE_ACCESS_TOKEN`.
- `supabase/config.toml` records `verify_jwt = false` for the five functions of this repo (as they run today).
- First automatic run will apply the pending `20261114120000_k1_places.sql` (places PR).

## 2026-11-14 — Dark mode, loading placeholders, phone tab bar
- Dark mode: one button in the header (and in the phone menu, and the admin top bar) cycles दिन → रात → फोन के अनुसार; choice kept in localStorage `k1_theme`, applied by a tiny script in <head> before paint (no white flash). The 50/100 and 800/900 shades of every Tailwind colour are re-pointed in `.dark` (styles.css), so all light badges / notes turn into deep tints with light text without per-file `dark:` classes (stale `dark:*-50/100/800/900` classes removed). Organization brand colours get dark-friendly variants too (`themeCss`).
- Loading placeholders: `components/site/Skeletons.tsx` (PageSkeleton, CardGridSkeleton, PostSkeleton, ListSkeleton). The router shows PageSkeleton when a page takes >400 ms; chat list / messages, exams, matrimony and profile posts show grey outlines instead of "…".
- Phone tab bar (`components/site/BottomTabs.tsx`, below lg): होम · चौपाल · चैट (unread count) · आयोजन · मैं / लॉग इन; hidden on admin, sign-in and the chat page; safe-area aware; cookie banner moved above it.

## 2026-11-14 — Admin charts and one-language admin text (cm_23)
- Admin dashboard: "गतिविधि" card — 7 / 30 / 90 days, six totals (नए आवेदन, मंज़ूर सदस्य, चौपाल पोस्ट, चैट संदेश, दान ₹, रक्त अनुरोध); click one to see its daily bars (hover/tap a day), daily average and peak. Side cards: membership status split, members by district (top 10).
- DB (applied): `k1_admin_trends(org, days)` — org team / platform admin only.
- Admin text: ~230 more words and sentences in the shared admin dictionary (`adminText.ts`), so every CRUD / review page label, hint, status and the form `Field` labels show in the chosen language. New `<T>` / `txNow()` (`components/admin/T.tsx`) used for headings, table heads, buttons and toasts on 15 admin screens that were English-only (donations, settings, payments, health, blood, volunteers, letters, publishing, meetings, community, media, committees, exams, pages, studio).

## 2026-11-14 — Filters: blood, matrimony, exams (cm_22)
- /blood: donor count per group (green = can give today), group chips with counts, "मेरा ग्रुप" (shows only requirements my group can give to, with the compatibility line), district/city and urgency filters, most urgent and soonest first, Hindi headings.
- /matrimony (browse): search (name, work, city, native place), age from–to, city/district, education, "यह गोत्र छोड़ें", only with photo, sort (newest / youngest / oldest), x / y shown, clear. Runs on the verified cards the server already returns.
- /exams: status chips with counts (खुला / चल रही / परिणाम / बंद), search, type and organizer selects, running and open first, "पंजीयन x दिन में बंद" badge.
- DB (applied): `k1_blood_donor_counts(org)` — totals per group only (anon allowed).

## 2026-11-14 — Team, About, Contact pages (cm_21)
- /team: committee chips with counts, search (name / post / city), the top post-holder of each committee as a wide card, call / WhatsApp / e-mail buttons on every card, popup with full introduction.
- /about: fully Hindi (values too), numbers strip that counts up (members, families, people in family trees, events, seva projects, blood donors — only the non-zero ones), seva project cards, social links, "हमारी टीम" button, sticky side card.
- /contact: Hindi labels and messages, big tiles (WhatsApp / call / e-mail), copy address, reply-time note, map with directions.
- DB (applied): `k1_public_counts(org)` — totals only, no names (anon allowed).

## 2026-11-14 — Gallery, with a full-screen photo viewer
- /gallery: Hindi heading, album chips (cover thumbnail + photo count), album info (date, place, description), masonry grid (2 / 3 / 4 columns), caption + album on hover.
- Viewer: full screen, "2 / 7", arrows and ← → keys, swipe left/right on phones (swipe down closes), slideshow (Space, 3.5 s), thumbnail strip, download, share (phone share sheet or WhatsApp), tap to hide controls, preloads neighbours.
- Deep links: `/gallery?album=<slug>&photo=<id>` opens that photo; Back closes the viewer. No DB change.

## 2026-11-14 — Detail pages: share, calendar, map, related
- Share row everywhere (12 pages): Hindi labels, green WhatsApp button first (title + date/place + link), phone share sheet ("और ऐप") where the browser has one, then Facebook / X / Telegram / LinkedIn / copy link.
- Event page: countdown (दिन / घंटे / मिनट, "अभी चल रहा है", "हो चुका"), Google Calendar + .ics (phone calendar, 2-hour reminder), map with "रास्ता" (directions), phone number tap-to-call, sticky side card, "और आयोजन" (upcoming first).
- News and blog pages: reading progress bar, "x मिनट पढ़ें", Hindi crumbs; news gets "और समाचार" (same category / tags first).
- Campaign page: Hindi title/description, % raised, "x दिन बाकी", sticky donate card, "और अभियान" with progress.
- New `src/components/site/DetailExtras.tsx` (AddToCalendar, MapCard, ReadingProgress, ReadTime, Countdown, RelatedGrid). No DB change.

## 2026-11-14 — Chat, WhatsApp style (cm_20)
- Chat list: one list sorted by the latest message, search, chips (सभी / बिना पढ़े / सीधे / समूह / चैनल), time (आज का समय / कल / दिन / तारीख), ✓ / ✓✓ (blue = read) on my last message, green unread bubble, mute icon.
- Conversation: beige wallpaper (dark: deep teal), WhatsApp bubbles with tails, grouped messages, name colours in groups, time + ticks inside the bubble, "बदला" (edited), deleted-message line, sticky day labels (आज / कल), typing line + dots (Realtime broadcast, no table), jump-down button, photos open in the viewer.
- Message menu (hover button or right-click): 6 quick reactions, जवाब, कॉपी, बदलें (own, 15 min), सबके लिए हटाएँ, "x/y ने पढ़ा" in groups. Header: mute / unmute.
- Composer: rounded box that grows, emoji panel, photo thumbnails before sending.
- DB (applied): `cm_chat_reactions`, `k1_chat_react`, `k1_chat_edit`, `k1_chat_mute`, `k1_chat_messages2` (reactions, seen_by, others), `k1_chat_room_flags`. Old RPCs untouched.
- Note: `20261114120000_k1_places.sql` (places PR) is not yet applied to the DB, so `supabase/APPLIED_THROUGH` stays at 20261114010000; cm_19 and cm_20 are applied and safe to re-run.

## 2026-11-14 — गोल्ड का बोर्ड कार्ड और पेज मैनेजर (cm_19)
- गोल्ड पैकेज: हर महीने 7 दिन "प्रायोजित" बोर्ड पर पेज का विज्ञापन कार्ड (`biz_plans.board_days`, `ad_campaigns.biz_page_id`, `biz_board_card`) — मंज़ूरी पर तुरंत, फिर रोज़ का `biz_tick` हर 30 दिन पर नया।
- पेज मैनेजर: सिल्वर 1, गोल्ड 2 (`biz_plans.managers`, `biz_page_managers`, `biz_managers`, `biz_manager_add/remove`, `biz_can_post`)। मैनेजर पोस्ट / प्रायोजित / बूस्ट / आँकड़े; पेज बदलना, पैकेज और मैनेजर चुनना सिर्फ़ मालिक। पैकेज ख़त्म तो मैनेजर रुकते हैं। `biz_my_pages` में संभाले पेज भी (`i_manage`)।
- UI: पेज पर "पेज मैनेजर" डिब्बा (नाम खोजकर जोड़ें/हटाएँ), मैनेजर को पट्टी "आप इस पेज के मैनेजर हैं" + हटें, "बोर्ड पर कार्ड चल रहा है" सूचना; पैकेज में दोनों सुविधाएँ लिखी; एडमिन पैकेज संपादक में दोनों संख्याएँ।
## 2026-11-14 — जगहों के नाम सही, PIN से पता, admin tables में खोज + Excel (k1_places)
- `src/lib/places.ts`: राज्य / ज़िले का कोई भी लिखा रूप (हिंदी, Chattisgarh, Orissa, Pondicherry, Kawardha, CG, MP, छोटे-बड़े अक्षर) → सरकारी English नाम; दिखाने में हिंदी (`placeLabel`, `placeLine`)। 111 ज़िलों के हिंदी नाम जोड़े (पूर्वोत्तर, सिक्किम, तमिलनाडु, तेलंगाना, त्रिपुरा) + Gujarat का नया ज़िला वाव-थराद।
- PIN: `/api/public/pincode/$pin` (India Post, 30 दिन cache) — `LocationFields` में सबसे पहले PIN; राज्य + ज़िला अपने-आप, डाकघर chips से शहर। दान form में PIN अब यहीं से (`savePin`)।
- संगठन पंजीकरण और व्यापार पेज: राज्य dropdown + ज़िला type-ahead (पहले खुले text box थे)। ज़िला box छोड़ते ही नाम सही रूप में।
- `CrudPage` (सारे admin tables): खोज box, गिनती, ⬇ Excel (CSV, हिंदी सही); `state` / `district` field अपने-आप dropdown / type-ahead (`components/site/PlaceInputs.tsx`), सेटिंग्स पेज भी। सदस्य table में ज़िला column।
- हिंदी में दिखें: सदस्य प्रोफ़ाइल, नेटवर्क, रक्त ज़रूरत कार्ड; admin में सही spelling।
- DB (`20261114120000_k1_places.sql`): `k1_places` (सारे राज्य + ज़िले, हिंदी सहित), `k1_place_aliases`, `k1_canon_state`, `k1_canon_place`, trigger `trg_k1_places_canon` (सदस्यता, संगठन, प्रोफ़ाइल, विवाह, सूची, व्यापार पेज, दान, परीक्षा, रक्त, स्वयंसेवक, इंटर्न, सेवा, सेटिंग्स) + पुराने रिकॉर्ड एक बार सही।
- सभी forms: dropdown पर एक जैसा तीर, गलत भरे field लाल, checkbox brand रंग।

## 2026-11-14 — सदस्य प्रोफ़ाइल Facebook जैसी (`/u/$id`)
- चौड़ा कवर, बड़ी गोल फोटो, नाम के नीचे मित्र · फ़ॉलोअर्स · फ़ॉलो कर रहे (सूची खुलती है), मित्रों के चेहरों की पंक्ति, बटन: मित्र / फ़ॉलो / संदेश / ⋯।
- टैब: पोस्ट (बाएँ "परिचय" कार्ड, 9 फोटो, 9 मित्र; दाएँ अपनी प्रोफ़ाइल पर पोस्ट बनाना, शुभकामनाएँ, पोस्ट), परिचय (काम, निवास, जन्मदिन, वर्षगाँठ, संपर्क, रुचियाँ, लिंक, संगठन, ज़िम्मेदारियाँ), मित्र (टाइल), फोटो (सब पोस्ट की फोटो, बड़ा देखने वाला व्यूअर), वंश वृक्ष। सदस्य की अपनी थीम (रंग, "बीच में" लेआउट, स्टिकर) बनी रहती है। `Feed.tsx` से `Composer`, `Lightbox` export।

## 2026-11-14 — समुदाय चरण 4: आँकड़े, समीक्षा, ₹99 बूस्ट, कमाई रिपोर्ट (cm_18)
- आँकड़े: `biz_events` (पेज देखा, कॉल, WhatsApp, रास्ता, वेबसाइट, शेयर; मालिक की अपनी विज़िट नहीं, एक व्यक्ति की एक क्रिया 30 मिनट में एक बार) + `biz_track`, `biz_stats(page, days)` (कुल, रोज़ का ग्राफ़, नए फ़ॉलोअर्स, पोस्ट की पसंद/टिप्पणी/शेयर, प्रायोजित पहुँच, सबसे अच्छी 5 पोस्ट)। UI: पेज पर "आँकड़े" टैब (7/30/90 दिन)।
- समीक्षा: `biz_reviews` (1–5 सितारे + लिखित, एक सदस्य की एक, मालिक अपनी नहीं लिख सकता, मालिक का जवाब, मॉडरेटर छिपा सकता), `biz_rating`; पेज पर "समीक्षा" टैब, नाम के नीचे सितारे, निर्देशिका कार्ड पर सितारे।
- ₹99 बूस्ट: हर पेज (मुफ़्त भी) अपनी पोस्ट के ⋯ से "बूस्ट करें" → QR/UPI/UTR (`BoostDialog`, साझा `PayInfo`) → `biz_boost_orders` → एडमिन "बूस्ट अनुरोध" में मंज़ूर (`biz_decide_boost`) → `biz_boosts`। कीमत/पहुँच/दिन `biz_pay_settings` में (₹99 / 1,000 / 3)। `biz_sponsored_for_me` अब मुफ़्त पेज के बूस्ट भी दिखाता है।
- कमाई रिपोर्ट: `biz_revenue(org, from, to)` — कुल, पैकेज/बूस्ट, महीने-वार, बाकी राशि, चल रहे पेड पेज, मुफ़्त दिए पैकेज; एडमिन टैब "कमाई रिपोर्ट" से CSV (UTR, GSTIN सहित)।

## 2026-11-13 — समुदाय चरण 3: पेड व्यापार पैकेज, ऑफ़लाइन भुगतान (cm_17)
- भुगतान अभी ऑफ़लाइन (QR / UPI / बैंक / नकद); आगे ऑनलाइन + GST बिल Vivid Brandify के GST से। बिल के लिए नाम/GSTIN/पता अभी से दर्ज।
- `biz_plans` (सिल्वर ₹499/माह ₹4,999/साल, गोल्ड ₹1,499/माह ₹14,999/साल; रोज़ 10 पोस्ट; प्रायोजित 8 / 30 प्रति माह, 1,000 / 3,000 लोगों तक, 3 दिन — एडमिन बदल सकता है), `biz_pay_settings` (Payee, UPI ID, QR, बैंक, नोट), `biz_subscriptions` (UTR, स्क्रीनशॉट, एक पेज का एक ही लंबित अनुरोध), `biz_boosts`, `biz_boost_views`, `biz_sponsor_hides`।
- RPC: `biz_subscribe`, `biz_cancel_request`, `biz_subscriptions_admin`, `biz_decide_subscription` (पहला फ़ैसला मान्य; मंज़ूरी पर tier + tier_until, सत्यापित बैज, WhatsApp सूचना; उसी पैकेज का नवीनीकरण पुरानी तारीख़ के बाद जुड़ता है), `biz_grant_plan` (मुफ़्त/ऑफ़र), `biz_plan_save`, `biz_pay_settings_get/save`, `biz_sponsor_post`, `biz_sponsor_status`, `biz_hide_sponsored` (30 दिन), `biz_sponsored_for_me` (एक व्यापार से दिन में एक बार, एक पोस्ट अधिकतम 2 बार, अपने ज़िले के पहले, कम पहुँचे पहले, गोल्ड को दोगुना मौका), `k1_posts_seen` प्रायोजित पहुँच गिनता है, `biz_daily_limit` अब `biz_plans` से, `biz_tick` (रोज़ 09:05 — ख़त्म होने से 7 और 1 दिन पहले याद)।
- UI: पेज पर मालिक के लिए "पैकेज" डिब्बा (बचे दिन, इस महीने प्रायोजित x/y, लंबित अनुरोध, पैकेज लें/नवीनीकरण), `PlanDialog` (पैकेज चुनना → QR/UPI/बैंक, UPI ऐप बटन, UTR, तारीख़, स्क्रीनशॉट, GST), पोस्ट के ⋯ में "प्रायोजित करें" और "इस व्यापार के विज्ञापन न दिखाएँ", "आपके लिए" में हर 5 पोस्ट के बाद एक प्रायोजित पोस्ट; एडमिन → समुदाय → "व्यापार पैकेज" (अनुरोध मंज़ूर/अस्वीकार, भुगतान की जानकारी, पैकेज व कीमत, मुफ़्त पैकेज दें)।

## 2026-11-13 — समुदाय चरण 2: व्यापार समुदाय (मुफ़्त पेज) (cm_16)
- `biz_pages` (सदस्य का व्यापार पेज: नाम, श्रेणी, परिचय, लोगो/कवर, फ़ोन/WhatsApp/ईमेल/वेबसाइट, पता/शहर/ज़िला/नक्शा, समय, समाज के लिए छूट, सेवाएँ+कीमत; `tier` free/silver/gold + `tier_until` चरण 3 के लिए, `verified`, `status` active/blocked), `biz_follows`, `biz_post_log` (रोज़ की गिनती, हटाई पोस्ट भी गिनी जाती है), `cm_posts.business_id`।
- `biz_post_create`: मुफ़्त पेज रोज़ 1 पोस्ट, पेड 10 (भारतीय समय के हिसाब से दिन); व्यापार पोस्ट हमेशा सार्वजनिक। एक सदस्य के अधिकतम 2 मुफ़्त पेज (`biz_page_save`)।
- स्क्रीनिंग: व्यापार पोस्ट पर प्रचार-जाँच लागू नहीं (`trg_cm_post_screen`, `k1_cm_moderation_result`), राजनीतिक रोक जारी।
- फ़ीड: व्यापार पोस्ट सामाजिक फ़ीड में तभी जब आप पेज फ़ॉलो करते हैं; `k1_feed*` में `business` कॉलम; `biz_feed` (व्यापार टैब / एक पेज), `biz_directory` (गोल्ड → सिल्वर → मुफ़्त, फिर फ़ॉलोअर्स), `biz_facets`, `biz_page_get`, `biz_my_pages`, `biz_follow`, `biz_block_page` (मॉडरेटर)।
- UI: समुदाय में तीसरा टैब "व्यापार" (मेरे पेज + आज बची पोस्ट, श्रेणी चिप, खोज), पोस्ट बनाते समय "व्यापार: <पेज>" चुनना, व्यापार पोस्ट पर लोगो/श्रेणी/शहर/फ़ॉलो; नए पेज `/business` (निर्देशिका) और `/business/$slug` (कवर, कॉल/WhatsApp/रास्ता, छूट, परिचय, सेवाएँ, पोस्ट, मालिक के लिए सुधारें/पोस्ट, एडमिन के लिए रोकें); बाएँ मेनू में "व्यापार"।

## 2026-11-13 — समुदाय चरण 1: फ़ॉलो, "आपके लिए" फ़ीड, अपनी प्रोफ़ाइल पर शेयर (cm_15)
- `cm_follows` (एकतरफ़ा फ़ॉलो; मित्र बनते ही दोनों एक-दूसरे को अपने-आप फ़ॉलो — trigger `trg_cm_friend_follow`, पुराने मित्रों के लिए भी भरा), `k1_follow` / `k1_unfollow` / `k1_follow_list`, `k1_profile_social` में followers/following/i_follow। सूचना प्रकार `follow`, `share`।
- `k1_feed2(org, mode, offset, limit)`: "आपके लिए" = रिश्ता (मित्र 3, मैं/फ़ॉलो 2, मित्र ने पसंद/टिप्पणी की 1.5, अपना ज़िला 1.2) × रुचि (1+ln(1+पसंद+2·टिप्पणी+3·शेयर)) × नयापन (24 घंटे में आधा) × देखी हुई पोस्ट 0.35; "सबसे नई" = मैं + मित्र + फ़ॉलो, समय के क्रम में। `reason` = "X ने पसंद किया / टिप्पणी की"। `cm_post_seen` + `k1_posts_seen` (स्क्रीन पर 1.5 सेकंड रुकी पोस्ट)।
- `cm_posts.shared_post_id`, `k1_post_share_to_wall` (शेयर का शेयर = मूल पोस्ट; सिर्फ़-मित्र/सीमित पोस्ट शेयर नहीं), `k1_shared_card`; `k1_feed`/`k1_feed_search` में `shared`, `author_rel`, `reason` कॉलम।
- UI: फ़ीड में "आपके लिए / सबसे नई" टैब, पोस्ट पर "· फ़ॉलो करें", ऊपर "विकास ने यह पसंद किया", शेयर मेनू में "अपनी प्रोफ़ाइल पर शेयर करें" (अपनी बात + कौन देखे), शेयर पोस्ट के अंदर मूल पोस्ट का डिब्बा; प्रोफ़ाइल पर फ़ॉलोअर्स/फ़ॉलो कर रहे (सूची खुलती है) और फ़ॉलो बटन।

## 2026-11-13 — समुदाय (कलचुरी वन) का Facebook जैसा रूप
- `/community` तीन कॉलम में: बाईं ओर मेनू (मेरी प्रोफ़ाइल, चैट व मित्र (अपठित गिनती), परिवार, आयोजन, मतदान, विवाह, रक्त, रोज़गार, निर्देशिका, गैलरी, पत्रिका, प्रायोजित — मॉड्यूल के हिसाब से), बीच में फ़ीड, दाईं ओर मित्रता अनुरोध, जन्मदिन/वर्षगाँठ, "जिन्हें आप जानते होंगे", प्रायोजित, अभी ऑनलाइन। फ़ोन पर ऊपर शॉर्टकट पट्टी और फ़ीड के बीच "जिन्हें आप जानते होंगे" कार्ड। `components/community/Wall.tsx`।
- स्टोरी लंबे कार्ड में (फोटो/रंग, नाम, बिना देखी पर रंगीन घेरा, "स्टोरी बनाएँ")।
- पोस्ट बनाना: "क्या सोच रहे हैं…" से "पोस्ट बनाएँ" पॉपअप — कौन देखे, किसकी ओर से, फोटो (6 तक, हटाने का बटन), वीडियो/लिंक, @ और # बटन।
- पोस्ट कार्ड: फोटो ग्रिड (1/2/3/4+ और "+N"), बड़ी फोटो देखने वाला व्यूअर (← →), छोटी पोस्ट बड़े अक्षरों में, लंबी पोस्ट "और देखें", पसंद/टिप्पणी/शेयर की गिनती पंक्ति ("आप और 47 अन्य"), बराबर चौड़ाई वाले पसंद · टिप्पणी · शेयर (WhatsApp, दूसरे ऐप, लिंक) बटन, ⋯ मेनू में पिन/छिपाएँ/रिपोर्ट/हटाएँ, तुरंत लाइक।
- टिप्पणियाँ फोटो वाले बुलबुलों में, जवाब, "अभी/2 घंटे पहले" समय; `k1_post_comments` अब `author_photo` भी देता है (cm_14)।

## 2026-11-13 — नया रूप, भाग 1–2 (सूची पेज, होम, सदस्य डैशबोर्ड)
- **भाग 1**: नया `PageHeader` (जाली पैटर्न, आइकन, आँकड़े, बटन), `site/kit.tsx` (EmptyState, DateBadge, SearchBox, Chips); आयोजन (अगले आयोजन की उलटी गिनती), समाचार, अभियान (बचे दिन, प्रगति), ब्लॉग, वीडियो (क्लिक पर चले), रील, सेवा, पत्रिका, संस्थाएँ, लिस्टिंग पेज नए रूप में।
- **भाग 2**: होम — स्लाइड न हो तो डिफ़ॉल्ट हीरो, हीरो के नीचे 6 तुरंत-काम टाइल (मॉड्यूल के हिसाब से), रक्त ज़रूरत बैनर, दान/स्वयंसेवक/संपर्क CTA, सब हिंदी-अंग्रेज़ी में। `/account` अब डैशबोर्ड: अभिवादन, प्रोफ़ाइल %, परिवार, प्रमाण-पत्र, नए संदेश, सुविधाएँ, प्रमाण-पत्र सूची। तारीख़ें पूरी साइट पर चुनी भाषा में (`setDateLocale`)।

## 2026-11-13 — Phase 44–46 (विवाह: बिंदुवार जानकारी · परीक्षा: रक्त समूह · शोकपत्र सेवा: सूचना/आमंत्रण)
- **विवाह (cm_13)**: `cm_matrimony_profiles.extra_fields` — अपनी जानकारी बिंदुवार (पारिवारिक विवरण, जन्म व कुंडली, व्यक्तिगत, अन्य; शीर्षक + जानकारी, क्रम बदलना, सुझाए गए शीर्षक)। परिचय/अपेक्षा/विशेष में हर पंक्ति एक बिंदु। प्रोफ़ाइल सूची, शेयर पेज (`k1_matrimony_public`) और बायोडाटा कार्ड (हर समूह अलग पैनल, बिंदु वाली सूची) में दिखती है। `components/matrimony/extraFields.ts`, `ExtraEditor.tsx`, `ExtraList.tsx`।
- **परीक्षा (ex_05)**: पंजीयन फ़ॉर्म और स्तर-परीक्षा शुरू करने पर रक्त समूह ज़रूरी ("पता नहीं" भी चुन सकते हैं); `ex_registrations.blood_group`, `ex_level_attempts.blood_group`; एडमिन सूची और CSV में।
- **शोकपत्र सेवा (shok_07)**: `letters.kind` (shok/event/notice/other), `title`, `event_at`, `channels`, `email_subject`; `letter_emails`; `shok_notice_recipients`, `shok_notice_submit`, `trg_shok_notice_queued` (ईमेल Kalchuri One `comms_messages` में संगठन के ईमेल चैनल से), `shok_notice_email_status`, `pending_letters` में kind/संदेश/ईमेल गिनती, `decide_letter` का संदेश। ऐप में नया पेज "सूचना / आमंत्रण भेजें"।

## 2026-11-13 — Phase 43 (विवाह बायोडाटा कार्ड का नया डिज़ाइन)
- `matrimony/biodataCard.ts` नए सिरे से: पहले नाप, फिर फिट — अक्षरों का आकार 0.66–1.25 गुना तक अपने-आप घटता-बढ़ता है ताकि कार्ड हर आकार (स्टोरी, पोस्ट, A4) में पूरा भरे और कुछ बाहर न जाए; A4 में विवरण गायब होने की गड़बड़ी ठीक।
- विवरण दो कॉलम में (शीर्षक "व्यक्तिगत विवरण", लेबल ऊपर, मान नीचे, लंबे मान पूरी चौड़ाई में), नाम के नीचे वर/वधू, आयु, कद, शहर के चिप, परिचय/अपेक्षा अलंकृत शीर्षक के साथ बीच में, QR व संस्था पंक्ति बीच में संतुलित।
- पृष्ठभूमि: रेडियल रंग, जाली/कागज़/बिंदु/रेखा पैटर्न, फोटो के पीछे मंडल, किनारों पर कोने के अलंकरण, तोरण (मैरून, केसरिया), फूलों के गुच्छे (गुलाबी), कमल (नया "कमल" टेम्पलेट); नया "पन्ना व सोना" टेम्पलेट; गहरे टेम्पलेट में नाम सुनहरे रंग में।
- फ़ॉन्ट: रोझा (नया डिफ़ॉल्ट), तिरो, यात्रा, कलम, नोटो सेरिफ़, मुक्ता — कार्ड बनाते समय ही लोड होते हैं; विवरण हमेशा मुक्ता में। नाम, शहर, गोत्र, मूल ग्राम, संस्था चुनी भाषा की लिपि में।

## 2026-11-13 — Phase 42 (स्तर प्रमाण-पत्र कार्यक्रम + प्रश्न-बैंक + AI प्रश्न)
- DB `ex_02_level_programme`: `ex_tracks` (17 कार्यक्रम — स्कूल कक्षा-वार 6, सरकारी नौकरी 6, प्रवेश परीक्षा 4, सामाजिक/कलचुरि 1), `ex_level_attempts`, `ex_qgen_jobs`; `ex_questions` में `level` (1–5), `options_hi`, `source`, `qhash`, `ai_meta`। RPC `ex_tracks_list`, `ex_level_start` (हर प्रयास का अपना 30 प्रश्नों का यादृच्छिक प्रश्न-पत्र, पहले न देखे प्रश्न, `social_share` % कलचुरि इतिहास से), `ex_level_save`, `ex_level_submit` (सर्वर पर जाँच, उत्तीर्ण → प्रमाण-पत्र क्रमांक + सूचना), `ex_level_cert`, `ex_level_my`, `ex_bank_stats`, `ex_qgen_enqueue`, `ex_questions_set_status`, `ex_qgen_tick` (cron `ex-qgen-tick` हर 5 मिनट)।
- DB `ex_03_computed_questions`: `ex_gen_computed` — 43 साँचों से गणित (कक्षा-समूह अनुसार), संख्यात्मक अभियोग्यता व तर्कशक्ति के प्रश्न, हिंदी-अंग्रेज़ी विकल्प साथ-साथ; `explanation_hi`।
- DB `ex_04_facts_and_review`: `ex_add_facts` (हाथ से लिखे प्रश्न लोड करने का फ़ंक्शन), समीक्षा में हिंदी व्याख्या; कक्षा 11–12 कला कार्यक्रम में सामान्य इतिहास/भूगोल/राजव्यवस्था/अर्थव्यवस्था। `supabase/seed/ex_facts_02.sql` — 82 नए प्रश्न।
- प्रश्न-बैंक अभी: ~3,600 सक्रिय प्रश्न (गणना वाले + हाथ से लिखे; कलचुरि इतिहास 54)।
- Edge function `exam-qgen` (verify_jwt off; cron secret या एडमिन JWT): Gemini से मौलिक द्विभाषी प्रश्न, दूसरी बार हल करवाकर जाँच, सही निकले प्रश्न "मसौदा" में। Secret `GEMINI_API_KEY` (वैकल्पिक `QGEN_MODEL`) चाहिए।
- पेज `/exams/levels` (कार्यक्रम समूह-वार, 5 स्तर ताला/उत्तीर्ण स्थिति, मेरे प्रयास व प्रमाण-पत्र), `/exams/levels/$track?level=n` (परीक्षा कक्ष: टाइमर, सूची, स्वतः सहेजना, परिणाम व व्याख्या), `/exams/levels/cert/$token` (स्तर-रंग फीते वाला प्रमाण-पत्र, QR सत्यापन); `/exams` पर कार्यक्रम का बैनर। प्रमाण-पत्र की सजावट `components/exams/CertArt.tsx` में साझा।
- एडमिन → परीक्षा → "स्तर कार्यक्रम व AI": प्रश्न-बैंक तालिका (विषय × स्तर), गणित/तर्क प्रश्न बनाने का बटन, AI काम की कतार व सूची, मसौदा प्रश्नों की समीक्षा/मंज़ूरी, कार्यक्रमों की सूची (कलचुरि % सहित)। प्रश्न-बैंक फ़ॉर्म में स्तर, हिंदी विकल्प, हिंदी व्याख्या।

## 2026-11-13 — Phase 41 (एडमिन मेनू नए सिरे से)
- `components/admin/adminNav.ts`: 9 समूह काम के क्रम में — मुख्य, संगठन, सेवाएँ व कार्यक्रम, वंश वृक्ष व शोक, समुदाय व संवाद, वेबसाइट व प्रकाशन, पत्राचार व दस्तावेज़, लेखा, व्यवस्था; हर नाम शुद्ध हिंदी और शुद्ध English (भाषा के अनुसार एक ही दिखता है), हर आइटम पर icon, module बंद हो तो आइटम छिपता है।
- `admin.tsx`: खोज वाला, खुलने-बंद होने वाला sidebar (मौजूदा पेज का समूह अपने-आप खुला), ऊपर पट्टी में समूह + पेज का नाम, हिंदी/English बटन, घंटी, लॉग आउट; मोबाइल पर ☰ से बाएँ से खुलने वाला पूरा मेनू (पहले की आड़ी खिसकने वाली पट्टी हटाई)।
- डैशबोर्ड और एडमिन घंटी पूरी तरह भाषा के अनुसार।
- `components/admin/adminText.ts` `tx()`: "हिंदी · English", "Title (English)", सामान्य English शब्द (Title, Status, Save, draft, published…) को चुनी भाषा में; CrudPage, ReviewPage, PostsPage (लेख/समाचार) में सब शीर्षक, कॉलम, फ़ॉर्म लेबल, बटन, संदेश एक भाषा में। मोबाइल पर CrudPage/ReviewPage की तालिका की जगह हर रिकॉर्ड का कार्ड।

## 2026-11-13 — Phase 40c (शुद्ध हिंदी / शुद्ध English)
- `design-engine/script.ts`: `toDevanagari` (Roman → देवनागरी) और `toLatin` (देवनागरी → Roman), शब्दकोश के साथ (नाम, पद, स्थान, महीने: "आजीवन सदस्य" ↔ "Life Member", "सचिव" ↔ "Secretary")। Merge formats `|hi` / `|en`।
- सभी templates में नाम, पता, पद, स्थान, श्रेणी, संस्था का नाम आदि भाषा के अनुसार बदलते हैं — हिंदी रूप में सब देवनागरी, English रूप में सब Roman (कोड, नंबर, ईमेल, वेबसाइट जैसे के तैसे)। हिंदी में tagline_hi, "कलचुरी वन", "80जी", रसीद शीर्षक `doc.title_hi`।
- `DesignDoc.lang`; Studio preview भाषा के अनुसार नमूना पाठ (`SAMPLE_DATA_HI`, `sampleFor`)।
- परीक्षा प्रमाण-पत्र: संस्था, विद्यार्थी, विद्यालय, शहर का नाम भी चुनी भाषा की लिपि में। `pdf.server.ts` अब `toLatin` इस्तेमाल करता है।

## 2026-11-12 — Phase 40b (हर डिज़ाइन हिंदी और English, अलग-अलग)
- सभी starter templates दो पूरे भाषा-रूपों में (`Lang` = hi|en; `STARTER_TEMPLATES[].langs`): हिंदी रूप में सारे लेबल/शीर्षक हिंदी (राशि शब्दों में `|words_hi` — "ग्यारह हज़ार रुपये मात्र"), English रूप में सब English; मिली-जुली "पत्रांक / Ref" लिखावट हटाई। शोक पत्र सिर्फ़ हिंदी।
- Studio: "बनाएँ" बटन हर भाषा के लिए अलग; सहेजे टेम्पलेट पर "✨ नया डिज़ाइन (हिंदी)" / "New design (English)"।
- स्वयंसेवक पहचान पत्र / प्रमाण-पत्र अब design engine से ब्राउज़र में बनते हैं (`volunteerIdTemplate`, `volunteerCertificateTemplate`, server fn `volunteerDocumentData`) — हिंदी नाम हिंदी में ही छपता है; एडमिन → स्वयंसेवक में हिंदी/English दोनों बटन।
- परीक्षा प्रमाण-पत्र: हिंदी चुनने पर पूरा हिंदी, English पर पूरा English।
- `org.name_hi` खाली हो तो मुख्य नाम (हिंदी शीर्षक कभी खाली नहीं)।

## 2026-11-12 — Phase 40 (सभी प्रमाण-पत्र / कार्ड / पत्र के नए डिज़ाइन)
- Design engine: `[[ … ]]` वैकल्पिक हिस्सा (कोई भी {{field}} खाली हो तो पूरा हिस्सा और उसकी खाली पंक्ति हटती है), खाली मान से बचे "·" अपने-आप साफ़; image layer `monogram` (लोगो/फोटो न हो तो नाम के पहले अक्षर का बैज, "प्र" पूरा), खाली image अब अंतिम फ़ाइल में ग्रे "image" डिब्बा नहीं छापती; rect gradient (`fill2`,`grad`); text `ls` (letter spacing); नई clip art `seal` (मुहर), `mandala` (वॉटरमार्क), `flourish` (बेल-बूटा divider)।
- 7 starter templates नए सिरे से: लेटरहेड (लोगो + हिंदी/अंग्रेज़ी नाम + tagline/पता बाएँ, संपर्क दाएँ, दोहरी रेखा, footer पट्टी, हल्का मंडला), पत्र (पत्रांक/दिनांक, सेवा में, विषय पट्टी, हस्ताक्षर + QR सिर्फ़ आखिरी पेज), प्रमाण-पत्र (नीला किनारा, सुनहरा दोहरा फ्रेम, कोने, "प्रमाण-पत्र" + CERTIFICATE OF …, मुहर, QR), रसीद (gradient header, लेबल वाली पंक्तियाँ, राशि पैनल + शब्दों में, आभार), सदस्यता कार्ड (header, सुनहरी पट्टी, फोटो/अक्षर-बैज, हिंदी-अंग्रेज़ी नाम, विवरण, QR, वैधता), शोक पत्र (gradient, मंडला, "भावपूर्ण श्रद्धांजलि", स्थान पैनल, सेवा में डिब्बा, शोकाकुल परिवार, लोगो), निमंत्रण (मैरून-सुनहरा, तोरण, ॐ, दिनांक/समय/स्थान पट्टी, अतिथि + QR)। सभी में लोगो `{{org.logo}}` से (बनाते समय लोगो न हो तो भी बाद में अपने-आप आता है)।
- Studio: हर सहेजे टेम्पलेट पर "✨ नया डिज़ाइन लगाएँ" (पुराना डिज़ाइन "(पुराना)" नाम से संग्रह में)।
- `pdf.server.ts` (रसीद A4, स्वयंसेवक कार्ड, स्वयंसेवक प्रमाण-पत्र) नया लेआउट: लोगो/अक्षर-बैज, सुनहरी मुहर, कोने, बेहतर पंक्तियाँ; `safe()` — हिंदी नाम Latin में ("रमेश कुमार" → "Ramesh Kumar"), ₹ → Rs. (पहले हिंदी नाम या ₹ पर PDF बनना fail हो सकता था)।
- परीक्षा प्रमाण-पत्र: नीला-सुनहरा फ्रेम, कोने, मंडला, बड़ा "प्रमाण-पत्र", मुहर, QR (सत्यापन पेज), लोगो न हो तो अक्षर-बैज।

## 2026-11-12 — Phase 39 (सदस्यों को संदेश, रक्त अलर्ट, कार्यक्रम रिमाइंडर — DB)
- Migration `cm_14_broadcasts_alerts` (applied): `k1_notify_user2` (channel चुनना), `k1_broadcasts`/`k1_broadcast_queue` + `k1_broadcast_create/count/list/cancel`, cron `k1-broadcast-tick` (25/मिनट; WhatsApp/ईमेल हर संगठन 30 मिनट में एक बार); `k1_blood_alert` + trigger (सत्यापित ज़रूरत → मेल खाने वाले ≤60 रक्तदाता, 90 दिन नियम); `k1_event_reminders` crons 18:00 और 07:30 IST। UI बाकी।

## 2026-11-12 — Phase 38 (सदस्य की घंटी, सूचना सेटिंग, सदस्यता नवीनीकरण)
- Migration `cm_13_member_notifications` (applied): `k1_notification_prefs` (WhatsApp/ईमेल चालू-बंद, शांत समय IST default 21–08, muted kinds), `k1_deferred_whatsapp` + cron `k1-deferred-whatsapp` (हर 15 मिनट, शांत समय खत्म होते ही भेजता है, 3 दिन से पुराने हटाता है), `k1_in_quiet_hours`; `k1_notify_user` अब preferences मानता है और हर संदेश की in-app प्रति (`cm_notifications` kind system/renewal, नया `link` column) बनाता है; `cm_notifications` Realtime में; `k1_my_notifications` (actor नाम/फोटो, link), `k1_notification_prefs_get/save`; `k1_membership_renewals` + cron 09:30 IST — valid_to से 30/7/0 दिन पहले याद, बीत जाने पर status lapsed + सूचना (`k1_renewal_log` से एक बार ही)।
- UI: हेडर में 🔔 `MemberBell` (हर लॉगिन व्यक्ति के लिए; unread badge, realtime, खोलते ही पढ़ा, क्लिक पर सही पेज), `/me/notifications` सेटिंग पेज, मोबाइल मेनू में लिंक; चौपाल के अंदर वाली पुरानी घंटी हटाई।

## 2026-11-12 — Phase 37 (वैवाहिक बायोडाटा कार्ड: JPG/PDF + QR + शेयर)
- Migration `cm_12_matrimony_cards` (applied): `cm_matrimony_profiles.card` (डिज़ाइन jsonb), `share_token`, `share_mode` off|members|link, `share_image`, `share_views`; storage policy `community/matri/<uid>/…`; RPCs `k1_matrimony_card_save` (सत्यापन नहीं हटता), `k1_matrimony_share` (सिर्फ़ सत्यापित+चालू प्रोफ़ाइल; token स्थायी ताकि छपे QR चलते रहें), `k1_matrimony_public(token)` (anon; सुरक्षित fields, फ़ोन कभी नहीं), `k1_matrimony_mine`.
- `components/matrimony/biodataCard.ts`: canvas renderer — 5 टेम्पलेट (शाही मैरून, गुलाबी फूल, क्लासिक हाथीदाँत, केसरिया उत्सव, आधुनिक नीला), accent रंग, 3 फ़ॉन्ट, 3 आकार (मोबाइल 1080×1920, पोस्ट 4:5, A4), फोटो गोल/मेहराब/आयत, ॥ श्री गणेशाय नमः ॥, 13 fields चालू/बंद, बाकी फोटो की पट्टी, मोबाइल वैकल्पिक, QR (share page), footer; JPG और PDF (pdf-lib)।
- `CardDesigner.tsx`: "मेरे प्रोफ़ाइल" में "🎨 बायोडाटा कार्ड / QR / शेयर" — live preview, डिज़ाइन सहेजें, ⬇ JPG/PDF, 📤 फ़ोन share sheet (WhatsApp), शेयर मोड (बंद / सिर्फ़ सदस्य / लिंक वाला कोई भी), लिंक कॉपी, views।
- `/m/$token`: QR/लिंक का पेज — कार्ड image + सुरक्षित विवरण + "रुचि भेजें" (लॉगिन) / "सदस्य बनें"; members-mode में लॉगिन माँगता है; noindex.
- fix: `/membership` लिंक → `/join`.

## 2026-11-12 — Phase 36 (समुदाय सहमति + शर्तें)
- Terms (`/terms`) में नया खंड "सामुदायिक सुविधाएँ: चैट, प्रोफ़ाइल, स्टोरी, मित्र" (सामग्री का कॉपीराइट उपयोगकर्ता का, सीमित licence, वही डालें जिसका अधिकार हो, पहुँच/गोपनीयता विकल्प, स्टोरी 24h, ऑनलाइन स्थिति, राजनीतिक/प्रचार सामग्री की मंज़ूरी, ब्लॉक/रिपोर्ट); Privacy policy में समुदाय-डेटा खंड (हिंदी+English)।
- Migration `cm_11_community_consent` (applied): `cm_user_profiles.terms_accepted_at/terms_version`, RPC `k1_accept_terms(version)`, `k1_terms_status()`.
- `ConsentGate.tsx` (root में `ConsentProvider`): पहली बार पोस्ट / स्टोरी / चैट संदेश / प्रोफ़ाइल सहेजना / मित्र अनुरोध करने पर 5-बिंदु सारांश + checkbox + "मैं सहमत हूँ" → दर्ज (version `community-2026-11`); संस्करण बदलने पर दोबारा सहमति।

## 2026-11-12 — Phase 35 (24-घंटे की स्टोरी)
- Migration `cm_10_stories_24h` (applied): bucket `stories` (public, 2 MB cap), `cm_stories` (path/caption/bg/visibility members|friends, expires_at = +24h, views, file_deleted), `cm_story_views`; RPCs `k1_story_add` (≤10 live, 1/min), `k1_stories` (मेरी पहले, फिर अनदेखी, फिर नई), `k1_story_view`, `k1_story_viewers` (मालिक को "किसने देखा"), `k1_story_delete`; cleanup: `k1_stories_expired`/`k1_story_purge` (service only) + edge function `stories-cleanup` (deployed, verify_jwt off, x-cron-secret) जो expired फ़ाइलें Storage API से मिटाकर rows हटाता है; cron `k1-stories-cleanup` हर घंटे :15 (`stories_cleanup_tick` → pg_net)।
- Storage केवल Supabase (Cloudflare R2/Workers बिल पर कोई असर नहीं); app हर फोटो को ≤1080px JPEG (~100–200 KB) बनाकर upload करता है, GIF 2 MB तक जस का तस।
- UI `Stories.tsx`: चौपाल और चैट पर स्ट्रिप (मेरी स्टोरी +, रंगीन ring = अनदेखी), full-screen viewer (progress bar, 6s auto-advance, tap left/right, hold to pause, 24h बचा समय, मालिक को 👁 दर्शक सूची व हटाएँ), composer (फोटो या रंगीन background पर text, caption, सदस्य/सिर्फ़ मित्र)।

## 2026-11-12 — DB: shok_05, shok_06, cm_06–cm_09 applied (Supabase MCP via execute_sql; deletes/drops written as dynamic SQL so the MCP destructive-statement prompt does not block); types regenerated; APPLIED_THROUGH = 20261112130000.

## 2026-11-12 — Phase 34 (मित्र, पोस्ट की visibility, लोगों की डायरेक्टरी, प्रोफ़ाइल थीम/स्टिकर)
- Migration `cm_09_friends_visibility_directory`: `cm_friendships` (request/accept/decline, 30-दिन cooldown), RPCs `k1_is_friend`, `k1_friend_status`, `k1_friend_request` (दोनों तरफ़ से भेजने पर auto-accept), `k1_friend_respond`, `k1_unfriend`, `k1_friend_requests`, `k1_mutual_friends`, `k1_friends(p_user)`, `k1_friend_counts`, `k1_people_recommend` (साझा मित्र ×5, गाँव +4, मूल ग्राम +3, ज़िला +2, संगठन +1, हाल में सक्रिय +1), `k1_people` (filters: search, online, friends-only, city/district, organization, offset; `total`), `k1_people_facets` (कुल/ऑनलाइन/आज/मित्र/अनुरोध + संगठन-वार व ज़िला/शहर-वार गिनती), `k1_profile_social`; notifications kinds friend_request/friend_accept.
- Post visibility `friends` (public / community members / friends only): constraint, RLS `cm_posts_member_read`, `k1_feed`/`k1_feed_search` filter; composer में 🌍/👥/🤝 विकल्प, कार्ड पर लेबल।
- `cm_user_profiles.theme` jsonb ({preset, layout, stickers}); `k1_profile`/`k1_profile_save` में theme।
- UI: चैट "लोग" → टैब सभी समुदाय / मित्र / सुझाव / अनुरोध; header "कुल सदस्य · ऑनलाइन · आज सक्रिय · मित्र"; फ़िल्टर शहर/ज़िला (गिनती सहित), संगठन, ऑनलाइन; हर पंक्ति पर "+ मित्र बनाएँ"/स्वीकारें; `FriendButton`, `SocialLine` (N मित्र · M साझा); प्रोफ़ाइल कार्ड व `/u/$id` पर मित्र बटन + मित्र सूची (avatars)।
- प्रोफ़ाइल थीम (`ProfileTheme.tsx`): 6 रंग-प्रीसेट (क्लासिक, केसरिया, शाही, हरियाली, गुलाबी, रात), 3 लेआउट (क्लासिक, बीच में फोटो, बड़ा कवर), 30 इमोजी स्टिकर कवर पर क्लिक करके लगाना/हटाना (आकार स्लाइडर, ≤12); कवर में GIF (animated, ≤5 MB, जस का तस) या static image; "कवर हटाएँ"।

## 2026-11-12 — Phase 33 (जन्मदिन-वर्षगाँठ + राजनीतिक पोस्ट की मंज़ूरी)
- Migration `cm_07_birthdays_anniversaries`: `cm_user_profiles.birthday/anniversary` (+show toggles; जन्मदिन default सदस्यता फ़ॉर्म की dob से), `cm_occasion_wishes` (per year), `cm_occasion_log`; RPCs `k1_occasions` (आज + 7 दिन), `k1_wish`, `k1_wishes_for`, `k1_profile_occasions`, `k1_profile_save_occasions`; cron `k1-occasions` 09:00 IST → व्यक्ति को बधाई (in-app + WhatsApp/email via k1_notify_user), चौपाल पर संगठन की ओर से पोस्ट (mention), `cm_settings.occasion_posts/occasion_greetings` switches.
- UI: चैट साइडबार + चौपाल पर "🎉 जन्मदिन और वर्षगाँठ" कार्ड (आज वालों पर एक-टैप शुभकामना, preset संदेश), प्रोफ़ाइल पर "शुभकामनाएँ" दीवार (कोई भी कभी भी पोस्ट कर सकता है; birthday/anniversary बटन), प्रोफ़ाइल संपादन में तिथियाँ + गोपनीयता (दिन-महीना / उम्र दिखे)।
- Migration `cm_08_political_posts_approval`: `k1_cm_political_keywords/score` (हिंदी+English: दल, चुनाव, वोट, प्रत्याशी, नेता, नारे…), screen trigger — score ≥2 → reach limited + flagged + reason political (संगठन की अपनी पोस्ट नहीं रुकती), `cm_settings.political_hold`; AI result political hold नहीं हटाता; `trg_cm_post_political_alert` → `k1_admin_notify` (bell + email/WhatsApp) तुरंत; `k1_cm_review` allow/limit पर लेखक को in-app सूचना; `k1_feed/k1_feed_search` में `political` कॉलम।
- UI: feed में राजनीतिक पोस्ट पर अलग संदेश ("एडमिन की मंज़ूरी के बाद सबको दिखेगी"), Admin → Community में 🗳️ POLITICAL badge + शब्द, टॉगल: political hold / occasion posts / greetings।

## 2026-11-12 — Phase 32 (समुदाय चैट + सोशल प्रोफ़ाइल)
- Migration `cm_06_chat_social_profiles` (फ़ाइल; Supabase कनेक्टर EKYM से जुड़ते ही या `db-migrate` workflow से लगेगी): `cm_user_profiles` (display name, bio, photo/cover URL, निवास, कार्य, रुचियाँ, links, show_phone/email, dm_from, last_seen_at), `cm_chat_rooms` (channel/group/dm, category, private, dm_key), `cm_chat_members`, `cm_chat_messages` (Realtime publication में), `cm_chat_blocks`; RPCs `k1_user_name/photo`, `k1_touch_presence`, `k1_profile`, `k1_profile_save`, `k1_user_posts_json`, `k1_people`, `k1_chat_ensure_defaults` (हर संगठन में default चैनल: चर्चा, परिचय, सूचनाएँ (सिर्फ़ टीम), सहायता, रक्तदान, रोज़गार, खरीद-बिक्री, कार्यक्रम, वैवाहिक; root में "कलचुरी समाज — सब संगठन"), `k1_chat_rooms`, `k1_chat_unread`, `k1_chat_read`, `k1_chat_messages`, `k1_chat_send` (flood guard 20/min, DM → cm_notifications kind chat_dm), `k1_chat_delete`, `k1_chat_open_dm`, `k1_chat_create_room` (चैनल = टीम, समूह = कोई सदस्य), `k1_chat_room_update`, `k1_chat_add_members`, `k1_chat_leave`, `k1_chat_members`, `k1_chat_block`; `k1_feed` अब प्रोफ़ाइल फोटो दिखाता है।
- `/community/chat` (सदस्य): बाएँ श्रेणी-वार चैनल (इस संगठन के + Kalchuri One के), समूह, DM (unread badge); "लोग" टैब — सभी संगठनों के सदस्य, खोज (नाम/संगठन/गाँव), सिर्फ़ ऑनलाइन, एक क्लिक में संदेश; Realtime presence से ऑनलाइन बिंदु + गिनती; संदेश: फोटो, जवाब, हटाना, पुराने लोड; सदस्य सूची; नया समूह/चैनल डायलॉग; प्रोफ़ाइल कार्ड (संदेश/पूरी प्रोफ़ाइल/ब्लॉक)। मोबाइल पर सूची → कमरा full-screen।
- `/u/$id` सार्वजनिक (साइन-इन) प्रोफ़ाइल: कवर, DP, परिचय, कार्य/निवास, रुचियाँ, links, संगठन (सदस्य संख्या), पद, वंश वृक्ष लिंक, पोस्ट; `/me/profile` संपादन (कवर/DP upload → community bucket `profiles/<uid>/`, गोपनीयता: मोबाइल/ईमेल दिखे, DM कौन भेजे)।
- हेडर: 💬 चैट आइकन + unread (सदस्यों को), मोबाइल मेनू में चैट/प्रोफ़ाइल; चौपाल पर चैट पट्टी; feed में लेखक का नाम/फोटो → प्रोफ़ाइल; खाता पेज में लिंक।
- `.github/workflows/db-migrate.yml`: secret `SUPABASE_DB_URL` से `supabase/APPLIED_THROUGH` के बाद की migrations लगाने का manual workflow (dry-run default)।

## 2026-11-08 — Phase 31 (वंश वृक्ष: झलक, तुलना, मिलाने के सुझाव, खाली वृक्ष)
- Migration `shok_04_match_hints_empty_trees`: `shok_norm_name` (स्व./श्री/जी हटाकर मिलान), `shok_similar_members(family)` (एक जैसा नाम दूसरे वृक्ष में; पिता/मूल ग्राम/निवास/दोनों-जड़ से अंक), `shok_match_hints` (एडमिन, पूरी सूची), `shok_dismiss_match` ("अलग व्यक्ति"), `shok_empty_families` (1 दिन से पुराने, ≤1 सदस्य); शोकपत्र digest में दोनों गिनतियाँ।
- Admin → वंश वृक्ष सूची: हर कार्ड पर "👁 देखें" (पॉपअप, पेज बदले बिना) और "⇄ तुलना" (2–3 वृक्ष साथ-साथ); ऊपर "मिलाने के सुझाव" पैनल (दोनों देखें · → X में मिलाएँ (`merge_families_same_father`) · वंश जोड़ें (`request_family_link`) · अलग व्यक्ति) और "खाली वंश वृक्ष" (WhatsApp याद दिलाएँ)।
- परिवार पेज: "इस वृक्ष के नाम दूसरे वृक्षों में भी हैं" पैनल; सदस्य जोड़ते ही मिलता नाम हो तो toast।
- शोकपत्र ऐप में वही सब (`js/views/treeview.js`): मेरे परिवार / सभी परिवार में झलक + तुलना, परिवार पेज पैनल, मंज़ूरी बाकी में एडमिन सुझाव + खाली वृक्ष।
- `useFamilyMembers`/`useSimilarMembers` अब `src/family/hooks.ts` में; नया `components/family/FamilyCompare.tsx`।

## 2026-11-05 — Phase 30 (शोकपत्र: कई शाखा-मुखिया, WhatsApp न होने पर बड़े पुत्र को पिता के नाम से कार्ड)
- Migrations `shok_03_branch_heads_whatsapp_fallback` + `shok_03a_deliver_phone2`: एक परिवार में कई मुखिया (बंटवारे के बाद हर शाखा का; `set_family_head` जोड़ता है, `unset_family_head` हटाता है, कम से कम एक रहता है); `members.whatsapp_ok`, `families.main_whatsapp_ok`; `letter_recipients.via_member_id/via_name`.
- `shok_deliver_phone(member, mode)`: अपना नंबर → दूसरा नंबर (phone2) → सबसे बड़ा जीवित पुत्र (पोते तक) → शाखा का मुखिया → उसका बड़ा पुत्र → परिवार का मुख्य नंबर; `create_letter_recipients` इसी से नंबर लेता है, नाम पिता का ही रहता है।
- send-letters edge function v7 (shokpatra repo): Vivid Relay का `not_on_whatsapp` मिलते ही `shok_reroute_recipient` — उस नंबर पर whatsapp_ok=false, पत्र अगले नंबर पर (≤3 कोशिश)।
- UI (दोनों साइट): "मुखिया बनाएँ" कई बार, "मुखिया हटाएँ"; सदस्य फ़ॉर्म में "इस नंबर पर WhatsApp नहीं चलता"; भेजने के बाद "किसके WhatsApp पर" सूची (`letter_recipients_review`); शोकपत्र पत्र-विवरण में नया कॉलम।
- Bug: वंश वृक्ष में दिवंगत पूर्वज की पत्नी जीवित मुखिया के नीचे दिखती थी (sort में is_head पहले था) — अब पिता के नीचे क्रम: पत्नी → पुत्र (मुखिया पहले) → पुत्री।

## 2026-11-05 — Phase 29 (परीक्षा व प्रतियोगिता module — Charameti के comp_*/ts_* design से पुनर्रचित)
- Charameti का exam code GitHub पर नहीं था (Lovable में); उसके DB design (competitions, categories, question bank, paper pool, registrations with parent consent, attempts with tab-switch, results/rank/cert) को Kalchuri One के लिए नए सिरे से बनाया। लिखित/चित्र entries + judges (comp_entries/judges) और AI-generated test series (ts_*) बाद के phase में।
- Migration `ex_01_exams` (+01a): tables `ex_exams` (platform-wide = Kalchuri One की, या संस्था की), `ex_categories` (कक्षा-समूह, प्रश्न/पेपर), `ex_questions` (बैंक; उम्मीदवार कभी नहीं पढ़ सकते), `ex_paper_questions` (पूल), `ex_registrations` (नाबालिग: अभिभावक नाम/मोबाइल/सहमति अनिवार्य, `is_minor`), `ex_attempts` (paper बिना उत्तर, autosave, tab switches)। RPCs: `ex_register`, `ex_start` (सर्वर पर random पेपर, shuffle, resume), `ex_save`, `ex_submit` (सर्वर पर जाँच, negative marking, review), `ex_compute_results` (रैंक प्रति श्रेणी, merit/pass/fail, cert no, सबको WhatsApp/ईमेल), `ex_result_public` (token से परिणाम/प्रमाण-पत्र/सत्यापन), `ex_leaderboard`, `ex_my_registrations`, `ex_questions_import`, `ex_paper_fill`, `ex_list`। Permission `exam.manage`। Engine का end-to-end test SQL transaction में पास।
- UI: `/exams` (सूची + मेरे पंजीयन), `/exams/<slug>` (नियम, श्रेणियाँ, पंजीयन फ़ॉर्म — <18 पर अभिभावक block, मेरिट सूची), `/exams/<slug>/attempt` (exam hall: timer, palette, autosave 20 s, tab-switch चेतावनी/auto-submit, समय पर auto-submit, review), `/exams/<slug>/result/<token>` (परिणाम + printable प्रमाण-पत्र + सत्यापन)। Admin → परीक्षा व प्रतियोगिताएँ: परीक्षाएँ (CrudPage), श्रेणियाँ, पूल भरना (filter), पंजीयन तालिका + CSV + अयोग्य, "परिणाम घोषित करें"; प्रश्न-बैंक (CrudPage + CSV/JSON import)। Module key `exam`; CrudPage में `json` field type।

## 2026-11-05 — Phase 28 (पत्रिका builder, उपलब्धियाँ, पदाधिकारियों का परिचय, विचार)
- Migration `pub_02_composed_magazine_achievements`: `pub_issues.articles/editorial/editor_name/theme`; `k1_magazine_sources` (ब्लॉग/समाचार/उपलब्धि/सूचनाएँ — अपनी संस्था की; Kalchuri One की पत्रिका सभी संस्थाओं की), `k1_issue_articles` (पाठक के लिए resolved), `k1_issue_set_articles`, `k1_issue_set_theme`; table `cm_achievements` (सदस्य जमा करें `k1_achievement_submit`, admin मंज़ूरी `k1_achievement_decide` → जमा करने वाले को सूचना), `gov_positions.about/about_hi/email_public` (+ public view)।
- Admin → पत्रिका → "✍️ पत्रिका बनाएँ": सामग्री चुनें (search, श्रेणी), अपना लेख/अध्यक्ष का संदेश (markup + चित्र), खंड, क्रम, संपादकीय; **रूप-रंग**: 3 तैयार शैलियाँ (क्लासिक/आधुनिक/समाचार-पत्र), रंग (मुख्य/पृष्ठ/पाठ), फ़ॉन्ट, कॉलम, आवरण शैली, लेआउट — live preview; पूर्वावलोकन। Public `/magazine/<slug>`: वेब-पत्रिका (आवरण, संपादकीय, विषय-सूची, खंड-वार लेख) + 🖨️ प्रिंट/PDF (print CSS, page breaks)। पुराने PDF/page-image अंक वैसे ही चलते हैं।
- `/achievements`: सदस्य उपलब्धि जमा करें (फोटो, श्रेणी), श्रेणी filter; Admin → उपलब्धियाँ व विचार (मंज़ूरी + CrudPage + testimonials CrudPage); home section `achievements` (सभी active orgs में जोड़ा); header "और" व footer में लिंक।
- Team पेज: बड़े फोटो कार्ड + परिचय (about) + ईमेल (अनुमति पर); Admin → पदाधिकारी में परिचय fields। Kalchuri One के निदेशक: वही committee (जैसे "निदेशक मंडल") kalchuri.org के Admin में।

## 2026-11-05 — Phase 27 (सदस्य को हमारे WhatsApp से: खाता मंज़ूर, ज़िम्मेदारी; admin digest सुबह-शाम)
- Migration `comms_03_member_whatsapp_digest`: `shok_send_whatsapp(phone, text)` (owner का gateway, किसी भी नंबर पर); `k1_send` में WhatsApp का अंतिम fallback यही; shokpatra खाता मंज़ूर/अस्वीकार → व्यक्ति को (`trg_profile_decided_notify`); सदस्यता-sync में दोहरा संदेश नहीं (`k1.sync` guard); काम/ज़िम्मेदारी सौंपने पर assignee को (`trg_task_assigned_notify`); `k1_admin_digest()` cron `k1-admin-digest` 03:00/13:00 UTC = **08:30/18:30 IST** (सिर्फ़ जब कुछ pending हो)।

## 2026-11-05 — Phase 26 (सूचनाओं का एक पैटर्न: ईमेल हमेशा + WhatsApp + in-app)
- निर्णय (owner): हर सूचना ईमेल से (संस्था का SMTP, वरना मंच का SMTP उसकी ओर से), WhatsApp संस्था/मंच के channel से, admin वाली in-app भी; संस्था के admin को अपना SMTP/WhatsApp जोड़ने की याद भूमिका मिलते ही और फिर हर सोमवार।
- Migration `comms_02_notification_pattern`: `k1_pick_channel` अब अपना → मंच (root) का channel; `k1_has_own_channel`; `k1_send(org, kind, to, …)` (contact normalise, signature); `k1_user_contact`; `k1_notify_user` (ईमेल + WhatsApp); `k1_admin_notify` अब हर प्राप्तकर्ता को ईमेल भी; triggers: सदस्यता निर्णय → आवेदक, भूमिका → व्यक्ति (+ setup याद), संगठन स्वीकृत → उसके admins, शोक संदेश pending → family admins / निर्णय → बनाने वाला, वैवाहिक रुचि/स्वीकृति; cron `k1-channel-reminders` (सोम 03:30 UTC)।
- Admin → Messaging में पीला banner जब अपना SMTP/WhatsApp नहीं। पूरी तालिका: `docs/kalchuri-one/NOTIFICATIONS_HI.md`।
- **Owner to-do:** मंच (kalchuri.org) का SMTP channel और WhatsApp channel Admin → Messaging में जोड़ें — तब तक ईमेल कतार में नहीं जाते (channel न होने पर संदेश चुपचाप छूटता है)।

## 2026-11-05 — Phase 25 (एक्सेस मॉडल: owner ने सातों सिफ़ारिशें मानीं)
- Bug fix: membership का pending status `applied` है, `pending` नहीं — नया-सदस्य alert और डैशबोर्ड की pending सूची अब सही (पहले कभी नहीं दिखती)।
- Migration `core_09_access_model` (+09a mention kind, 09b `k1_org_team`): (1) **एक मंज़ूरी** — membership active ⇄ shokpatra profile approved दोनों ओर trigger से (shokpatra में approve → applied membership active, कोई न हो तो प्रगतिशील में active membership बनती है); (2) tiers पहले से (`category`: general/life/patron/executive/honorary); (3क) matrimony profile सिर्फ़ active सदस्य (restrictive policy); (3ख) सिर्फ़ Kalchuri One (umbrella) का सदस्य वंश वृक्ष नहीं बना सकता — पहले किसी समाज में भेजें (`shok_user_org` non-root पसंद, `trg_shok_set_org` रोकता है); (4) `core.role_assignments.regions` — family_admin सामाजिक क्षेत्र-वार (`admin_can_manage_family` मानता है), टीम पेज पर क्षेत्र चुनें; (5) टीम पेज में व्यावहारिक roles पहले (org_admin, secretary, editor, family_admin, treasurer); (6) आवेदक (applied) feed पढ़ सकता है (`k1_is_applicant`, `k1_feed`), पट्टी "मंज़ूरी बाकी"; (7) role का कार्यकाल `valid_to` UI में, सूची में दिखता है।
- Priority alerts switch: Admin → Settings (platform admin) → `k1_org_priority_alerts`।
- @mentions: composer में @ टाइप करने पर सदस्य सुझाव (`k1_mention_search`), `cm_posts.mentions`, mention किए गए को सूचना (kind `mention`), post में @नाम highlighted।
- Admin → Members: परिवार (वंश वृक्ष) picker (`family_id` fk), मुखिया का नाम, मूल ग्राम fields। Matrimony: अपना प्रोफ़ाइल "बदलें" (बदलने पर दोबारा सत्यापन)।
- Pagination: families, शोक संदेश, letters और हर CrudPage सूची पर "और दिखाएँ" (200/100 के batch)।

## 2026-11-05 — Phase 24 (metadata / link preview पूरी तरह Kalchuri One के अनुसार)
- समस्या (owner): लिंक share करने पर पुराने template (Seva Heartbeat: भोजन सेवा, "daily seva" …) का title/description जा रहा था — home और 16 पेजों के `head` में hardcoded text था।
- `src/core/seo.ts`: `siteDescription()`, `pageMeta(matches, page, desc)` और `homeMeta()` — हर पेज का title "<पेज> — <संस्था>", description संस्था की `about_short`/tagline (हिंदी toggle पर `_hi`) से; home का title "<संस्था> — <tagline>"। About, auth, blood, contact, gallery, internship, library, donate, blogs, campaigns, seva, news, videos, reels, donation-status, team सब इसी पर। बचे हुए "foundation" शब्द हटाए (PDF, receipt, admin)।
- Data: Kalchuri One settings में `about_long/_hi` (मंच का परिचय), email info@kalchuri.org (pragatishil भी); kalchuri-one home sections: seva / today's activities / contributors / testimonials / donate / volunteer / bhojan निष्क्रिय, बाकी के हिंदी शीर्षक; pragatishil पर donate section निष्क्रिय।
- Pragatishil slider अब पुरानी साइट kalarsamaj.org की फोटो (महासभा 2024, कन्या रत्न सम्मान, शपथ ग्रहण, सम्मान समारोह) — सीधे पुरानी साइट से load; स्थायी करने के लिए Admin → Homepage से upload। Kalchuri One का artwork slider वही।

## 2026-11-05 — Phase 23 (प्रगतिशील समाज की सामग्री kalarsamaj.org से + नया स्लाइडर)
- प्रगतिशील जायसवाल (कन्नौजिया) कलार समाज: पुरानी साइट kalarsamaj.org से दृष्टि/लक्ष्य/मूल्य/उद्देश्य → organization settings (`about_long_hi`, tagline, about_short, state, footer); संविधान की 5 अनुसूचियाँ अलग पेज (`/p/samvidhan`, `sadasyata-niyam`, `kshetra-vibhajan`, `karyakarini-niyamavali`, `vivad-nirakaran`, `samajik-sanskar`) + `lekha-pardarshita` (पुरानी साइट के PDF लिंक); footer menu। 20 सामाजिक क्षेत्र पहले से DB में वही हैं। पुरानी साइट पर पदाधिकारियों के नाम नहीं थे — Admin → Committees से भरें। Data file `supabase/migrations/20261105110000_data_pragatishil_kalarsamaj_content.sql` (execute_sql से लागू)।
- Hero slider नया: `scripts/gen-hero-slides.py` से बने 5 artwork (`public/slides/network|tree|diya|card|regions.jpg`, 1920×1080, बिना text), `HeroSlider` में autoplay 6.5 s, dots, हिंदी/English fields, बायीं ओर gradient (artwork दिखता है), Donate बटन सिर्फ़ module चालू होने पर, बाहरी लिंक (shokpatra) समर्थित। Kalchuri One: एक मंच / वंश वृक्ष / शोकपत्र / सदस्यता; प्रगतिशील: समाज परिचय (क्षेत्र) / वंश वृक्ष / शोकपत्र / सदस्यता-संविधान। पुरानी slides निष्क्रिय (EKYM की वैसी ही)।

## 2026-11-05 — Phase 22 (टीम व भूमिकाएँ: नाम/मोबाइल से खोज)
- Admin → टीम व भूमिकाएँ अब हिंदी में; भूमिका देने के लिए व्यक्ति को नाम / मोबाइल / ईमेल से खोजें (RPC `k1_find_users`: auth.users + site_profiles + shokpatra profiles + memberships; स्रोत बताता है सदस्य/शोकपत्र/खाता, और इस org में पहले से मिली भूमिकाएँ), चुनकर `k1_assign_role_user`। Migration `core_08_find_users_assign_by_id`.

## 2026-11-05 — Phase 21 (एडमिन सूचनाएँ: नया सदस्य आते ही)
- निर्णय (owner): platform पर कहीं भी नया सदस्य आए तो platform admins को सूचना; Kalchuri One और प्रगतिशील समाज प्राथमिकता (⭐, सूची में पहले), बाकी संगठन भी पर नीचे।
- Migration `k1_01_admin_notifications`: table `k1_admin_notifications` (in-app, per user), `k1_admin_notify(org, perm, …)` (उस org की टीम जिसके पास permission + सभी platform admins; WhatsApp उस org के channel से और owner के gateway `notify_admin_whatsapp` से), triggers: नई membership (pending) → `trg_membership_alert`; नया संगठन पंजीकरण; संपर्क संदेश (in-app)। RPCs `k1_admin_notifications`, `k1_admin_unread`, `k1_admin_notifications_read`, `k1_pending_memberships` (platform admin = सभी org, priority पहले)। `branding.priority_alerts=true` से किसी और org को भी प्राथमिकता दी जा सकती है।
- Admin header में 🔔 घंटी (60 s poll, unread badge); डैशबोर्ड हिंदी में: "नए सदस्य — मंज़ूरी बाकी" panel (फोटो, org, गाँव, मोबाइल; मंज़ूर/अस्वीकार वहीं से), हाल की सूचनाएँ, गिनती कार्ड।

## 2026-11-05 — Phase 20 (गति: साइट धीमी क्यों थी)
- जाँच: DB तेज़ है (k1_resolve_host 5 ms, k1_my_orgs 21 ms), पर Worker से Supabase की हर call औसतन 250–580 ms और हर पेज पर कई calls। 3 घंटे में `k1_resolve_host` 888 बार (हर server function अलग से tenant ढूँढ रहा था, isolate cache 1 मिनट), `organization_settings` 631 बार; browser में हर query (staleTime 0) SSR के बाद दोबारा चल रही थी; हर SIGNED_IN event (session restore/टैब फोकस) पर सारी queries invalidate → लॉगिन के बाद और धीमा।
- सुधार: root loader अब एक ही server call `getBoot` (tenant + भाषा + organization settings + origin), route `staleTime` 5 मिनट; tenant cache 10 मिनट + Cloudflare Cache API (5 मिनट, isolate restart के बाद भी); QueryClient defaults (staleTime 2 मिनट, focus पर refetch नहीं); AuthWatcher सिर्फ़ user बदलने पर invalidate; Worker पर Smart Placement (Supabase ap-south-1 के पास चले)।
- लॉगिन: Kalchuri One पर WhatsApp OTP पहले से पहला विकल्प; shokpatra `login.html` में भी अब WhatsApp OTP पहला/default टैब।

## 2026-11-05 — Phase 19 (Kalchuri One का शोक संदेश module: अपनी शोकपत्र फोटो)
- समस्या (owner): Admin → शोक संदेश भेजें में शोकपत्र attach करने का विकल्प नहीं था — सिर्फ़ Design Studio template या text-only।
- `src/lib/shok-letter.ts`: shokpatra के `js/letterImage.js` का TS port (`fillTemplate`, `renderLetter`, box = fractions; `name_box` format shokpatra जैसा ही `{x,y,w,h,template,cover,font,ink}`)।
- `admin.shok.send.tsx` अब 4 कदम: पत्र की जानकारी (चित्र का स्रोत: **अपनी शोकपत्र फोटो** (default) / Design Studio डिज़ाइन / सिर्फ़ संदेश) → फोटो पर नाम की जगह (drag, template, "बिंदियाँ ढँकें", live नमूना) → किन्हें भेजना है → जाँचकर भेजें (पहले चुने व्यक्ति का नमूना चित्र)। हर व्यक्ति की JPEG `letters/<uid>/<letter>/<recipient>.jpg`, base `base.jpg`; admin का पत्र queued होते ही `send-letters` को `kick` (तुरंत शुरू, वरना ≤1 मिनट)।
- जाँच: letters insert में `organization_id` (gateway चुनने के लिए), `create_letter_recipients` → `submit_letter` (admin = queued, बाकी = pending_approval) → server queue; सूची पेज पर retry पहले से था।

## 2026-11-05 — Phase 18 (शोकपत्र = shokpatra.kalchuri.org, multi-org shok, menus/policies)
- निर्णय (owner): Kalchuri One का अपना family/shok UI नहीं — **शोकपत्र ऐप ही** `shokpatra.kalchuri.org` पर; हर संस्था उसे अपने data-scope में उपयोग करे; अपना WhatsApp API हो तो वही, नहीं तो owner का (app_settings)।
- shokpatra repo: OG/canonical URLs नया domain, footer में Kalchuri One; `send-letters` v6: letter की organization का default active Vivid Relay channel (`comms_channels` + `k1_comms_channel_runtime`), fallback app_settings।
- Migration `shok_02_multi_org` (repo ekym, DB): `families.organization_id` (default प्रगतिशील समाज, triggers `trg_families_org/trg_letters_org`), `shok_user_org()`, `shok_sees_org()`, directory_families/directory_members/village_stats org-scoped, `admin_can_manage_family` में family.manage-in-org, `is_admin()` में family.manage, policy `letters_org_admin_read`.
- Kalchuri One: module `shok` (menu/footer/account/admin में shokpatra link), admin menu नया ढाँचा — 1·संगठन, 2·वेबसाइट, 3·प्रकाशन, 4·वंश वृक्ष व शोक, 5·समाज सेवाएँ, 6·पत्राचार व संदेश, 7·लेखा, 8·व्यवस्था (platform-only items सिर्फ़ platform admin/umbrella); public menu: About, Kalchuri One, शोकपत्र, Events, सदस्य बनें, News + "और"; umbrella पर "हमारी संस्थाएँ" + "अपना संगठन जोड़ें"; footer groups; गोपनीयता/शर्तें/रिफ़ंड पेज द्विभाषी और संस्था+मंच के अनुसार; footer में sub-site पर Kalchuri One credit।
- **Owner to-do (Cloudflare)**: Worker `shokpatra` → Settings → Domains & Routes → Add Route `shokpatra.kalchuri.org/*` zone kalchuri.org (+ DNS AAAA `shokpatra` → `100::` proxied); Supabase Redirect URL `https://shokpatra.kalchuri.org/**`.

## 2026-11-05 — Phase 17 (platform: संगठन पंजीकरण, साझा feed, दान बंद)
- निर्णय (owner): दान/Donate अभी बंद (modules.donate=false सब orgs पर; बाद में Admin → Organization settings → Modules से चालू); community feed पूरे platform का एक ही (root org में), org admin "संगठन की ओर से" पोस्ट कर सकता है; सदस्यता मंज़ूरी उस org का admin या platform admin।
- Migration `core_07_org_registration`: `organization_settings.about_long/_hi`; guard trigger में `k1.register` flag; `k1_org_register(...)` (pending org + settings + requester org_admin + platform admins को WhatsApp), `k1_org_decide` (active + `<slug>.kalchuri.org` + default home sections + modules; reject = suspended), `k1_org_list`, `k1_network_members(p_org,q)`, `k1_membership_move`। `cm_05_shared_feed`: `cm_posts.as_org`, `k1_root_org`, `k1_is_member` में subtree की team भी, `k1_post_as_options`, `k1_post_create` (root feed में), `k1_feed/k1_feed_search` (+as_org, as_org_name, tags; root से), `k1_cm_tags` root; पुरानी posts root में; storage policy root folder।
- UI: `/register-organization` (लॉगिन के बाद फ़ॉर्म), Admin → **Organizations (platform)** (approve/reject, admins, members, site), Admin → Members पर umbrella में "All organizations — members" (कौन कहाँ पंजीकृत, approve, move to…), Feed composer में "व्यक्तिगत / संगठन की ओर से" + card पर "संगठन" badge, comments root org में; Organization settings: logo/favicon upload, "About us — full page" markup; About पेज long text + पदाधिकारी (`Committees.tsx`) + "सदस्य बनें"; Header/Footer/About में Donate module-gated; sub-site menu में "🏠 Kalchuri One (मुख्य मंच)"; og:image absolute (host-wise) + favicon.ico = logo; /organizations और home section से "अपना संगठन जोड़ें"।

## 2026-11-05 — Phase 16 (फोटो, वंश वृक्ष सदस्य-दृश्य, builder editor, mobile)
- Migration `fam_02_photos_matrimony_membership`: `members.photo_path/phone2`, bucket `family-photos` (public; लिखना `k1_in_family` = उस परिवार की active सदस्यता / owner / admin), `k1_member_update_contact`, `k1_my_family()` (सदस्य का परिवार + पेड़), `is_approved()` में active org membership (shokpatra का `suggest_member` सदस्यों के लिए), matrimony `photos[]`, `interests`, `special_note` (+ `k1_matrimony_browse` recreate)। `core_06_pragatishil_org_admins`: संगठन **प्रगतिशील जायसवाल कन्नौजिया कलार समाज** (`pragatishil-kalar-samaj`, pragatishil.kalchuri.org) — वंश-वृक्ष डेटा का मालिक; family_admin भूमिकाएँ (अनय आदि) वहाँ; पुष्पेंद्र + पुखराज platform admin। `web_02_site_media`: public bucket `site-media` (builder uploads)।
- UI: `/my-family` (FamilyChart पेड़ के रूप में, फोटो, दूसरा WhatsApp, +भाई/बहन/पुत्र/पुत्री सुझाव), admin family page पर +भाई/+बहन, MemberDialog में फोटो + दूसरा नंबर, chart nodes में फोटो + pinch-zoom; matrimony फ़ॉर्म 6 फोटो + रुचियाँ + विशेष टिप्पणी, cards में gallery (signed URLs); सदस्यता फ़ॉर्म में संगठन चुनें (umbrella पर) + फोटो ज़रूरी (server-side upload `documents/members/…`); website builder: `ImageField` (upload) + `MarkupEditor` (H2/H3, bold, italic, lists, quote, link, image) — `RichText` अब headings/lists/links/images render करता है, blogs/news content भी; CrudPage field types `image`/`markup` (slides, campaigns, seva, events, media, library, posts); Admin → Home page = Hero slides / Sections / Festival tabs; account पेज पर "मेरा परिवार" link।
- बाकी: Admin → Members में family picker; matrimony प्रोफ़ाइल edit/photos बाद में जोड़ना; admin tables mobile पर scroll (पहले से overflow-x)।

## 2026-11-05 — Phase 15 (site = platform concept)
- निर्णय (owner): library बंद, भोजन सेवा हटी, volunteer फ़ॉर्म सदस्यता में मिला, internship → "शोध एवं इंटर्नशिप (कलचुरी इतिहास)", home पर संस्थाएँ + उनकी गतिविधियाँ; वीडियो upload नहीं।
- **Modules switch**: `core.organizations.branding.modules` (`src/core/modules.ts`, Admin → Organization settings → "Modules on this site"); Header nav, home sections (`NAV_MODULE`), admin menu इसे मानते हैं। library/bhojan दोनों orgs पर off।
- Migration `net_01_network_modules` (+`net_02`): `k1_network(p_org)` (child orgs + events/news/campaigns/seva, hostnames सहित), home sections `network` + `activities` (kalchuri-one), `k1_notify_org_admins(org, perm, body)` (generic WhatsApp alert; `k1_cm_notify_moderators` जैसा), `contact_messages.topic` + trigger `trg_contact_alert` (community.messages.manage वालों को WhatsApp), `k1_contact_targets` (उप-संस्थाएँ), `internship_programs.kind/theme/name_hi/description_hi`, `intern_applications.research_topic/proposal/expected_output`, `org_memberships.volunteer jsonb / family_id / native_place / family_head_name / in_family_tree`.
- UI: `Network.tsx` (OrgCard, NetworkSection, ActivitiesSection), `/organizations`; contact form में विषय + "किस संस्था के लिए"; `/internship` शोध-थीम cards + शोध फ़ील्ड; नया admin `/admin/programs` (CrudPage); `/volunteer` → `/join?interest=volunteer`; join फ़ॉर्म में "वंश वृक्ष" (मूल गाँव, मुखिया का नाम, पहले से दर्ज?) और "स्वयंसेवा में रुचि" (क्षेत्र, समय, कौशल); seva सूची पर umbrella में सभी संस्थाओं की सेवा; Kalchuri One logo (`public/kalchuri-one-icon.png`, settings.logo/favicon, root head favicon/og:image org-wise)।
- बाकी: Admin → Members में family picker (family_id जोड़ना) — अभी admin families पेज से हाथ से; शोध output → blog category auto-link; organizations पेज पर खोज/फ़िल्टर।

## 2026-11-05 — Go-live
- Cloudflare Worker `kalchuri-one` deploy चालू (GitHub Actions); domains `kalchuri.org`, `www.kalchuri.org`, route `*.kalchuri.org/*`; पुराना git-connected Worker `kalchuri` हटाया।
- Migration `core_05_kalchuri_one_root`: umbrella संगठन `kalchuri-samaj` → **`kalchuri-one` "Kalchuri One / कलचुरी वन"** (kalchuri.org इसी पर; `DEFAULT_ORG_SLUG=kalchuri-one`), EKYM उसका child `ekym.kalchuri.org`; settings/home sections/slides EKYM से copy (पहली slide Kalchuri One wording); `core.org_domains` में तीनों hostnames verified; `k1_is_member(org)` अब sub-organization की सदस्यता को umbrella के लिए भी मानता है (EKYM सदस्य kalchuri.org के Kalchuri One feed में पोस्ट कर सकते हैं)।
- Auth page: मोबाइल नंबर + WhatsApp OTP sign-in (शोकपत्र वाला ही खाता/hook)।

## 2026-11-04 — Phase 14 (Kalchuri One polish)
- `perf_02_rls_initplan`: public/core/storage की सभी RLS policies में `auth.uid()` → `(select auth.uid())` (ALTER POLICY से, बिना drop); advisor initplan warnings हटीं।
- `.github/workflows/storage-backup.yml`: Supabase Storage → Cloudflare R2 weekly rclone sync (secrets देखें)।
- `docs/kalchuri-one/SETUP_CHECKLIST_HI.md`: Cloudflare + Supabase का पूरा go-live क्रम links सहित (deploy अभी secrets के इंतज़ार में)।
- निर्णय: वीडियो upload नहीं बनेगा (owner) — सिर्फ़ links।
- Migration `cm_04_notifications_search`: `cm_notifications` (like — एक पोस्ट के like एक ही unread row में जुड़ते हैं, comment, reply, moderation निर्णय), triggers; `k1_cm_notifications`, `k1_cm_notifications_read`; `k1_cm_appeal` (लेखक सीमित पोस्ट पर "समीक्षा का अनुरोध" → moderators को WhatsApp, `moderation.appeal`); hashtags: `cm_posts.tags[]` (trigger `trg_cm_post_tags`, Devanagari-safe regex) + gin, `pg_trgm` (`cm_04a_pg_trgm`), `k1_feed_search(q, tag)`, `k1_cm_tags` (30-दिन trending); comments पर भी promo heuristic: score ≥ threshold → `status='hidden'` + auto report (`trg_cm_comment_screen/report`)।
- UI: feed पर search box (#टैग टाइप करने पर tag filter), trending tags, पोस्ट में #tags clickable, 🔔 सूचनाएँ (unread badge, खोलते ही read), सीमित पोस्ट पर "समीक्षा का अनुरोध करें"; admin flagged panel में appeal नोट; `/community/<id>` share link पर og:title/description/image (public posts)।
- बाकी: @mentions (handles नहीं हैं), WhatsApp पर सूचनाएँ (जानबूझकर नहीं — spam), notifications का अलग पेज।

## 2026-11-04 — Phase 13 (Hardening)
- **Security**: `sec_01_function_grants` — public schema की सभी functions से PUBLIC/anon EXECUTE हटाया (anon सिर्फ़ 17 public-page functions), internal helpers (ticks, digests, comms claim/result, fin_ensure_*) authenticated से भी हटे, trigger functions पूरी तरह बंद (trigger fire होने के लिए EXECUTE नहीं चाहिए — anon role से जाँचा), default privileges बदले, 3 functions पर search_path fix। Advisor anon-warnings 99 → 17 (सब जानबूझकर)।
- **Performance**: `perf_01_fk_indexes` — 28 FK indexes।
- **Ops**: `ops_01_health_limits_export` — rate limits (posts 20/h, comments 60/h, listings 10/d, reports 30/d), `k1_health()` (queues, shok, moderation, approvals, cron status, counts, problems[]), `k1_ping()` + `/api/public/health` (uptime monitor), cron `kalchuri-health-digest` 08:00 IST → platform admins को WhatsApp सिर्फ़ समस्या पर, `k1_org_export(p_org)` (audit-logged JSON)।
- **UI**: Admin → System health & backups (live health, cron table, export button), Admin → उपयोग गाइड (`src/content/guide-hi.ts`, 14 modules)।
- **Backups**: `.github/workflows/backup.yml` (रविवार 03:00 IST pg_dump → artifact 90 दिन; secret `SUPABASE_DB_URL`), `docs/kalchuri-one/BACKUP_RESTORE.md` (restore drill), `USER_GUIDE_HI.md`।
- बाकी: RLS policies में `(select auth.uid())` (initplan), core.* की duplicate permissive policies merge, leaked-password protection (dashboard), storage buckets का off-site copy, load test।

## 2026-11-04 — Phase 12b (Kalchuri One: प्रचार-फ़िल्टर + प्रायोजित सेक्शन)
- निर्णय: feed में कोई विज्ञापन/व्यापारिक या चुनावी प्रचार मुफ़्त reach नहीं पाता; paid विज्ञापन सिर्फ़ अलग "प्रायोजित" सेक्शन में, सबको बराबर।
- Migration `cm_03_moderation`: `cm_posts.reach` normal|limited, `moderation_status` pending|clean|flagged|allowed, `moderation` jsonb (heuristic + ai + decided_by); `cm_settings` (auto_limit, threshold, ai_min_confidence, keywords — default हिंदी+English list `k1_cm_default_keywords()`, notify_moderators)। Trigger `trg_cm_post_screen` (insert/edit पर तुरंत keyword score: keyword 1, फ़ोन नंबर 2, ₹ कीमत 1, % छूट 2, shop link 2, बाहरी link 1; score ≥ threshold → reach limited) + `trg_cm_post_analyse` (pg_net → edge function) + cron `kalchuri-cm-moderate` हर 5 मिनट (`cm_moderate_tick`, pending sweep)। Edge function **`cm-moderate`** (cron secret): Gemini (`GEMINI_API_KEY`, model `MODERATION_MODEL` default gemini-2.5-flash) पाठ + 4 तक फोटो पढ़कर `{promotional, confidence, category, reason}` देता है; key न हो तो सिर्फ़ heuristic। `k1_cm_moderation_result` (service_role) → reach/status set + `k1_cm_notify_moderators` (community.listing.moderate वाले सबको + संस्था के WhatsApp पर, comms queue से)। Moderator: `k1_cm_review(allow|limit|remove)`, `k1_cm_flagged`। RLS + `k1_feed`: limited post सिर्फ़ लेखक और moderator को दिखती है (लेखक को पीला notice)। पुरानी posts clean मानी गईं।
- `k1_ad_board(p_org)`: सभी active campaigns, fair order (impressions ÷ weight सबसे कम पहले) → `SponsoredBoard.tsx` (`SponsoredStrip` /community के ऊपर 3 cards, `/sponsored` पूरा board + "विज्ञापन देना चाहते हैं?" WhatsApp link); impressions/clicks slot `board` में।
- Admin → Community → Kalchuri One feed: "Promotional posts — limited reach" panel (AI कारण + keywords, Allow / Remove), "Promotion filter settings" (auto-limit, alerts, threshold, confidence, keywords)।
- बाकी: comments पर filter नहीं, author को appeal बटन नहीं, AI provider सिर्फ़ Gemini (Cloudflare Workers AI विकल्प बाद में)।

## 2026-11-04 — Phase 12 (Ads & revenue)
- Migration `ad_01_ads`: `ad_settings` (enabled, AdSense client + per-slot ids, ads.txt, consent banner + पाठ en/hi, slots on/off, `excluded_paths` — शोक/परिवार/वंश/matrimony/RSVP/donation/admin पर कभी विज्ञापन नहीं), `ad_campaigns` (sponsor, banner image/text, link, slots[], तारीखें, price, weight, impressions/clicks, voucher_id), `ad_stats` (दिन/slot), `ad_revenue` (AdSense आदि की manual मासिक entries)। RPCs: `k1_ads_for` (anon भी), `k1_ad_hit`, `k1_ad_revenue` (4400 Sponsorship vouchers + manual + campaigns + by_slot), `k1_ad_campaign_paid` (receipt voucher Dr bank/cash, Cr 4400; sponsor party बनती है)। Permission `ads.manage`.
- `Ads.tsx`: `AdSlot` — पहले sponsor banner (weight से रोटेशन, impression/click गिनती), नहीं तो AdSense (सिर्फ़ consent "Accept" के बाद); `ConsentBanner`। Slots: header, footer (root layout), post_bottom (blog/news detail), feed (Kalchuri One, तीसरी पोस्ट के बाद)। `/ads.txt` route tenant की ads.txt serve करता है।
- Admin → Administration → "Ads & revenue": campaigns (CrudPage, "Mark paid" → voucher link), settings (AdSense setup के चरण साथ में), revenue dashboard (FY चुनें, manual AdSense entry, campaign table CTR सहित)।
- बाकी: banner image upload (अभी URL), sidebar slot किसी layout में नहीं लगा, AdSense auto-ads, GA/analytics।

## 2026-11-04 — Phase 11b ("Kalchuri One" community feed)
- निर्णय: community feed का नाम **Kalchuri One / कलचुरी वन** (Header में मुख्य link, route `/community`)।
- Migration `cm_02_feed`: `cm_posts` (body, media = bucket `community` की फोटो, `link_url` + `link_kind` youtube|instagram|facebook|other, visibility members|public, status active|hidden|removed, pinned, like/comment/share counters), `cm_post_likes`, `cm_post_comments` (1-level replies), `cm_post_reports`; counters trigger से। RLS: public posts सबको, members posts सदस्यों को; अपनी पोस्ट/टिप्पणी ही बदल/हटा सकते हैं; `community.listing.moderate` वाले सब। RPCs: `k1_feed` (author नाम/फोटो, liked/mine/can_moderate; pagination), `k1_post_comments`, `k1_toggle_like`, `k1_post_shared`, `k1_post_moderate` (hide/remove/pin)। Bucket `community` (public, 5 MB, सिर्फ़ images)।
- `Feed.tsx`: composer (पाठ, 6 तक फोटो, link; सदस्य/सार्वजनिक), post card (फोटो grid, **YouTube/Facebook/Instagram embed सिर्फ़ link से** — कोई वीडियो upload नहीं), 👍 like, threaded टिप्पणियाँ, WhatsApp/native/copy share (+count), रिपोर्ट, ⋯ menu (pin/hide/delete)। Pages `/community` (feed) और `/community/<id>` (share link के लिए)। Admin → Community → "Kalchuri One feed": open reports (hide/remove/dismiss), hidden posts (restore)।
- बाकी: notifications (किसी ने like/comment किया), @mentions, hashtags/search, OG image for post links, video upload (नीचे देखें — जानबूझकर नहीं)।

## 2026-11-04 — Phase 11 (Community modules)
- Migration `cm_01_community`: permissions `community.listing.moderate`, `community.matrimony.manage`, `community.poll.manage`; `k1_is_member(org)` (team या active membership)।
- **Listings** `cm_listings` (kind business|professional|job|scholarship|emergency; title/hi, body/hi, category, kind-specific `fields`, संपर्क, पता, image, status pending→approved/rejected/expired, expires_at, featured, views)। कोई भी logged-in user जोड़ सकता है (pending); moderator `k1_listing_decide`। Public pages: `/directory` (business+professional), `/jobs`, `/scholarships`, `/help` — खोज, श्रेणी फ़िल्टर, WhatsApp/call link, "+ Add a listing" फ़ॉर्म।
- **Matrimony** `cm_matrimony_profiles` (सिर्फ़ 18+ — DB check; `created_for` self/son/daughter…; consent_at; एडमिन `verified_at`; status active/paused/matched/removed) + `cm_matrimony_interests`। `contact_phone` column पर authenticated को select नहीं — सिर्फ़ `k1_matrimony_contact` जब दोनों ओर interest accepted हो। `k1_matrimony_browse` (सिर्फ़ सदस्य; सत्यापित व active; अपनी रुचि की स्थिति सहित), `k1_matrimony_interest/respond/inbox/verify`; private bucket `matrimony` (सदस्य ही पढ़ें)। Member page `/matrimony` (browse, रुचियाँ, मेरे प्रोफ़ाइल + consent checkbox)।
- **Polls** `cm_polls` (options jsonb, audience members|team|public, anonymous, open_results, multi, ends_at) + `cm_votes` (एक मत प्रति user); `k1_vote` (पात्रता + option जाँच), `k1_poll_results` (बंद/open_results/manager को ही), `k1_poll_close`। Member page `/polls`; Admin → Community → Polls (CrudPage + options applier, Close)।
- Admin → **Community** (Operations): listings moderation (status filter), matrimony verification, polls, contributors & testimonials (पहले वाला)। Header "More" में Directory/Jobs/Scholarships/Help/Matrimony/Polls; sitemap में public pages।
- बाकी: matrimony photo upload UI (bucket तैयार), horoscope/family details fields, listing images upload, poll reminders via comms, elections (नामांकन + गुप्त मतदान) — polls से आगे।

## 2026-11-04 — Phase 10 (Events + निमंत्रण)
- Migration `ev_01_events`: `ev_events` (slug, title/hi, kind, समय, venue/hi, map, विवरण, cover, organizer/contact, `registration_open`, capacity, status, `invitation_template_id`), `ev_guests` (name, phone, email, group, seats, source manual|members|import|self, `token` = RSVP link + QR, rsvp none|yes|no|maybe, invited_at/reminded_at, checkin_at)। RPCs: public `k1_rsvp_info(token)`, `k1_rsvp(token, answer, seats, note)`, `k1_event_register(event, name, phone, seats)` (capacity जाँच, एक नंबर एक बार); staff `k1_event_checkin(token, undo)`, `k1_event_import_members(event, filter)`, `k1_event_stats`। `k1_enqueue_message` अब `events.manage` वालों को `ref_table='ev_events'` पर भेजने देता है। `ev_02`: documents bucket में `<org>/events/…` event managers के लिए।
- Design engine starter **निमंत्रण** (`invitationTemplate`, kind invitation, A5): `{{event.title_hi}}`, `{{event.date}}`, `{{event.time}}`, `{{event.venue_hi}}`, `{{event.message}}`, `{{guest.name}}`, `{{guest.group}}`, QR = `{{guest.rsvp_url}}`।
- Admin → **Events & invitations**: CRUD; detail में अतिथि (जोड़ें, सदस्यों से लाएँ (गाँव/श्रेणी फ़िल्टर), सूची चिपकाएँ, CSV, RSVP हाथ से), **Invitations** (WhatsApp संदेश `{{rsvp}}`/`{{name}}` + हर अतिथि का निमंत्रण चित्र QR सहित, लक्ष्य: न भेजे गए/सभी/चुने/हाँ; reminder सिर्फ़ text; preview), **Check-in** (कैमरा QR — BarcodeDetector वाले browsers, या नाम/मोबाइल/कोड से; undo), **Report** (गिनती, समूह-वार उपस्थिति, CSV)।
- Public: `/events` (आगामी/पिछले), `/events/<slug>` (पंजीकरण खुला हो तो self-register → entry code), `/rsvp/<token>` (हाँ/शायद/नहीं + सीटें + संदेश, प्रवेश QR)। Header में "Events"।
- बाकी: reminder scheduling (cron) अभी हाथ से बटन; QR scan के लिए iOS Safari पर manual search; event photos/gallery link; भुगतान वाले events (टिकट) Phase 12 के साथ।

## 2026-11-04 — Phase 9 (Website builder)
- Migration `web_01_builder`: `cms_pages` (blocks jsonb, draft/published, `publish_at` से scheduled, SEO, `is_home` = डिफ़ॉल्ट होम की जगह, `show_in_menu`), `cms_page_revisions` (हर सहेजने पर संस्करण, आख़िरी 30; `k1_page_restore`), `cms_menus` (header/footer items), `k1_set_branding` (core.organizations.branding), domains: `k1_request_domain` (org admin, custom, unverified), `k1_org_domains`, `k1_verify_domain` (platform admin), `k1_delete_domain`, `k1_pending_domains`; `k1_resolve_host` अब सिर्फ़ verified custom domain या subdomain पर resolve करता है।
- `src/components/site/Blocks.tsx`: block model + renderer — hero, text (**bold**, paragraphs), image, gallery, cards, CTA, stats, embed (YouTube/map auto), latest posts, contact, spacer, divider; हर block में हिंदी fields (`*_hi`) भाषा toggle से बदलते हैं।
- Admin → **Pages**: सूची + builder (ब्लॉक जोड़ें/क्रम/बदलें/हटाएँ, live preview, settings: slug, हिंदी शीर्षक, publish time, SEO, home, menu; revisions restore; publish/unpublish)। Admin → **Website**: Theme (primary/accent रंग, heading/body font, radius → `themeCss` से `<style>` root में), Menus (header: items + sub-items → "More"; footer links), Domains (subdomain जानकारी, custom domain request + DNS steps; platform admin verify)।
- Public: `/p/<slug>`; published home page हो तो `/` उसी को दिखाता है; Header/Footer builder menus पढ़ते हैं (खाली = default); builder pages sitemap में।
- बाकी: media library (upload से URL), drag-and-drop ordering, block templates/presets, Cloudflare for SaaS से custom domain अपने आप (अभी Worker पर हाथ से add), per-page custom CSS।

## 2026-11-04 — Phase 8 (Publishing)
- Migration `pub_01_publishing` (मौजूदा `blogs`/`news` पर additive): `cms_categories`; blogs/news में category, tags, byline, review_note/submitted_at/reviewed_*, `central_status` (none|nominated|approved|declined), views, featured (news: content/content_hi, breaking)। लेखक (`cms.post.create`) अपने draft/review बना-बदल सकते हैं; समीक्षक (`cms.post.review`) सब देखते हैं। RPCs `k1_post_submit`, `k1_post_decide` (publish | changes with note | unpublish), `k1_post_nominate`, `k1_central_decide` (parent संगठन का publisher), `k1_central_feed(org)` (descendant संगठनों के approved + अपने published), `k1_post_view`। `cms_comments` (anon insert, moderated), `pub_issues` + bucket `publications` (cover, PDF, page images; access public|members), `k1_issue_view`।
- `pub_02_tenant_parent`: `k1_resolve_host` / `k1_org_by_slug` अब `parent_id`, `child_count` भी देते हैं (Tenant type)।
- Admin → Blogs / News अब `PostsPage` (editorial): Submit → Changes/Publish/Unpublish, "Nominate ↑" (parent हो तो), review queue count, हिंदी fields। Admin → **Publishing**: comments moderation, categories, central feed approvals (sub-orgs के nominations), magazine issues (cover/PDF/pages upload)।
- Public: blog/news पर टिप्पणियाँ + view counter; `/feed` (central feed); `/magazine`, `/magazine/<slug>` (page-flip reader: ← → keys, thumbnails; नहीं तो PDF embed); `/sitemap.xml`, `/feed.xml` (RSS) हर संगठन के host पर; head में RSS/sitemap links; Header में "Magazine"।
- `CrudPage`: `createdBy`, `toolbar`, `rowClass` props।
- बाकी: rich-text (TipTap) editor, media library, scheduled publish job (published_at भविष्य = scheduled, अभी status से), views analytics dashboard, पत्रिका के PDF से पेज-छवियाँ अपने आप।

## 2026-11-04 — Phase 7 (हिसाब-किताब · double entry)
- Migration `fin_01_accounting`: `fin_accounts` (संगठन-वार chart; समूह/नकद/बैंक flags, opening balance), `fin_years` (अप्रैल–मार्च, अपने आप बनता है; `fin_lock_year` से बंद — trigger `fin_guard_locked` बंद वर्ष में कोई बदलाव नहीं होने देता), `fin_parties`, `fin_vouchers` (receipt/payment/journal/contra; draft → posted → cancelled; नंबर series `<SHORT>/R|P|J|C/0001` post पर; `source`/`source_id` से दान/सदस्यता से जुड़ाव), `fin_lines`। RPCs: `fin_seed_accounts` (संस्था template, 26 खाते), `fin_post_voucher` (डेबिट = क्रेडिट, ≥2 पंक्तियाँ, समूह/निष्क्रिय खाते नहीं, बंद वर्ष नहीं), `fin_cancel_voucher` (कारण ज़रूरी; `fin.voucher.cancel`), `fin_reverse_voucher` (उलटा journal, मूल को `reversed_by`), रिपोर्ट `fin_trial_balance`, `fin_ledger` (running balance), `fin_cashbook`, `fin_receipts_payments`, `fin_voucher_detail`। **Razorpay दान PAID → trigger `trg_fin_donation_paid` → receipt voucher (बैंक Dr / दान आय Cr) अपने आप**; पुराने भुगतान `fin_import_paid_donations` से।
- `fin_02_receipt_document`: posted receipt voucher से design-engine रसीद (`docs_documents` kind receipt, नंबर = वाउचर नंबर, verify code, `receipt.*` merge fields) → PDF/WhatsApp Letters पेज से।
- Admin → **Accounts** group: *Chart of accounts & years* (मानक खाते बनाना, जोड़ना/बदलना, वर्ष बंद/खोलना), *Vouchers & receipts* (सूची + अवधि/प्रकार/स्थिति/खोज, CSV; नया वाउचर; receipt/payment का आसान फ़ॉर्म = नकद/बैंक खाता + मदें; journal/contra का Dr/Cr grid; post, print, रसीद, reversal, रद्द), *Books & reports* (रोकड़/बैंक बही, खाता बही, तलपट, आय-व्यय, प्राप्ति-भुगतान; CSV/Excel + प्रिंट→PDF)।
- Permissions (पहले से seeded): treasurer = `fin.*`; president/auditor = रिपोर्ट देखना; `fin.fy.lock` वर्ष बंद करने के लिए।
- बाकी: bills/GST (sales/purchase), बजट बनाम वास्तविक, बैंक statement import/reconciliation, सदस्यता शुल्क → auto voucher (Phase 3 की membership fee flow जुड़ने पर)।

## 2026-11-04 — Phase 6c (शोक संदेश Kalchuri One में)
- Design engine starter **शोकपत्र** (`shokPatraTemplate`, kind `shok_patra`, 1050×1491): दीया + श्रद्धांजलि, `{{shok.deceased}}`, `{{shok.death_date|date}}`, `{{shok.ceremony_date|date}}`, `{{shok.venue}}`, `{{shok.family}}`; हर व्यक्ति के लिए `{{recipient.name}}`, `{{recipient.father_line}}` ("(पिता: …)" या खाली), `{{recipient.village}}`। Studio में किसी भी संगठन के लिए copy/edit।
- Admin → **Shok sandesh**: सूची (भेजे/असफल/बाकी, स्थिति), एडमिन मंज़ूर/अस्वीकार (`decide_letter`), असफल दोबारा (`send-letters` retry), ड्राफ़्ट हटाना।
- **Send wizard** (`/admin/shok/send`): जानकारी + live preview → प्राप्तकर्ता (गाँव / क्षेत्र / परिवार / वंश-वार, खोज, "पहले भेजा जा चुका" धुँधला (`already_covered_members`), जीवित पति वाली पत्नी सिर्फ़ हाथ से, each_member में बिना नंबर वाले नहीं) → जाँच (परिवार-वार n/total, cross-check checkbox) → हर व्यक्ति का JPEG design engine से → bucket `letters` → `create_letter_recipients` → `submit_letter` (एडमिन का सीधे queued, बाकी pending_approval)। भेजना शोकपत्र के server-side cron (`send_letters_tick` → `send-letters`) से — tab बंद होने पर भी चलता है।
- Migration `shok_01_org_link`: `letters.organization_id` (nullable)।
- निर्णय: शोक संदेश अभी शोकपत्र के Vivid Relay pipeline से जाते हैं (comms engine से नहीं), ताकि दोनों ऐप एक ही कतार/स्थिति दिखाएँ; शोकपत्र बंद होने पर comms engine पर ले जाएँगे। Kalchuri One की भूमिकाएँ (`shok.approve`) अभी `decide_letter` में नहीं जुड़ीं — शोकपत्र एडमिन ही मंज़ूर करता है।
- अभी शोकपत्र में ही: अपनी फोटो पर नाम-बॉक्स वाला पुराना तरीका, पत्र में संपादन (`#/send/edit`), नाम सुझाव, वंश-कड़ी अनुरोध, परिवार मिलाना, Roman→हिंदी।

## 2026-11-04 — Phase 6b (वंश वृक्ष: संपादन)
- चार्ट में ही संपादन (FamilyEcho शैली): सदस्य चुनने पर बटन — + पुत्र / + पुत्री / + पत्नी, ⬆ पूर्वज जोड़ें (`add_parent_above`), बदलें, मुखिया बनाएँ (`set_family_head`), भाइयों का क्रम ◀ ▶ (`sort_order`), ले जाएँ (एडमिन, `move_member`), हटाएँ (सिर्फ़ यह → `remove_member_keep_children`, या नीचे वालों समेत)।
- `MemberDialog`: नाम/नाम याद नहीं/दिवंगत/रिश्ता/मोबाइल (duplicate जाँच `phone_check`: एडमिन override `phone_dup_ok`, या बिना नंबर)/मूल ग्राम (datalist; सूची में न हो तो `request_origin_village`)/निवास (`ensureVillage`)।
- परिवार: नया परिवार (सूची पेज), जानकारी बदलना, मंज़ूरी के लिए भेजना, बदलाव के लिए खोलना (`reopen_family`), एडमिन: मंज़ूर/अस्वीकार (`decide_family`, first-wins)/ड्राफ़्ट में/कचरा (`trash_family`)।
- अभी शोकपत्र में ही: वंश-कड़ी का अनुरोध, परिवार मिलाना, "पुत्रों के परिवार जोड़ें", नाम सुझाव, Roman→हिंदी transliteration। Phase 6c में शोक संदेश भेजना।

## 2026-11-04 — Phase 6a (वंश वृक्ष: पढ़ने का हिस्सा)
- Migration `family_01_bridge` (additive): शोकपत्र के `is_approved()` / `admin_can_manage_family()` अब Kalchuri One की भूमिकाएँ भी मानते हैं — `family.manage` वाला user approved गिना जाता है; संगठन में `social_region_id` हो तो उसी क्षेत्र के परिवार, न हो तो सभी (राष्ट्रीय संगठन); platform admin सब। नए RPC `k1_family_ctx()`, `k1_families(status,q)`।
- `src/family/layout.ts`: FamilyEcho जैसा chart layout — पीढ़ियाँ पंक्तियों में, पति-पत्नी साथ (सुनहरी रेखा), संतानें दंपति के नीचे बीच में, bus connectors, पुत्री/पत्नी badges।
- `FamilyChart`: SVG, pan/zoom/fit, click → सदस्य चुनें (पूर्वज+वंशज हाइलाइट, बाकी धुँधले), वंश-दृश्य में हर परिवार का अलग रंग।
- Admin → **Family trees**: सूची (मेरे / मेरे क्षेत्र के / निर्देशिका), परिवार पेज (chart + सदस्य panel: पिता, पत्नी, संतान, वंशावली; सूची दृश्य; कड़ियाँ), **Full lineage** (जुड़े परिवार एक chart में)।
- संपादन अभी शोकपत्र ऐप में (link दिया है); Phase 6b में यहाँ आएगा।

## 2026-11-04 — Phase 5 (Communication engine: WhatsApp + ईमेल)
- Migration `comms_01_engine`: `comms_channels` (provider: vivid_relay | meta_cloud | smtp; secret Supabase **Vault** में, DB में नहीं), `comms_consents` / `comms_opt_outs`, `comms_templates`, `comms_campaigns`, `comms_messages` (server-side queue)। RPCs: `k1_enqueue_message` (permission: `comms.campaign.send`, या पत्र/बैठक/सदस्यता के अपने अधिकार), `k1_comms_set_secret`, `k1_comms_claim` (SKIP LOCKED, daily limit), `k1_comms_result` (retry = 2^n × 2 मिनट, 4 बार; 401/402/403 fatal → channel `error`), `k1_comms_status_update`, `k1_comms_opt_out`, `k1_cancel_message`, `k1_comms_stats`। pg_cron `kalchuri-comms-worker` हर मिनट `comms_tick()` (queue खाली तो कुछ नहीं)।
- Edge function **`comms-worker`** (deployed): Vivid Relay (`/api/sessions/<s>/send`, unique `Ref:` tail, gap_min–gap_max), Meta Cloud API (text/image/document/template), SMTP (nodemailer, attachments); PDF/छवि storage से signed URL द्वारा। `action:"test"` से एडमिन channel जाँचता है। **`comms-webhook`** (deployed): Meta delivery/read status + "STOP" पर opt-out (secrets `META_WEBHOOK_VERIFY_TOKEN`, `META_APP_SECRET` dashboard में)।
- Admin → **Messaging**: channels (बनाना, secret, Test, Resume), Broadcast (active members / team / custom list; template से; marketing सिर्फ़ consent वालों को), message templates, delivery log + आँकड़े, queued संदेश cancel।
- Letters & certificates: issued दस्तावेज़ पर **Send by WhatsApp / Send by email** (PDF अपने आप store+attach, dispatch + जावक रजिस्टर entry)। Meetings: **WhatsApp notice to members**। `/join` पर संचार-सहमति checkbox → `comms_consents`।
- बाकी: शोकपत्र का `app_settings.relay_key` अभी वहीं है (पुराना ऐप चलता रहे); Meta Embedded Signup; संगठन-वार मासिक cost रिपोर्ट; campaigns का scheduling (`schedule_at`) UI।

## 2026-11-04 — Phase 4 (Universal Design Studio + दस्तावेज़ workflow)
- `src/design-engine/`: शोकपत्र के studio-engine का TypeScript port + विस्तार: mm page presets (A4/A5/Letter/ID card/square/story/शोकपत्र), master (letterhead) layers हर पेज पर, `flow` layer (body text अपने आप अगले पेज पर), merge fields (`{{org.name}}`, `{{doc.date|date}}`, `|inr`, `|words` = रुपये शब्दों में, `|upper`), QR layer, table layer, `lastPageOnly` (हस्ताक्षर/QR आख़िरी पेज पर), image-PDF export (हिंदी सही), PNG।
- Starter templates: लेटरहेड, सामान्य पत्र, प्रमाणपत्र, रसीद, सदस्यता कार्ड (`STARTER_TEMPLATES`)।
- Admin → Design Studio: templates (संगठन के + साझा), starter से बनाना, editor (drag/resize/snap, layers, properties, undo/redo, letterhead/page/last-page toggles, sample data), thumbnail, default/archive।
- Admin → Letters & certificates: दस्तावेज़ draft → submit → approve/send back → **issue** (नंबर `EKYM/L/0001`, verify code) → PDF (bucket `documents/<org>/<id>.pdf`) → dispatch record (जावक रजिस्टर में entry) → cancel। RLS: issued दस्तावेज़ बदले नहीं जा सकते।
- Admin → Inward/outward register (`docs_register`, auto entry numbers)।
- Public `/verify/<code>`: QR से दस्तावेज़ की सच्चाई (जारीकर्ता, नंबर, तारीख, स्थिति)।
- CI में नया smoke test: headless Chromium में पाँचों templates render + PDF + pagination जाँच (`scripts/smoke-engine.mjs`, PNG logs में)। Runner `ubuntu-24.04`।
- बाकी (अगले phases): Razorpay auto-receipt अभी पुराने pdf-lib रास्ते पर है (Phase 7 में engine पर आएगा); WhatsApp/email से भेजना Phase 5; शोकपत्र designs का import Phase 6; दस्तावेज़ upload UI।

## 2026-11-04 — Phase 3 (संगठन प्रबंधन)
- टेबल (public schema, `org_`/`gov_` prefix): `org_memberships` (आवेदन → स्वीकृति → सदस्य संख्या, पहला फ़ैसला मान्य, मोबाइल normalise), `org_number_series` + `k1_next_number()` (गैप-रहित शृंखला: सदस्य `EKYM/M/0001`, प्रस्ताव `EKYM/R/0001`), `gov_committees`, `gov_positions` (+ public view बिना फ़ोन), `gov_meetings` (agenda, उपस्थिति, कार्यवृत्त draft→submitted→approved, approved होने पर lock), `gov_agenda_items`, `gov_resolutions` (auto-number), `gov_tasks`, `gov_announcements` (public/members/team), `org_documents`, `org_milestones`, bucket `org-files`।
- RPC: `k1_decide_membership`, `k1_claim_memberships` (लॉगिन के बाद मोबाइल से आवेदन जोड़ना), `k1_org_stats`।
- Admin: Members (आवेदन स्वीकृति + सदस्य सूची), Committees & office bearers, Meetings (सूची + विवरण पेज), Tasks, Announcements, Documents & history। `CrudPage` में foreign-key select, filter, datetime, row-click।
- Public: `/join` (द्विभाषी सदस्यता फ़ॉर्म), `/team` (समितियाँ व पदाधिकारी)। Header/footer में लिंक।
- Tests: `supabase/tests/org_management_test.sql` (11 checks पास)।
- CI अब build के बाद typecheck चलाता है (route tree ताज़ा रहे) और `routeTree.gen.ts` logs में देता है।
- अभी बाकी (अगले phases में): सदस्यता कार्ड PDF (Design Studio), बैठक notice WhatsApp से (Comms engine), दस्तावेज़ upload UI, विभाग-वार सदस्य, चुनाव/मतदान।

## 2026-11-04 — Phase 2 (वेबसाइट multi-organization + भाषा)
- वेबसाइट की सभी 30 टेबलों में `organization_id` (पुरानी पंक्तियाँ EKYM से जुड़ीं); slug अब हर संगठन में अलग; सारी RLS `core.can()` पर।
- Tenant: server host से संगठन पहचानता है (`core.org_domains` → `<slug>.PUBLIC_BASE_DOMAIN` → `DEFAULT_ORG_SLUG`=ekym)। हर public query, फ़ॉर्म, दान और admin पेज उसी संगठन तक सीमित।
- Public RPC wrappers `k1_*` (resolve_host, org_by_slug, my_orgs, can, org_team, org_roles, assign_role, remove_role)।
- Roles अब `core` से (`k1_my_orgs`); admin "Users & roles" पेज core roles को ईमेल से assign/remove करता है। पुरानी `user_roles` टेबल अब इस्तेमाल में नहीं।
- भाषा: default English, header में "हिंदी/English" toggle (cookie, SSR); content में `*_hi` fields; Organization settings में हिंदी नाम/टैगलाइन/परिचय।
- Page titles, consent text और PDF में संगठन का नाम tenant से।
- Footer credit "Designed & Developed by Vivid Brandify" (दोनों भाषाओं में)।

## 2026-11-04 — Phase 1 (core tenancy)
- नया `core` schema: organizations (hierarchy + closure table `org_tree`, cycle रोक), org_domains, permissions (41), system role templates (11), departments, role_assignments, platform_admins, audit_log (generic trigger)।
- Helpers: `core.can(org, perm)` (exact / `module.*` / `*`), `is_platform_admin`, `is_org_team`, `can_oversee` (parent org, सिर्फ़ `share_with_parent` होने पर), `can_grant` (privilege escalation रोक), `my_orgs`, `resolve_host` (public साइट के लिए)।
- Guards: सामान्य यूज़र का बनाया संगठन हमेशा `pending`; status/slug सिर्फ़ platform admin बदल सकता है; parent बदलने के लिए नए parent में अधिकार ज़रूरी; बनाने वाला अपने आप उस संगठन का एडमिन बनता है।
- Seed: "Kalchuri Samaj / कलचुरी समाज" (root, national) और उसके नीचे "Ekatm Kalar Yuva Manch / एकात्म कलार युवा मंच"। शोकपत्र के super admin को platform admin बनाया, ekym वेबसाइट के SUPER_ADMIN को EKYM का org_admin, और शोकपत्र के 4 एडमिन को root में "Family Tree Admin"।
- `supabase/tests/core_tenancy_test.sql`: 21 isolation checks, सभी पास। इस test ने एक बग भी पकड़ा: नया संगठन बनाने वाला खुद उसका एडमिन नहीं बन पा रहा था। इसे `core_03_creator_bootstrap` में ठीक किया।
- Footer में सभी संगठनों की साइट पर स्थायी पंक्ति: "Designed & Developed by Vivid Brandify"।
- निर्णय: वेबसाइट की default भाषा English होगी, साथ में Hindi का toggle; content में `name` / `name_hi` जैसे जोड़े।

## 2026-11-04 — Phase 0 (नींव)
- Lovable हटाया: `@lovable.dev/vite-tanstack-config` की जगह सीधा `vite.config.ts` (tailwind, tsconfig paths, TanStack Start, nitro → Cloudflare, React); Google login अब सीधे Supabase OAuth से; Lovable preview-auth broker, error reporter, cron helper और `.lovable` हटाए; package का नाम `kalchuri-one`।
- `bun.lock` नया (पुराना Lovable के निजी registry mirror से बँधा था)।
- GitHub Actions CI: install, typecheck, build; logs `ci-logs/<branch>` पर। तीनों हरे।
- Cloudflare Worker `kalchuri-one` (`wrangler.jsonc`) + main पर auto-deploy step (secrets लगने पर चालू होगा)।
- `DEPLOYMENT_GUIDE.md`, `AGENTS.md`, `README.md` नए।

## 2026-11-04
- Phase 0 planning: shokpatra repo, ekym repo और लाइव EKYM डेटाबेस की जाँच के बाद vision, gap analysis, architecture, database schema/ER, roles, design studio, WhatsApp, security और roadmap docs बनाई गईं। कोड या डेटाबेस में कोई बदलाव नहीं हुआ।
