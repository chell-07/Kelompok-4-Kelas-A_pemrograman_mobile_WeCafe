drop policy if exists tables_read_available on public.tables;
drop policy if exists tables_related_orders_select on public.tables;
drop policy if exists tables_authenticated_read_all on public.tables;
drop policy if exists tables_read_all on public.tables;

create policy tables_read_all
  on public.tables for select to anon, authenticated
  using (true);

drop policy if exists tables_admin_all on public.tables;
create policy tables_admin_all
  on public.tables for all to authenticated
  using ((select public.wecafe_is_admin()))
  with check ((select public.wecafe_is_admin()));

grant select on table public.tables to anon, authenticated;
grant insert, update, delete on table public.tables to authenticated;

notify pgrst, 'reload schema';
