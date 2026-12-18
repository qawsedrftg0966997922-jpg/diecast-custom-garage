alter table public.dcg_model_catalog alter column submitted_by drop not null;
alter table public.dcg_model_catalog drop constraint if exists dcg_model_catalog_submitted_by_fkey;
alter table public.dcg_model_catalog add constraint dcg_model_catalog_submitted_by_fkey foreign key (submitted_by) references auth.users(id) on delete set null;