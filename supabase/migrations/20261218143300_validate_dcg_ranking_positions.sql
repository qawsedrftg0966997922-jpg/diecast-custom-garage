create or replace function private.dcg_poll_prepare_selection()
returns trigger
language plpgsql
security definer
set search_path = 'pg_catalog', 'public'
as $function$
declare
  v_type text;
  v_mode text;
  v_max smallint;
  v_count integer;
begin
  perform 1 from public.dcg_poll_ballots b where b.id = new.ballot_id for update;
  select p.poll_type, p.poll_mode, p.max_choices
    into v_type, v_mode, v_max
  from public.dcg_polls p
  where p.id = new.poll_id and p.status = 'active'
    and p.starts_at <= now()
    and (p.ends_at is null or p.ends_at > now());
  if not found then raise exception '此投票目前未開放作答。'; end if;
  if v_mode = 'ranking' then
    if new.rank_position is null or new.rank_position > v_max then
      raise exception '排名投票必須為每個選項指定有效名次。';
    end if;
  elsif new.rank_position is not null then
    raise exception '只有排名投票可以指定名次。';
  end if;
  select count(*) into v_count from public.dcg_poll_selections s where s.ballot_id = new.ballot_id;
  if v_type = 'single' and v_count >= 1 then raise exception '此投票只能選擇一個選項。'; end if;
  if v_count >= v_max then raise exception '已達此投票可選擇的數量上限。'; end if;
  return new;
end;
$function$;