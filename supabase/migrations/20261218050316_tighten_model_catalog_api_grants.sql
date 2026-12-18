revoke all on table public.dcg_model_catalog from anon, authenticated;
grant select on table public.dcg_model_catalog to anon;
grant select, insert, update, delete on table public.dcg_model_catalog to authenticated;