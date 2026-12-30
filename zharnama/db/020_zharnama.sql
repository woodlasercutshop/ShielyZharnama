-- ShielyZharnama: таблицы и функции портала объявлений. Устройство взято из рабочей базы.
create schema if not exists app;
set local check_function_bodies = off;
create sequence if not exists public.ads_id_seq;
create sequence if not exists public.audit_log_id_seq;
create sequence if not exists public.chat_msgs_id_seq;
create sequence if not exists public.payments_id_seq;
create sequence if not exists public.subs_id_seq;
create sequence if not exists public.users_id_seq;
create table if not exists public.users (id bigint default nextval('users_id_seq'::regclass) not null, phone text not null, name text not null, created_at timestamp with time zone default now() not null);
alter table public.users enable row level security;
alter sequence public.users_id_seq owned by public.users.id;
create table if not exists public.staff (phone text not null, role text not null, name text not null, pass_hash text);
alter table public.staff enable row level security;
create table if not exists public.sessions (token text default encode(extensions.gen_random_bytes(32), 'hex'::text) not null, role text not null, phone text not null, name text not null, created_at timestamp with time zone default now() not null, expires_at timestamp with time zone default (now() + '30 days'::interval) not null);
alter table public.sessions enable row level security;
create table if not exists public.act_requests (id uuid default gen_random_uuid() not null, name text not null, phone text not null, status text default 'pending'::text not null, code_hash text, code_exp timestamp with time zone, created_at timestamp with time zone default now() not null, ok_at timestamp with time zone);
alter table public.act_requests enable row level security;
create table if not exists public.audit_log (id bigint default nextval('audit_log_id_seq'::regclass) not null, t timestamp with time zone default now() not null, msg text not null);
alter table public.audit_log enable row level security;
alter sequence public.audit_log_id_seq owned by public.audit_log.id;
create table if not exists public.attempts (key text not null, n integer default 0 not null, locked_until timestamp with time zone);
alter table public.attempts enable row level security;
create table if not exists public.ads (id bigint default nextval('ads_id_seq'::regclass) not null, owner_phone text not null, owner_name text not null, title text not null, price integer default 0 not null, category text default 'Другое'::text not null, descr text default ''::text not null, photo_path text, title_i18n jsonb, descr_i18n jsonb, tariff text, status text default 'draft'::text not null, expires_at timestamp with time zone, created_at timestamp with time zone default now() not null, photos text[] default '{}'::text[] not null);
alter table public.ads enable row level security;
alter sequence public.ads_id_seq owned by public.ads.id;
create table if not exists public.payments (id bigint default nextval('payments_id_seq'::regclass) not null, user_phone text not null, user_name text not null, ad_id bigint, ad_title text, tariff text not null, sum integer not null, status text default 'pending'::text not null, created_at timestamp with time zone default now() not null, paid_at timestamp with time zone, kind text default 'new'::text not null, base_sub bigint);
alter table public.payments enable row level security;
alter sequence public.payments_id_seq owned by public.payments.id;
create table if not exists public.subs (id bigint default nextval('subs_id_seq'::regclass) not null, user_phone text not null, tariff text not null, ads_limit integer not null, days integer not null, price integer default 0 not null, status text default 'active'::text not null, starts_at timestamp with time zone default now() not null, expires_at timestamp with time zone not null, payment_id bigint, created_at timestamp with time zone default now() not null);
alter table public.subs enable row level security;
alter sequence public.subs_id_seq owned by public.subs.id;
create table if not exists public.chat_threads (id uuid default gen_random_uuid() not null, kind text not null, user_phone text, seller_phone text, ad_id bigint, ad_title text, buyer_token text, buyer_name text, created_at timestamp with time zone default now() not null);
alter table public.chat_threads enable row level security;
create table if not exists public.chat_msgs (id bigint default nextval('chat_msgs_id_seq'::regclass) not null, thread_id uuid not null, sender text not null, sender_name text, body text not null, created_at timestamp with time zone default now() not null);
alter table public.chat_msgs enable row level security;
alter sequence public.chat_msgs_id_seq owned by public.chat_msgs.id;
create table if not exists public.cfg (id integer default 1 not null, admin_phone text default ''::text not null, kaspi text default ''::text not null, prices integer[] default '{1500,3000,9000,80000}'::integer[] not null, prices_regular integer[] default '{500,1200,2500,4000}'::integer[] not null, last_sync timestamp with time zone);
alter table public.cfg enable row level security;
do $q$ begin if not exists (select 1 from pg_constraint where conname = 'act_requests_pkey' and conrelid = 'public.act_requests'::regclass) then alter table public.act_requests add constraint act_requests_pkey PRIMARY KEY (id); end if; end $q$;
do $q$ begin if not exists (select 1 from pg_constraint where conname = 'act_requests_status_check' and conrelid = 'public.act_requests'::regclass) then alter table public.act_requests add constraint act_requests_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'ok'::text]))); end if; end $q$;
do $q$ begin if not exists (select 1 from pg_constraint where conname = 'ads_pkey' and conrelid = 'public.ads'::regclass) then alter table public.ads add constraint ads_pkey PRIMARY KEY (id); end if; end $q$;
do $q$ begin if not exists (select 1 from pg_constraint where conname = 'ads_status_check' and conrelid = 'public.ads'::regclass) then alter table public.ads add constraint ads_status_check CHECK ((status = ANY (ARRAY['draft'::text, 'on'::text, 'off'::text]))); end if; end $q$;
do $q$ begin if not exists (select 1 from pg_constraint where conname = 'attempts_pkey' and conrelid = 'public.attempts'::regclass) then alter table public.attempts add constraint attempts_pkey PRIMARY KEY (key); end if; end $q$;
do $q$ begin if not exists (select 1 from pg_constraint where conname = 'audit_log_pkey' and conrelid = 'public.audit_log'::regclass) then alter table public.audit_log add constraint audit_log_pkey PRIMARY KEY (id); end if; end $q$;
do $q$ begin if not exists (select 1 from pg_constraint where conname = 'cfg_id_check' and conrelid = 'public.cfg'::regclass) then alter table public.cfg add constraint cfg_id_check CHECK ((id = 1)); end if; end $q$;
do $q$ begin if not exists (select 1 from pg_constraint where conname = 'cfg_pkey' and conrelid = 'public.cfg'::regclass) then alter table public.cfg add constraint cfg_pkey PRIMARY KEY (id); end if; end $q$;
do $q$ begin if not exists (select 1 from pg_constraint where conname = 'chat_msgs_body_check' and conrelid = 'public.chat_msgs'::regclass) then alter table public.chat_msgs add constraint chat_msgs_body_check CHECK (((length(body) >= 1) AND (length(body) <= 2000))); end if; end $q$;
do $q$ begin if not exists (select 1 from pg_constraint where conname = 'chat_msgs_pkey' and conrelid = 'public.chat_msgs'::regclass) then alter table public.chat_msgs add constraint chat_msgs_pkey PRIMARY KEY (id); end if; end $q$;
do $q$ begin if not exists (select 1 from pg_constraint where conname = 'chat_msgs_sender_check' and conrelid = 'public.chat_msgs'::regclass) then alter table public.chat_msgs add constraint chat_msgs_sender_check CHECK ((sender = ANY (ARRAY['admin'::text, 'dev'::text, 'user'::text, 'buyer'::text]))); end if; end $q$;
do $q$ begin if not exists (select 1 from pg_constraint where conname = 'chat_threads_kind_check' and conrelid = 'public.chat_threads'::regclass) then alter table public.chat_threads add constraint chat_threads_kind_check CHECK ((kind = ANY (ARRAY['admin_user'::text, 'dev_admin'::text, 'buyer_seller'::text]))); end if; end $q$;
do $q$ begin if not exists (select 1 from pg_constraint where conname = 'chat_threads_pkey' and conrelid = 'public.chat_threads'::regclass) then alter table public.chat_threads add constraint chat_threads_pkey PRIMARY KEY (id); end if; end $q$;
do $q$ begin if not exists (select 1 from pg_constraint where conname = 'payments_kind_check' and conrelid = 'public.payments'::regclass) then alter table public.payments add constraint payments_kind_check CHECK ((kind = ANY (ARRAY['new'::text, 'upgrade'::text, 'queue'::text]))); end if; end $q$;
do $q$ begin if not exists (select 1 from pg_constraint where conname = 'payments_pkey' and conrelid = 'public.payments'::regclass) then alter table public.payments add constraint payments_pkey PRIMARY KEY (id); end if; end $q$;
do $q$ begin if not exists (select 1 from pg_constraint where conname = 'payments_status_check' and conrelid = 'public.payments'::regclass) then alter table public.payments add constraint payments_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'ok'::text]))); end if; end $q$;
do $q$ begin if not exists (select 1 from pg_constraint where conname = 'sessions_pkey' and conrelid = 'public.sessions'::regclass) then alter table public.sessions add constraint sessions_pkey PRIMARY KEY (token); end if; end $q$;
do $q$ begin if not exists (select 1 from pg_constraint where conname = 'sessions_role_check' and conrelid = 'public.sessions'::regclass) then alter table public.sessions add constraint sessions_role_check CHECK ((role = ANY (ARRAY['user'::text, 'admin'::text, 'dev'::text]))); end if; end $q$;
do $q$ begin if not exists (select 1 from pg_constraint where conname = 'staff_pkey' and conrelid = 'public.staff'::regclass) then alter table public.staff add constraint staff_pkey PRIMARY KEY (phone); end if; end $q$;
do $q$ begin if not exists (select 1 from pg_constraint where conname = 'staff_role_check' and conrelid = 'public.staff'::regclass) then alter table public.staff add constraint staff_role_check CHECK ((role = ANY (ARRAY['dev'::text, 'admin'::text]))); end if; end $q$;
do $q$ begin if not exists (select 1 from pg_constraint where conname = 'subs_pkey' and conrelid = 'public.subs'::regclass) then alter table public.subs add constraint subs_pkey PRIMARY KEY (id); end if; end $q$;
do $q$ begin if not exists (select 1 from pg_constraint where conname = 'subs_status_check' and conrelid = 'public.subs'::regclass) then alter table public.subs add constraint subs_status_check CHECK ((status = ANY (ARRAY['active'::text, 'queued'::text, 'ended'::text]))); end if; end $q$;
do $q$ begin if not exists (select 1 from pg_constraint where conname = 'users_phone_key' and conrelid = 'public.users'::regclass) then alter table public.users add constraint users_phone_key UNIQUE (phone); end if; end $q$;
do $q$ begin if not exists (select 1 from pg_constraint where conname = 'users_pkey' and conrelid = 'public.users'::regclass) then alter table public.users add constraint users_pkey PRIMARY KEY (id); end if; end $q$;
do $q$ begin if not exists (select 1 from pg_constraint where conname = 'chat_msgs_thread_id_fkey' and conrelid = 'public.chat_msgs'::regclass) then alter table public.chat_msgs add constraint chat_msgs_thread_id_fkey FOREIGN KEY (thread_id) REFERENCES public.chat_threads(id) ON DELETE CASCADE; end if; end $q$;
do $q$ begin if not exists (select 1 from pg_constraint where conname = 'chat_threads_ad_id_fkey' and conrelid = 'public.chat_threads'::regclass) then alter table public.chat_threads add constraint chat_threads_ad_id_fkey FOREIGN KEY (ad_id) REFERENCES public.ads(id) ON DELETE SET NULL; end if; end $q$;
do $q$ begin if not exists (select 1 from pg_constraint where conname = 'payments_ad_id_fkey' and conrelid = 'public.payments'::regclass) then alter table public.payments add constraint payments_ad_id_fkey FOREIGN KEY (ad_id) REFERENCES public.ads(id) ON DELETE SET NULL; end if; end $q$;
do $q$ begin if not exists (select 1 from pg_constraint where conname = 'subs_payment_id_fkey' and conrelid = 'public.subs'::regclass) then alter table public.subs add constraint subs_payment_id_fkey FOREIGN KEY (payment_id) REFERENCES public.payments(id) ON DELETE SET NULL; end if; end $q$;
CREATE INDEX if not exists sessions_expires_at_idx ON public.sessions USING btree (expires_at);
CREATE INDEX if not exists act_requests_phone_created_at_idx ON public.act_requests USING btree (phone, created_at);
CREATE UNIQUE INDEX if not exists audit_log_t_msg ON public.audit_log USING btree (t, msg);
CREATE INDEX if not exists audit_log_t_idx ON public.audit_log USING btree (t DESC);
CREATE UNIQUE INDEX if not exists chat_admin_user_uq ON public.chat_threads USING btree (user_phone) WHERE (kind = 'admin_user'::text);
CREATE UNIQUE INDEX if not exists chat_dev_admin_uq ON public.chat_threads USING btree (kind) WHERE (kind = 'dev_admin'::text);
CREATE UNIQUE INDEX if not exists chat_buyer_uq ON public.chat_threads USING btree (ad_id, buyer_token) WHERE (kind = 'buyer_seller'::text);
CREATE INDEX if not exists chat_msgs_thread_id_idx ON public.chat_msgs USING btree (thread_id, id);
CREATE INDEX if not exists ads_status_expires_at_idx ON public.ads USING btree (status, expires_at);
CREATE INDEX if not exists ads_owner_phone_idx ON public.ads USING btree (owner_phone);
CREATE INDEX if not exists payments_user_phone_idx ON public.payments USING btree (user_phone);
CREATE INDEX if not exists subs_user_status_idx ON public.subs USING btree (user_phone, status);
CREATE OR REPLACE FUNCTION app.after_ad_change(ph text)
 RETURNS void
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select app.sub_sync(ph) $function$
;

