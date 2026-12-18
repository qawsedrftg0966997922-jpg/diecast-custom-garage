-- DCG voting center expansion: poll modes, images, rankings and discussion.
alter table public.dcg_polls
  add column if not exists poll_mode text not null default 'standard',
  add column if not exists cover_image_url text not null default '',
  add column if not exists comments_enabled boolean not null default true;
alter table public.dcg_polls drop constraint if exists dcg_polls_poll_mode_check;
alter table public.dcg_polls add constraint dcg_polls_poll_mode_check
  check (poll_mode = any (array['standard','pk','tournament','ranking']));
alter table public.dcg_polls drop constraint if exists dcg_polls_cover_image_url_check;
alter table public.dcg_polls add constraint dcg_polls_cover_image_url_check
  check (cover_image_url = '' or cover_image_url ~* '^https://');
alter table public.dcg_poll_options add column if not exists image_url text not null default '';
alter table public.dcg_poll_options drop constraint if exists dcg_poll_options_image_url_check;
alter table public.dcg_poll_options add constraint dcg_poll_options_image_url_check
  check (image_url = '' or image_url ~* '^https://');
alter table public.dcg_poll_selections add column if not exists rank_position smallint null;
alter table public.dcg_poll_selections drop constraint if exists dcg_poll_selections_rank_position_check;
alter table public.dcg_poll_selections add constraint dcg_poll_selections_rank_position_check
  check (rank_position is null or rank_position between 1 and 8);
create unique index if not exists dcg_poll_selections_ballot_rank_uidx
  on public.dcg_poll_selections(ballot_id, rank_position) where rank_position is not null;
create table if not exists public.dcg_poll_comments (
  id uuid primary key default gen_random_uuid(),
  poll_id uuid not null references public.dcg_polls(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  content text not null check (char_length(btrim(content)) between 1 and 500),
  created_at timestamptz not null default now()
);
create index if not exists dcg_poll_comments_poll_created_idx on public.dcg_poll_comments(poll_id,created_at desc);
alter table public.dcg_poll_comments enable row level security;
drop policy if exists "DCG comments visible on public polls" on public.dcg_poll_comments;
create policy "DCG comments visible on public polls" on public.dcg_poll_comments
for select to anon,authenticated using (exists(select 1 from public.dcg_polls p where p.id=dcg_poll_comments.poll_id and p.status<>'draft'));
drop policy if exists "DCG members comment on public polls" on public.dcg_poll_comments;
create policy "DCG members comment on public polls" on public.dcg_poll_comments
for insert to authenticated with check (user_id=(select auth.uid()) and exists(select 1 from public.dcg_polls p where p.id=dcg_poll_comments.poll_id and p.status<>'draft'));
drop policy if exists "DCG members delete own poll comments" on public.dcg_poll_comments;
create policy "DCG members delete own poll comments" on public.dcg_poll_comments
for delete to authenticated using (user_id=(select auth.uid()));
revoke all on public.dcg_poll_comments from public;
grant select on public.dcg_poll_comments to anon,authenticated;
grant insert,delete on public.dcg_poll_comments to authenticated;
create or replace function private.dcg_poll_prepare_selection()
returns trigger language plpgsql security definer set search_path='pg_catalog','public'
as $function$
declare v_type text; v_mode text; v_max smallint; v_count integer;
begin
  perform 1 from public.dcg_poll_ballots b where b.id=new.ballot_id for update;
  select p.poll_type,p.poll_mode,p.max_choices into v_type,v_mode,v_max
  from public.dcg_polls p where p.id=new.poll_id and p.status='active'
    and p.starts_at<=now() and (p.ends_at is null or p.ends_at>now());
  if not found then raise exception '此投票目前未開放作答。'; end if;
  if v_mode='ranking' and new.rank_position is null then raise exception '排名投票必須為每個選項指定名次。'; end if;
  if v_mode<>'ranking' and new.rank_position is not null then raise exception '只有排名投票可以指定名次。'; end if;
  select count(*) into v_count from public.dcg_poll_selections s where s.ballot_id=new.ballot_id;
  if v_type='single' and v_count>=1 then raise exception '此投票只能選擇一個選項。'; end if;
  if v_count>=v_max then raise exception '已達此投票可選擇的數量上限。'; end if;
  return new;
end;
$function$;
