-- DCG collection catalog identifier support
-- Run once in Supabase Dashboard > SQL Editor.
alter table public.dcg_collections
  add column if not exists model_number text not null default '';

create index if not exists dcg_collections_model_number_idx
  on public.dcg_collections (model_number)
  where model_number <> '';