CREATE OR REPLACE FUNCTION app.att_check(k text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare a public.attempts;
begin
  select * into a from public.attempts where key = k;
  if found and a.locked_until > now() then
    raise exception 'Слишком много попыток. Повторите через 10 минут';
  end if;
end $function$
;

CREATE OR REPLACE FUNCTION app.att_fail(k text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare a public.attempts;
begin
  insert into public.attempts(key, n) values (k, 0) on conflict do nothing;
  update public.attempts set n = case when locked_until <= now() then 1 else n + 1 end where key = k returning * into a;
  if a.n >= 5 then
    update public.attempts set n = 0, locked_until = now() + interval '10 minutes' where key = k;
  end if;
end $function$
;

CREATE OR REPLACE FUNCTION app.att_ok(k text)
 RETURNS void
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  delete from public.attempts where key = k $function$
;

CREATE OR REPLACE FUNCTION app.chat_can(s sessions, t chat_threads)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select case s.role
    when 'admin' then t.kind in ('admin_user','dev_admin')
    when 'dev'   then t.kind = 'dev_admin'
    when 'user'  then (t.kind = 'admin_user' and t.user_phone = s.phone)
                   or (t.kind = 'buyer_seller' and t.seller_phone = s.phone)
    else false end $function$
;

CREATE OR REPLACE FUNCTION app.clean_i18n(j jsonb)
 RETURNS jsonb
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO 'public'
AS $function$
  select case when j is null or jsonb_typeof(j) <> 'object' then null
    else (select jsonb_object_agg(key, left(value, 2000)) from jsonb_each_text(j) where key in ('ru','kk','en')) end $function$
;

CREATE OR REPLACE FUNCTION app.d(x timestamp with time zone)
 RETURNS text
 LANGUAGE sql
 STABLE
 SET search_path TO 'public'
AS $function$
  select to_char(x at time zone 'Asia/Almaty', 'DD.MM.YYYY') $function$
;

CREATE OR REPLACE FUNCTION app.log(m text)
 RETURNS void
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  insert into public.audit_log(msg) values (left(m, 2000)) on conflict do nothing $function$
;

CREATE OR REPLACE FUNCTION app.pay_apply(pid bigint, actor text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare p public.payments; ti jsonb; act public.subs; sid bigint; paid int; d int; lim int; sb public.subs;
begin
  select * into p from public.payments where id = pid for update;
  ti := app.tinfo(p.tariff); d := (ti->>'days')::int; lim := (ti->>'ads')::int; paid := p.sum;
  perform app.sub_sync(p.user_phone);
  select * into act from public.subs where user_phone = p.user_phone and status = 'active' and expires_at > now() order by id desc limit 1;
  update public.payments set status = 'ok', paid_at = now() where id = p.id;
  if p.kind = 'upgrade' and act.id is not null and act.id = p.base_sub then
    paid := p.sum + act.price;
    update public.subs set status = 'ended', expires_at = now() where id = act.id;
    insert into public.subs(user_phone, tariff, ads_limit, days, price, status, starts_at, expires_at, payment_id)
      values (p.user_phone, ti->>'id', lim, d, paid, 'active', now(), now() + make_interval(days => d), p.id) returning id into sid;
  elsif act.id is null then
    insert into public.subs(user_phone, tariff, ads_limit, days, price, status, starts_at, expires_at, payment_id)
      values (p.user_phone, ti->>'id', lim, d, paid, 'active', now(), now() + make_interval(days => d), p.id) returning id into sid;
  else
    insert into public.subs(user_phone, tariff, ads_limit, days, price, status, starts_at, expires_at, payment_id)
      values (p.user_phone, ti->>'id', lim, d, paid, 'queued', now(), now() + make_interval(days => d), p.id) returning id into sid;
  end if;
  perform app.sub_rechain(p.user_phone);
  perform app.sub_sync(p.user_phone);
  select * into sb from public.subs where id = sid;
  if sb.status = 'active' then
    perform app.sys_msg(p.user_phone, 'Оплата подтверждена. Тариф «' || (ti->>'n') || '» включён с ' || app.d(sb.starts_at) || ' по ' || app.d(sb.expires_at)
      || '. Можно разместить объявлений: ' || lim || '.');
  else
    perform app.sys_msg(p.user_phone, 'Оплата подтверждена. Тариф «' || (ti->>'n') || '» подключится после окончания текущего: с ' || app.d(sb.starts_at) || ' по ' || app.d(sb.expires_at) || '.');
  end if;
  perform app.log('Оплата №' || p.id || ' подтверждена (' || actor || '): ' || (ti->>'id') || ', ' || p.sum || ' ₸, +' || p.user_phone);
end $function$
;

CREATE OR REPLACE FUNCTION app.pay_msg(pl jsonb)
 RETURNS text
 LANGUAGE sql
 STABLE
 SET search_path TO 'public'
AS $function$
  select case pl->>'kind'
    when 'upgrade' then 'Переход с тарифа «' || (pl->>'old_n') || '» на тариф «' || (pl->>'n') || '». Чтобы не переплачивать, оплатите только разницу: '
      || (pl->>'price') || ' ₸ минус ' || (pl->>'old_price') || ' ₸ = ' || (pl->>'sum') || ' ₸. После подтверждения оплаты новый тариф включится сразу на '
      || (pl->>'days') || ' дн. и заменит текущий. Объявлений по новому тарифу: ' || (pl->>'ads') || '.'
    when 'queue' then 'У вас уже действует тариф «' || (pl->>'old_n') || '» до ' || app.d((pl->>'old_end')::timestamptz) || '. Новый тариф «' || (pl->>'n')
      || '» подключится только после окончания текущего: с ' || app.d((pl->>'start_at')::timestamptz) || ' по ' || app.d((pl->>'end_at')::timestamptz)
      || '. К оплате: ' || (pl->>'sum') || ' ₸. Объявлений по новому тарифу: ' || (pl->>'ads') || '.'
    else null end $function$
;

CREATE OR REPLACE FUNCTION app.pay_plan(ph text, t text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare ti jsonb := app.tinfo(t); act public.subs; price int; sm int; kind text; stq timestamptz; endq timestamptz; dd int; first boolean;
begin
  if ti is null then raise exception 'Неизвестный тариф'; end if;
  price := (ti->>'p')::int; dd := (ti->>'days')::int;
  perform app.sub_sync(ph);
  select * into act from public.subs where user_phone = ph and status = 'active' and expires_at > now() order by id desc limit 1;
  if act.id is null then
    kind := 'new'; sm := price; stq := now(); endq := now() + make_interval(days => dd);
    first := not exists (select 1 from public.subs where user_phone = ph) and not exists (select 1 from public.payments where user_phone = ph);
    if (ti->>'id') = 'lite' and first then sm := 0; end if;
  elsif (ti->>'tier')::int > (app.tinfo(act.tariff)->>'tier')::int then
    kind := 'upgrade'; sm := greatest(price - act.price, 0); stq := now(); endq := now() + make_interval(days => dd);
  else
    kind := 'queue'; sm := price;
    select coalesce(max(expires_at), act.expires_at) into stq from public.subs where user_phone = ph and status in ('active','queued');
    endq := stq + make_interval(days => dd);
  end if;
  return jsonb_build_object('id', ti->>'id', 'n', ti->>'n', 'days', dd, 'ads', (ti->>'ads')::int, 'price', price, 'sum', sm,
    'kind', kind, 'free', (sm = 0), 'base_sub', act.id, 'start_at', stq, 'end_at', endq,
    'old_n', case when act.id is not null then app.tinfo(act.tariff)->>'n' end, 'old_price', act.price, 'old_end', act.expires_at);
end $function$
;

CREATE OR REPLACE FUNCTION app.ph(t text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO 'public'
AS $function$
  select regexp_replace(coalesce(t,''), '\D', '', 'g') $function$
;

CREATE OR REPLACE FUNCTION app.sess(p_token text, p_roles text[] DEFAULT NULL::text[])
 RETURNS sessions
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare s public.sessions;
begin
  select * into s from public.sessions where token = p_token and expires_at > now();
  if not found then raise exception 'Сессия истекла. Войдите снова'; end if;
  if p_roles is not null and not (s.role = any(p_roles)) then raise exception 'Нет доступа'; end if;
  return s;
end $function$
;

CREATE OR REPLACE FUNCTION app.staff_data()
 RETURNS jsonb
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select jsonb_build_object(
    'reqs', coalesce((select jsonb_agg(jsonb_build_object('id', r.id, 'name', r.name, 'phone', r.phone, 'status', r.status,
        'created_at', r.created_at, 'ok_at', r.ok_at) order by r.created_at desc)
      from (select * from public.act_requests order by created_at desc limit 300) r), '[]'::jsonb),
    'pays', coalesce((select jsonb_agg(jsonb_build_object('id', p.id, 'user_name', p.user_name, 'user_phone', p.user_phone,
        'tariff', p.tariff, 'sum', p.sum, 'created_at', p.created_at, 'status', p.status, 'ad_id', p.ad_id, 'ad_title', p.ad_title, 'kind', p.kind) order by p.id desc)
      from (select * from public.payments order by id desc limit 300) p), '[]'::jsonb),
    'subs', coalesce((select jsonb_agg(jsonb_build_object('id', b.id, 'user_phone', b.user_phone, 'user_name', u.name, 'tariff', b.tariff,
        'n', app.tinfo(b.tariff)->>'n', 'ads_limit', b.ads_limit, 'status', b.status, 'starts_at', b.starts_at, 'expires_at', b.expires_at,
        'price', b.price, 'payment_id', b.payment_id,
        'used', (select count(*) from public.ads a where a.owner_phone = b.user_phone and a.status = 'on' and a.expires_at > now() and a.tariff = b.tariff)) order by b.id desc)
      from (select * from public.subs where status in ('active','queued') or expires_at > now() - interval '30 days' order by id desc limit 500) b
      left join public.users u on u.phone = b.user_phone), '[]'::jsonb),
    'users', coalesce((select jsonb_agg(jsonb_build_object('name', u.name, 'phone', u.phone) order by u.name) from public.users u), '[]'::jsonb),
    'ads', coalesce((select jsonb_agg(jsonb_build_object('id', a.id, 'title', a.title, 'price', a.price, 'category', a.category,
        'owner_name', a.owner_name, 'owner_phone', a.owner_phone, 'tariff', a.tariff, 'status', a.status,
        'expires_at', a.expires_at, 'photo_path', a.photo_path, 'photos', a.photos, 'title_i18n', a.title_i18n, 'created_at', a.created_at) order by a.id desc)
      from (select * from public.ads order by id desc limit 500) a), '[]'::jsonb)) $function$
;

CREATE OR REPLACE FUNCTION app.sub_rechain(ph text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare r record; prev timestamptz;
begin
  select max(expires_at) into prev from public.subs where user_phone = ph and status = 'active';
  if prev is null or prev < now() then prev := now(); end if;
  for r in select * from public.subs where user_phone = ph and status = 'queued' order by id loop
    update public.subs set starts_at = prev, expires_at = prev + make_interval(days => r.days)
     where id = r.id returning expires_at into prev;
  end loop;
end $function$
;

CREATE OR REPLACE FUNCTION app.sub_sync(ph text DEFAULT NULL::text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare lp record; q public.subs;
begin
  update public.subs set status = 'ended' where status = 'active' and expires_at <= now() and (ph is null or user_phone = ph);
  for lp in select distinct s.user_phone from public.subs s
            where s.status = 'queued' and (ph is null or s.user_phone = ph)
              and not exists (select 1 from public.subs a where a.user_phone = s.user_phone and a.status = 'active') loop
    select * into q from public.subs where user_phone = lp.user_phone and status = 'queued' order by id limit 1;
    if q.starts_at > now() then
      update public.subs set status = 'active', starts_at = now(), expires_at = now() + make_interval(days => q.days) where id = q.id;
    else
      update public.subs set status = 'active' where id = q.id;
    end if;
    perform app.sub_rechain(lp.user_phone);
  end loop;

  with act as (
    select distinct on (user_phone) user_phone, tariff, ads_limit, expires_at from public.subs
     where status = 'active' and expires_at > now() and (ph is null or user_phone = ph) order by user_phone, id desc),
  ranked as (
    select a.id, ac.tariff, ac.ads_limit, ac.expires_at,
           row_number() over (partition by a.owner_phone order by case when a.status = 'on' and a.expires_at > now() then 0 else 1 end, a.id) rn
      from public.ads a join act ac on ac.user_phone = a.owner_phone
     where a.status in ('on','draft') and (a.tariff is null or a.tariff not in ('3d','7d','30d','365d')))
  update public.ads x set status = 'on', tariff = rk.tariff, expires_at = rk.expires_at
    from ranked rk
   where x.id = rk.id and rk.rn <= rk.ads_limit
     and (x.status <> 'on' or x.tariff is distinct from rk.tariff or x.expires_at is distinct from rk.expires_at);

  with act as (
    select distinct on (user_phone) user_phone, ads_limit from public.subs
     where status = 'active' and expires_at > now() and (ph is null or user_phone = ph) order by user_phone, id desc),
  ranked as (
    select a.id, ac.ads_limit,
           row_number() over (partition by a.owner_phone order by case when a.status = 'on' and a.expires_at > now() then 0 else 1 end, a.id) rn
      from public.ads a join act ac on ac.user_phone = a.owner_phone
     where a.status in ('on','draft') and (a.tariff is null or a.tariff not in ('3d','7d','30d','365d')))
  update public.ads x set status = 'draft', tariff = null, expires_at = null
    from ranked rk where x.id = rk.id and rk.rn > rk.ads_limit and x.status = 'on';

  update public.ads x set status = 'draft', tariff = null, expires_at = null
   where x.status = 'on' and x.expires_at <= now() and (x.tariff is null or x.tariff not in ('3d','7d','30d','365d'))
     and (ph is null or x.owner_phone = ph)
     and not exists (select 1 from public.subs s where s.user_phone = x.owner_phone and s.status = 'active' and s.expires_at > now());
end $function$
;

CREATE OR REPLACE FUNCTION app.sys_msg(ph text, body text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare tid uuid; b text := left(body, 2000);
begin
  select id into tid from public.chat_threads where kind = 'admin_user' and user_phone = ph;
  if tid is null then
    insert into public.chat_threads(kind, user_phone) values ('admin_user', ph) on conflict do nothing returning id into tid;
    if tid is null then select id into tid from public.chat_threads where kind = 'admin_user' and user_phone = ph; end if;
  end if;
  if exists (select 1 from public.chat_msgs m where m.thread_id = tid and m.sender_name = 'Система' and m.body = b
               and m.created_at > now() - interval '10 minutes') then
    return;
  end if;
  insert into public.chat_msgs(thread_id, sender, sender_name, body) values (tid, 'admin', 'Система', b);
end $function$
;

CREATE OR REPLACE FUNCTION app.tariff_days(t text)
 RETURNS integer
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO 'public'
AS $function$
  select case t when 'lite' then 3 when 'standard' then 7 when 'pro' then 30 when 'business' then 90
                when '3d' then 3 when '7d' then 7 when '30d' then 30 when '365d' then 365 end $function$
;

CREATE OR REPLACE FUNCTION app.tariff_price(t text)
 RETURNS integer
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select prices[case t when 'lite' then 1 when '3d' then 1 when 'standard' then 2 when '7d' then 2
                       when 'pro' then 3 when '30d' then 3 when 'business' then 4 when '365d' then 4 end]
  from public.cfg where id = 1 $function$
;

CREATE OR REPLACE FUNCTION app.tariffs()
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select jsonb_build_array(
    jsonb_build_object('id','lite','n','Lite','days',3,'ads',1,'tier',1,'p',c.prices[1],'reg',c.prices_regular[1],'note','Заменить попробовать','first_free',true),
    jsonb_build_object('id','standard','n','Standard','days',7,'ads',3,'tier',2,'p',c.prices[2],'reg',c.prices_regular[2],'note','Закрыть первую продажу'),
    jsonb_build_object('id','pro','n','Pro','days',30,'ads',7,'tier',3,'p',c.prices[3],'reg',c.prices_regular[3],'note','Хит продаж (дёшево и надолго)','top',1),
    jsonb_build_object('id','business','n','Бизнес','days',90,'ads',12,'tier',4,'p',c.prices[4],'reg',c.prices_regular[4],'note','Максимальная выгода на 3 мес.'))
  from public.cfg c where c.id = 1 $function$
;

CREATE OR REPLACE FUNCTION app.tinfo(t text)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select x from jsonb_array_elements(app.tariffs()) x
  where x->>'id' = case t when '3d' then 'lite' when '7d' then 'standard' when '30d' then 'pro' when '365d' then 'business' else t end $function$
;

CREATE OR REPLACE FUNCTION public.admin_confirm_payment(p_token text, p_id bigint)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare s public.sessions; p public.payments;
begin
  s := app.sess(p_token, array['admin','dev']);
  select * into p from public.payments where id = p_id and status = 'pending' for update;
  if not found then raise exception 'Заявка не найдена или уже подтверждена'; end if;
  perform app.pay_apply(p_id, s.role);
end $function$
;

CREATE OR REPLACE FUNCTION public.admin_data(p_token text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  perform app.sess(p_token, array['admin','dev']);
  return app.staff_data();
end $function$
;

CREATE OR REPLACE FUNCTION public.admin_issue_code(p_token text, p_req uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare s public.sessions; r public.act_requests; code text; ex timestamptz;
begin
  s := app.sess(p_token, array['admin','dev']);
  select * into r from public.act_requests where id = p_req;
  if not found then raise exception 'Запрос не найден'; end if;
  if r.status = 'ok' then raise exception 'Запрос уже подтверждён'; end if;
  code := lpad(((('x' || encode(extensions.gen_random_bytes(4), 'hex'))::bit(32)::bigint) % 1000000)::text, 6, '0');
  update public.act_requests
     set code_hash = extensions.crypt(code, extensions.gen_salt('bf')), code_exp = now() + interval '3 minutes'
   where id = p_req returning code_exp into ex;
  perform app.log('Выдан 2FA-код для +' || r.phone || ' (' || s.role || ')');
  return jsonb_build_object('code', code, 'exp', ex, 'phone', r.phone, 'name', r.name);
end $function$
;

CREATE OR REPLACE FUNCTION public.backup_data(p_token text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  perform app.sess(p_token, array['admin','dev']);
  return jsonb_build_object('exported_at', now(),
    'ads', coalesce((select jsonb_agg(jsonb_build_object('id', a.id, 'title', a.title, 'price', a.price, 'category', a.category,
        'descr', a.descr, 'owner_name', a.owner_name, 'owner_phone', a.owner_phone, 'tariff', a.tariff, 'status', a.status,
        'expires_at', a.expires_at, 'photo_path', a.photo_path, 'photos', a.photos, 'created_at', a.created_at) order by a.id) from public.ads a), '[]'::jsonb),
    'tariffs', coalesce((select jsonb_agg(jsonb_build_object('payment_id', p.id, 'user_name', p.user_name, 'user_phone', p.user_phone,
        'tariff', p.tariff, 'kind', p.kind, 'sum', p.sum, 'paid_at', p.paid_at, 'ad_id', p.ad_id, 'ad_title', coalesce(a.title, p.ad_title),
        'expires_at', a.expires_at) order by p.id)
      from public.payments p left join public.ads a on a.id = p.ad_id where p.status = 'ok'), '[]'::jsonb),
    'subs', coalesce((select jsonb_agg(jsonb_build_object('id', b.id, 'user_phone', b.user_phone, 'tariff', b.tariff, 'status', b.status,
        'ads_limit', b.ads_limit, 'price', b.price, 'starts_at', b.starts_at, 'expires_at', b.expires_at) order by b.id) from public.subs b), '[]'::jsonb));
end $function$
;

CREATE OR REPLACE FUNCTION public.buyer_messages(p_ad bigint, p_btoken text, p_after bigint DEFAULT 0)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare tid uuid;
begin
  if p_btoken is null or length(p_btoken) < 8 or length(p_btoken) > 64 then return '[]'::jsonb; end if;
  select id into tid from public.chat_threads
   where kind = 'buyer_seller' and ad_id = p_ad and buyer_token = p_btoken;
  if tid is null then return '[]'::jsonb; end if;
  return coalesce((
    select jsonb_agg(jsonb_build_object('id', m.id, 'sender', m.sender, 'sender_name', m.sender_name,
             'body', m.body, 'created_at', m.created_at) order by m.id)
    from (select * from public.chat_msgs where thread_id = tid and id > coalesce(p_after, 0)
          order by id limit 200) m), '[]'::jsonb);
end $function$
;

CREATE OR REPLACE FUNCTION public.buyer_send(p_ad bigint, p_btoken text, p_name text, p_body text)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare a public.ads; tid uuid; nm text := btrim(coalesce(p_name, '')); b text := btrim(coalesce(p_body, ''));
begin
  if p_btoken is null or length(p_btoken) < 8 or length(p_btoken) > 64 then raise exception 'Неверный токен покупателя'; end if;
  if length(nm) < 2 or length(nm) > 40 then raise exception 'Имя от 2 до 40 символов'; end if;
  if length(b) < 1 or length(b) > 2000 then raise exception 'Сообщение от 1 до 2000 символов'; end if;
  select * into a from public.ads where id = p_ad and status = 'on' and expires_at > now();
  if not found or a.owner_phone is null then raise exception 'Объявление недоступно'; end if;
  if (select count(*) from public.chat_msgs m join public.chat_threads t on t.id = m.thread_id
       where t.buyer_token = p_btoken and m.sender = 'buyer' and m.created_at > now() - interval '1 hour') >= 20 then
    raise exception 'Слишком много сообщений. Попробуйте позже';
  end if;
  select id into tid from public.chat_threads where kind = 'buyer_seller' and ad_id = p_ad and buyer_token = p_btoken;
  if tid is null then
    insert into public.chat_threads(kind, seller_phone, ad_id, ad_title, buyer_token, buyer_name)
      values ('buyer_seller', a.owner_phone, a.id, a.title, p_btoken, nm)
      on conflict do nothing returning id into tid;
    if tid is null then
      select id into tid from public.chat_threads where kind = 'buyer_seller' and ad_id = p_ad and buyer_token = p_btoken;
    end if;
  else
    update public.chat_threads set buyer_name = nm where id = tid;
  end if;
  insert into public.chat_msgs(thread_id, sender, sender_name, body) values (tid, 'buyer', nm, b);
  return true;
end $function$
;

CREATE OR REPLACE FUNCTION public.change_my_password(p_token text, p_new text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare s public.sessions;
begin
  s := app.sess(p_token, array['admin','dev']);
  if length(coalesce(p_new, '')) < 8 then raise exception 'Пароль: минимум 8 символов'; end if;
  update public.staff set pass_hash = extensions.crypt(p_new, extensions.gen_salt('bf')) where phone = s.phone;
  perform app.log('Смена пароля: ' || s.role || ' +' || s.phone);
end $function$
;

CREATE OR REPLACE FUNCTION public.chat_messages(p_token text, p_thread uuid, p_after bigint DEFAULT 0)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare s public.sessions; t public.chat_threads;
begin
  s := app.sess(p_token, array['user','admin','dev']);
  select * into t from public.chat_threads where id = p_thread;
  if not found or not app.chat_can(s, t) then raise exception 'Нет доступа'; end if;
  return coalesce((
    select jsonb_agg(jsonb_build_object('id', m.id, 'sender', m.sender, 'sender_name', m.sender_name,
             'body', m.body, 'created_at', m.created_at) order by m.id)
    from (select * from public.chat_msgs where thread_id = p_thread and id > coalesce(p_after, 0)
          order by id limit 200) m), '[]'::jsonb);
end $function$
;

CREATE OR REPLACE FUNCTION public.chat_send(p_token text, p_thread uuid, p_body text)
 RETURNS boolean
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare s public.sessions; t public.chat_threads; b text := btrim(coalesce(p_body, ''));
begin
  s := app.sess(p_token, array['user','admin','dev']);
  select * into t from public.chat_threads where id = p_thread;
  if not found or not app.chat_can(s, t) then raise exception 'Нет доступа'; end if;
  if length(b) < 1 or length(b) > 2000 then raise exception 'Сообщение от 1 до 2000 символов'; end if;
  if (select count(*) from public.chat_msgs where thread_id = p_thread and sender = s.role
        and created_at > now() - interval '1 minute') >= 20 then
    raise exception 'Слишком много сообщений. Подождите минуту';
  end if;
  insert into public.chat_msgs(thread_id, sender, sender_name, body)
    values (p_thread, s.role, s.name, b);
  return true;
end $function$
;

CREATE OR REPLACE FUNCTION public.chat_start(p_token text, p_phone text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare s public.sessions; ph text := app.ph(p_phone); u public.users; tid uuid;
begin
  s := app.sess(p_token, array['admin']);
  select * into u from public.users where phone = ph;
  if not found then raise exception 'Клиент не найден'; end if;
  select id into tid from public.chat_threads where kind = 'admin_user' and user_phone = ph;
  if tid is null then
    insert into public.chat_threads(kind, user_phone) values ('admin_user', ph)
      on conflict do nothing returning id into tid;
    if tid is null then
      select id into tid from public.chat_threads where kind = 'admin_user' and user_phone = ph;
    end if;
  end if;
  return tid;
end $function$
;

CREATE OR REPLACE FUNCTION public.chat_threads(p_token text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare s public.sessions;
begin
  s := app.sess(p_token, array['user','admin','dev']);
  if s.role in ('admin','dev') then
    insert into public.chat_threads(kind)
      select 'dev_admin' where not exists (select 1 from public.chat_threads where kind = 'dev_admin')
      on conflict do nothing;
  end if;
  return coalesce((
    select jsonb_agg(jsonb_build_object('id', x.id, 'kind', x.kind, 'title', x.title,
             'last_body', x.last_body, 'last_at', x.last_at, 'last_id', x.last_id, 'last_sender', x.last_sender) order by x.last_at desc)
    from (
      select t.id, t.kind,
        case
          when t.kind = 'dev_admin' then case when s.role = 'dev' then 'Администратор' else 'Разработчик' end
          when t.kind = 'admin_user' then case when s.role = 'user' then 'Администратор'
                                               else coalesce(u.name, 'Клиент') || ' +' || t.user_phone end
          else coalesce(nullif(t.buyer_name, ''), 'Покупатель') || ' · ' || coalesce(t.ad_title, '')
        end as title,
        lm.body as last_body, lm.id as last_id, lm.sender as last_sender,
        coalesce(lm.created_at, t.created_at) as last_at
      from public.chat_threads t
      left join public.users u on u.phone = t.user_phone
      left join lateral (select m.id, m.sender, left(m.body, 120) as body, m.created_at
                         from public.chat_msgs m where m.thread_id = t.id order by m.id desc limit 1) lm on true
      where app.chat_can(s, t)
    ) x), '[]'::jsonb);
end $function$
;

CREATE OR REPLACE FUNCTION public.create_ad(p_token text, p_title text, p_price numeric DEFAULT 0, p_cat text DEFAULT 'Другое'::text, p_descr text DEFAULT ''::text, p_photo text DEFAULT NULL::text, p_title_i18n jsonb DEFAULT NULL::jsonb, p_descr_i18n jsonb DEFAULT NULL::jsonb, p_photos text[] DEFAULT NULL::text[])
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare s public.sessions; t text := btrim(coalesce(p_title, '')); cat text := p_cat; aid bigint; ph text[]; x text;
begin
  s := app.sess(p_token, array['user']);
  if length(t) < 3 or length(t) > 120 then raise exception 'Заголовок: от 3 до 120 символов'; end if;
  if cat is null or cat not in ('Недвижимость','Авто','Электроника','Услуги','Работа','Другое') then cat := 'Другое'; end if;
  ph := coalesce(p_photos, case when p_photo is not null then array[p_photo] else '{}'::text[] end);
  if cardinality(ph) > 3 then raise exception 'Не больше 3 фото'; end if;
  foreach x in array ph loop
    if x is null or x !~ '^[0-9a-f-]{36}\.(webp|jpg)$' then raise exception 'Недопустимое имя фото'; end if;
  end loop;
  if (select count(*) from public.ads where owner_phone = s.phone and status = 'draft') >= 20 then
    raise exception 'Слишком много неоплаченных объявлений. Выберите тариф или удалите часть';
  end if;
  insert into public.ads(owner_phone, owner_name, title, price, category, descr, photo_path, photos, title_i18n, descr_i18n)
  values (s.phone, s.name, t, greatest(0, least(coalesce(p_price, 0), 2000000000))::int, cat, left(coalesce(p_descr, ''), 2000),
          ph[1], ph, app.clean_i18n(p_title_i18n), app.clean_i18n(p_descr_i18n)) returning id into aid;
  perform app.log('Создано объявление №' || aid || ' «' || t || '» (+' || s.phone || ')');
  perform app.sub_sync(s.phone);
  return aid;
end $function$
;

CREATE OR REPLACE FUNCTION public.create_payment(p_token text, p_tariff text, p_ad bigint DEFAULT NULL::bigint)
 RETURNS bigint
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare s public.sessions; pl jsonb; pid bigint; msg text;
begin
  s := app.sess(p_token, array['user']);
  pl := app.pay_plan(s.phone, p_tariff);
  select id into pid from public.payments where user_phone = s.phone and status = 'pending' limit 1;
  if pid is not null then
    update public.payments set tariff = pl->>'id', sum = (pl->>'sum')::int, kind = pl->>'kind', base_sub = (pl->>'base_sub')::bigint,
           ad_id = null, ad_title = null, created_at = now() where id = pid;
  else
    insert into public.payments(user_phone, user_name, tariff, sum, kind, base_sub)
      values (s.phone, s.name, pl->>'id', (pl->>'sum')::int, pl->>'kind', (pl->>'base_sub')::bigint) returning id into pid;
  end if;
  perform app.log('Заявка на тариф №' || pid || ': ' || (pl->>'id') || ' (' || (pl->>'kind') || '), ' || (pl->>'sum') || ' ₸ (+' || s.phone || ')');
  msg := app.pay_msg(pl);
  if msg is not null then perform app.sys_msg(s.phone, msg); end if;
  if (pl->>'sum')::int = 0 then perform app.pay_apply(pid, 'system'); end if;
  return pid;
end $function$
;

CREATE OR REPLACE FUNCTION public.delete_ad(p_token text, p_id bigint)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare s public.sessions; a public.ads;
begin
  s := app.sess(p_token, array['user','admin','dev']);
  select * into a from public.ads where id = p_id;
  if not found then raise exception 'Объявление не найдено'; end if;
  if s.role = 'user' and a.owner_phone <> s.phone then raise exception 'Нет доступа'; end if;
  delete from public.ads where id = p_id;
  perform app.log('Удалено объявление №' || a.id || ' «' || a.title || '» (' || s.role || ' +' || s.phone || ')');
  perform app.sub_sync(a.owner_phone);
end $function$
;

CREATE OR REPLACE FUNCTION public.dev_data(p_token text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  perform app.sess(p_token, array['dev']);
  return app.staff_data() || jsonb_build_object(
    'stats', jsonb_build_object('ads', (select count(*) from public.ads), 'users', (select count(*) from public.users),
                                'paid', coalesce((select sum(sum) from public.payments where status = 'ok'), 0)),
    'adminPh', (select admin_phone from public.cfg where id = 1),
    'adminHasPass', exists (select 1 from public.staff where role = 'admin' and pass_hash is not null));
end $function$
;

CREATE OR REPLACE FUNCTION public.dev_set_cfg(p_token text, p_admin_phone text, p_kaspi text, p_prices integer[], p_regular integer[] DEFAULT NULL::integer[])
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare s public.sessions; ph text := app.ph(p_admin_phone); oldp text;
begin
  s := app.sess(p_token, array['dev']);
  if ph <> '' and length(ph) <> 11 then raise exception 'Номер администратора: 11 цифр (77XXXXXXXXX)'; end if;
  if ph <> '' and exists (select 1 from public.staff where phone = ph and role = 'dev') then
    raise exception 'Этот номер уже занят разработчиком';
  end if;
  if p_prices is null or array_length(p_prices, 1) <> 4 or exists (select 1 from unnest(p_prices) x where x <= 0 or x > 100000000) then
    raise exception 'Нужно 4 цены больше нуля';
  end if;
  if p_regular is not null and (array_length(p_regular, 1) <> 4 or exists (select 1 from unnest(p_regular) x where x <= 0 or x > 100000000)) then
    raise exception 'Нужно 4 обычные цены больше нуля';
  end if;
  select phone into oldp from public.staff where role = 'admin' limit 1;
  update public.cfg set admin_phone = ph, kaspi = left(btrim(coalesce(p_kaspi, '')), 40), prices = p_prices,
         prices_regular = coalesce(p_regular, prices_regular) where id = 1;
  if ph = '' then
    delete from public.sessions where role = 'admin';
    delete from public.staff where role = 'admin';
  elsif oldp is null then
    insert into public.staff(phone, role, name) values (ph, 'admin', 'Администратор');
  elsif oldp <> ph then
    update public.staff set phone = ph where role = 'admin';
    delete from public.sessions where role = 'admin';
  end if;
  perform app.log('Разработчик изменил настройки (админ: ' || coalesce(nullif(ph, ''), 'нет') || ')');
end $function$
;

CREATE OR REPLACE FUNCTION public.dev_set_password(p_token text, p_who text, p_new text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare s public.sessions;
begin
  s := app.sess(p_token, array['dev']);
  if length(coalesce(p_new, '')) < 8 then raise exception 'Пароль: минимум 8 символов'; end if;
  if p_who = 'dev' then
    update public.staff set pass_hash = extensions.crypt(p_new, extensions.gen_salt('bf')) where phone = s.phone and role = 'dev';
  elsif p_who = 'admin' then
    if not exists (select 1 from public.staff where role = 'admin') then
      raise exception 'Сначала укажите номер администратора';
    end if;
    update public.staff set pass_hash = extensions.crypt(p_new, extensions.gen_salt('bf')) where role = 'admin';
    delete from public.sessions where role = 'admin';
  else
    raise exception 'Неверный параметр';
  end if;
  perform app.log('Изменён пароль: ' || p_who);
end $function$
;

CREATE OR REPLACE FUNCTION public.export_chats(p_token text, p_thread uuid DEFAULT NULL::uuid, p_query text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare q text := nullif(btrim(coalesce(p_query, '')), '');
begin
  perform app.sess(p_token, array['admin','dev']);
  return coalesce((
    select jsonb_agg(jsonb_build_object('id', x.id, 'kind', x.kind, 'created_at', x.created_at,
             'user_phone', x.user_phone, 'user_name', x.user_name, 'ad_title', x.ad_title,
             'buyer_name', x.buyer_name,
             'messages', (select coalesce(jsonb_agg(jsonb_build_object('created_at', m.created_at, 'sender', m.sender,
                            'sender_name', m.sender_name, 'body', m.body) order by m.id), '[]'::jsonb)
                          from public.chat_msgs m where m.thread_id = x.id)) order by x.last_at desc)
    from (
      select t.id, t.kind, t.created_at, t.user_phone, u.name as user_name, t.ad_title, t.buyer_name,
             (select max(m.created_at) from public.chat_msgs m where m.thread_id = t.id) as last_at
      from public.chat_threads t left join public.users u on u.phone = t.user_phone
      where exists (select 1 from public.chat_msgs m where m.thread_id = t.id)
        and (p_thread is null or t.id = p_thread)
        and (q is null or u.name ilike '%' || q || '%' or t.user_phone ilike '%' || q || '%'
             or t.ad_title ilike '%' || q || '%' or t.buyer_name ilike '%' || q || '%'
             or exists (select 1 from public.chat_msgs m where m.thread_id = t.id and m.body ilike '%' || q || '%'))
      order by last_at desc limit 300
    ) x), '[]'::jsonb);
end $function$
;

CREATE OR REPLACE FUNCTION public.get_public()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare go boolean;
begin
  update public.cfg set last_sync = now() where id = 1 and (last_sync is null or last_sync < now() - interval '45 seconds') returning true into go;
  if go then perform app.sub_sync(); end if;
  return (select jsonb_build_object(
    'cfg', jsonb_build_object('adminPh', c.admin_phone, 'kaspi', c.kaspi, 'tariffs', app.tariffs()),
    'ads', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', a.id, 'title', a.title, 'price', a.price, 'category', a.category, 'descr', a.descr,
        'owner_name', a.owner_name, 'phone', a.owner_phone, 'tariff', a.tariff, 'expires_at', a.expires_at,
        'photo_path', a.photo_path, 'photos', a.photos, 'title_i18n', a.title_i18n, 'descr_i18n', a.descr_i18n) order by a.created_at desc)
      from public.ads a where a.status = 'on' and a.expires_at > now()), '[]'::jsonb))
    from public.cfg c where c.id = 1);
end $function$
;

CREATE OR REPLACE FUNCTION public.is_staff(p_phone text)
 RETURNS text
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select role from public.staff where phone = app.ph(p_phone) and pass_hash is not null $function$
;

CREATE OR REPLACE FUNCTION public.journal_clear(p_token text, p_before date DEFAULT NULL::date)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare n int;
begin
  perform app.sess(p_token, array['dev']);
  if p_before is null then delete from public.audit_log;
  else delete from public.audit_log where t < p_before::timestamptz; end if;
  get diagnostics n = row_count;
  perform app.log('Журнал очищен (' || case when p_before is null then 'весь' else 'до ' || p_before end || '): удалено ' || n);
  return n;
end $function$
;

CREATE OR REPLACE FUNCTION public.journal_export(p_token text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  perform app.sess(p_token, array['dev']);
  return jsonb_build_object('exported_at', now(),
    'events', coalesce((select jsonb_agg(jsonb_build_object('t', a.t, 'msg', a.msg) order by a.t) from public.audit_log a), '[]'::jsonb));
end $function$
;

CREATE OR REPLACE FUNCTION public.journal_import(p_token text, p_events jsonb)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare e jsonb; n int := 0; tt timestamptz; mm text;
begin
  perform app.sess(p_token, array['dev']);
  if p_events is null or jsonb_typeof(p_events) <> 'array' then raise exception 'Неверный формат копии'; end if;
  if jsonb_array_length(p_events) > 50000 then raise exception 'Слишком много записей'; end if;
  for e in select * from jsonb_array_elements(p_events) loop
    begin
      tt := (e->>'t')::timestamptz; mm := left(e->>'msg', 2000);
      if tt is null or mm is null or mm = '' then continue; end if;
      if not exists (select 1 from public.audit_log where t = tt and msg = mm) then
        insert into public.audit_log(t, msg) values (tt, mm); n := n + 1;
      end if;
    exception when others then continue;
    end;
  end loop;
  perform app.log('Журнал: восстановлено записей: ' || n);
  return n;
end $function$
;

CREATE OR REPLACE FUNCTION public.journal_search(p_token text, p_q text DEFAULT NULL::text, p_from date DEFAULT NULL::date, p_to date DEFAULT NULL::date, p_type text DEFAULT NULL::text, p_limit integer DEFAULT 300)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare q text := nullif(btrim(coalesce(p_q, '')), ''); lim int := least(greatest(coalesce(p_limit, 300), 1), 1000);
begin
  perform app.sess(p_token, array['dev']);
  return coalesce((
    select jsonb_agg(jsonb_build_object('t', r.t, 'type', r.type, 'who', r.who, 'text', r.text, 'extra', r.extra) order by r.t desc)
    from (
      select * from (
        select a.t, 'event'::text as type, null::text as who, a.msg as text, null::text as extra from public.audit_log a
        union all
        select d.created_at, 'ad', d.owner_name || ' +' || d.owner_phone, d.title,
               concat_ws(' · ', d.category, d.price || ' ₸', d.tariff, d.status) from public.ads d
        union all
        select m.created_at, 'message',
               coalesce(nullif(m.sender_name, ''), case m.sender when 'admin' then 'Администратор' when 'dev' then 'Разработчик' else m.sender end),
               m.body,
               case t.kind when 'admin_user' then 'Чат: администратор ⇄ клиент'
                           when 'dev_admin' then 'Чат: разработчик ⇄ администратор'
                           else 'Чат: покупатель ⇄ продавец · объявление: ' || coalesce(t.ad_title, '') end
        from public.chat_msgs m join public.chat_threads t on t.id = m.thread_id
      ) u
      where (p_type is null or p_type = '' or u.type = p_type)
        and (p_from is null or u.t >= p_from::timestamptz)
        and (p_to is null or u.t < (p_to + 1)::timestamptz)
        and (q is null or u.text ilike '%' || q || '%' or u.who ilike '%' || q || '%' or u.extra ilike '%' || q || '%')
      order by u.t desc limit lim
    ) r), '[]'::jsonb);
end $function$
;

CREATE OR REPLACE FUNCTION public.logout(p_token text)
 RETURNS void
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  delete from public.sessions where token = p_token $function$
;

CREATE OR REPLACE FUNCTION public.my_data(p_token text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare s public.sessions;
begin
  s := app.sess(p_token, array['user']);
  perform app.sub_sync(s.phone);
  return jsonb_build_object(
    'ads', coalesce((select jsonb_agg(jsonb_build_object('id', a.id, 'title', a.title, 'status', a.status, 'expires_at', a.expires_at,
        'tariff', a.tariff, 'category', a.category, 'price', a.price, 'photo_path', a.photo_path, 'photos', a.photos, 'title_i18n', a.title_i18n) order by a.id desc)
      from public.ads a where a.owner_phone = s.phone), '[]'::jsonb),
    'pays', coalesce((select jsonb_agg(jsonb_build_object('id', p.id, 'created_at', p.created_at, 'tariff', p.tariff, 'sum', p.sum, 'status', p.status, 'kind', p.kind) order by p.id desc)
      from public.payments p where p.user_phone = s.phone), '[]'::jsonb),
    'sub', (select jsonb_build_object('id', b.id, 'tariff', b.tariff, 'n', app.tinfo(b.tariff)->>'n', 'ads_limit', b.ads_limit, 'price', b.price,
              'starts_at', b.starts_at, 'expires_at', b.expires_at,
              'used', (select count(*) from public.ads a where a.owner_phone = s.phone and a.status = 'on' and a.expires_at > now() and a.tariff = b.tariff))
            from public.subs b where b.user_phone = s.phone and b.status = 'active' and b.expires_at > now() order by b.id desc limit 1),
    'queue', coalesce((select jsonb_agg(jsonb_build_object('id', q.id, 'tariff', q.tariff, 'n', app.tinfo(q.tariff)->>'n', 'ads_limit', q.ads_limit,
              'starts_at', q.starts_at, 'expires_at', q.expires_at) order by q.id) from public.subs q where q.user_phone = s.phone and q.status = 'queued'), '[]'::jsonb),
    'pend', (select jsonb_build_object('id', p.id, 'tariff', p.tariff, 'sum', p.sum, 'kind', p.kind) from public.payments p
              where p.user_phone = s.phone and p.status = 'pending' order by p.id desc limit 1));
end $function$
;

CREATE OR REPLACE FUNCTION public.req_delete(p_token text, p_scope text, p_id uuid DEFAULT NULL::uuid)
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare n int;
begin
  perform app.sess(p_token, array['admin','dev']);
  if p_scope = 'one' then delete from public.act_requests where id = p_id;
  elsif p_scope = 'pending' then delete from public.act_requests where status <> 'ok';
  elsif p_scope = 'done' then delete from public.act_requests where status = 'ok';
  else raise exception 'Неверный параметр';
  end if;
  get diagnostics n = row_count;
  return n;
end $function$
;

CREATE OR REPLACE FUNCTION public.request_activation(p_name text, p_phone text)
 RETURNS uuid
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare ph text := app.ph(p_phone); nm text := btrim(coalesce(p_name, '')); rid uuid;
begin
  if length(ph) <> 11 then raise exception 'Укажите номер в формате 77XXXXXXXXX'; end if;
  if length(nm) < 2 or length(nm) > 60 then raise exception 'Укажите имя (2–60 символов)'; end if;
  if (select count(*) from public.act_requests where phone = ph and created_at > now() - interval '1 hour') >= 5 then
    raise exception 'Слишком много запросов. Повторите позже';
  end if;
  insert into public.act_requests(name, phone) values (nm, ph) returning id into rid;
  perform app.log('Запрос активации: ' || nm || ' +' || ph);
  return rid;
end $function$
;

CREATE OR REPLACE FUNCTION public.staff_login(p_phone text, p_pass text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare ph text := app.ph(p_phone); k text; st public.staff; tk text;
begin
  k := 'staff:' || ph;
  perform app.att_check(k);
  select * into st from public.staff where phone = ph;
  if not found or st.pass_hash is null or extensions.crypt(coalesce(p_pass, ''), st.pass_hash) <> st.pass_hash then
    perform app.att_fail(k);
    return jsonb_build_object('error', 'Неверный номер или пароль');
  end if;
  perform app.att_ok(k);
  delete from public.sessions where expires_at < now();
  insert into public.sessions(role, phone, name) values (st.role, st.phone, st.name) returning token into tk;
  perform app.log('Вход: ' || st.role || ' +' || st.phone);
  return jsonb_build_object('role', st.role, 'token', tk, 'phone', st.phone, 'name', st.name);
end $function$
;

CREATE OR REPLACE FUNCTION public.tariff_quote(p_token text, p_tariff text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare s public.sessions; pl jsonb;
begin
  s := app.sess(p_token, array['user']);
  pl := app.pay_plan(s.phone, p_tariff);
  return pl || jsonb_build_object('warn', app.pay_msg(pl));
end $function$
;

CREATE OR REPLACE FUNCTION public.verify_code(p_req uuid, p_code text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare r public.act_requests; k text := 'code:' || p_req; tk text; nm text;
begin
  perform app.att_check(k);
  select * into r from public.act_requests where id = p_req and status = 'pending';
  if not found or r.code_hash is null then
    return jsonb_build_object('error', 'Код ещё не выдан. Подождите сообщение от администратора');
  end if;
  if r.code_exp < now() then
    return jsonb_build_object('error', 'Код истёк. Запросите новый у администратора');
  end if;
  if extensions.crypt(coalesce(p_code, ''), r.code_hash) <> r.code_hash then
    perform app.att_fail(k);
    return jsonb_build_object('error', 'Неверный код');
  end if;
  perform app.att_ok(k);
  delete from public.sessions where expires_at < now();
  insert into public.users(phone, name) values (r.phone, r.name)
    on conflict (phone) do update set name = excluded.name returning name into nm;
  update public.act_requests set status = 'ok', ok_at = now(), code_hash = null, code_exp = null where id = r.id;
  insert into public.sessions(role, phone, name) values ('user', r.phone, nm) returning token into tk;
  perform app.log('Вход клиента: ' || nm || ' +' || r.phone);
  return jsonb_build_object('token', tk, 'phone', r.phone, 'name', nm);
end $function$
;

revoke all on schema app from public, anon, authenticated;
revoke execute on all functions in schema public, app from public;
do $q$ declare f regprocedure; begin for f in select p.oid::regprocedure from pg_proc p where p.pronamespace = 'public'::regnamespace and p.proname in ('admin_confirm_payment', 'admin_data', 'admin_issue_code', 'backup_data', 'buyer_messages', 'buyer_send', 'change_my_password', 'chat_messages', 'chat_send', 'chat_start', 'chat_threads', 'create_ad', 'create_payment', 'delete_ad', 'dev_data', 'dev_set_cfg', 'dev_set_password', 'export_chats', 'get_public', 'is_staff', 'journal_clear', 'journal_export', 'journal_import', 'journal_search', 'logout', 'my_data', 'req_delete', 'request_activation', 'staff_login', 'tariff_quote', 'verify_code') loop execute format('grant execute on function %s to anon, authenticated', f); end loop; end $q$;
grant usage on schema public to anon, authenticated;
