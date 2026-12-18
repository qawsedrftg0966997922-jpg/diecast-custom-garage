alter table public.dcg_poll_option_counts
  add column if not exists rank_points bigint not null default 0 check (rank_points >= 0);

create or replace function private.dcg_poll_sync_option_count()
returns trigger
language plpgsql
security definer
set search_path = 'pg_catalog', 'public'
as $function$
declare
  v_mode text;
  v_max smallint;
  v_points bigint := 0;
begin
  if tg_op = 'INSERT' then
    select p.poll_mode, p.max_choices into v_mode, v_max
    from public.dcg_polls p where p.id = new.poll_id;

    if v_mode = 'ranking' and new.rank_position is not null then
      v_points := greatest(0, v_max - new.rank_position + 1);
    end if;

    insert into public.dcg_poll_option_counts(poll_id, option_id, vote_count, rank_points)
    values (new.poll_id, new.option_id, 1, v_points)
    on conflict (poll_id, option_id)
    do update set
      vote_count = public.dcg_poll_option_counts.vote_count + 1,
      rank_points = public.dcg_poll_option_counts.rank_points + excluded.rank_points;
    return new;
  elsif tg_op = 'DELETE' then
    select p.poll_mode, p.max_choices into v_mode, v_max
    from public.dcg_polls p where p.id = old.poll_id;

    if v_mode = 'ranking' and old.rank_position is not null then
      v_points := greatest(0, v_max - old.rank_position + 1);
    end if;

    update public.dcg_poll_option_counts
    set vote_count = greatest(0, vote_count - 1),
        rank_points = greatest(0, rank_points - v_points)
    where poll_id = old.poll_id and option_id = old.option_id;
    return old;
  end if;
  return null;
end;
$function$;