alter table public.orders
  add column if not exists user_id uuid;

do $$
declare
  user_id_attribute smallint;
begin
  if exists (
    select 1
    from information_schema.columns
    where table_schema = 'public'
      and table_name = 'orders'
      and column_name = 'customer_id'
  ) then
    execute
      'update public.orders set user_id = customer_id where user_id is null';
  end if;

  select attribute.attnum::smallint
  into user_id_attribute
  from pg_attribute as attribute
  where attribute.attrelid = 'public.orders'::regclass
    and attribute.attname = 'user_id'
    and not attribute.attisdropped;

  if not exists (
    select 1
    from pg_constraint as constraint_row
    where constraint_row.conrelid = 'public.orders'::regclass
      and constraint_row.confrelid = 'public.users'::regclass
      and constraint_row.contype = 'f'
      and constraint_row.conkey = array[user_id_attribute]
  ) then
    alter table public.orders
      add constraint orders_user_id_users_fkey
      foreign key (user_id) references public.users(id)
      on delete set null not valid;
  end if;
end;
$$;

create index if not exists orders_user_id_idx
  on public.orders(user_id);

create or replace function public.wecafe_sync_order_user_id()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  row_data jsonb;
begin
  row_data := to_jsonb(new);

  if nullif(row_data ->> 'user_id', '') is null
    and row_data ? 'customer_id' then
    row_data := jsonb_set(row_data, '{user_id}', row_data -> 'customer_id');
  elsif row_data ? 'customer_id' then
    row_data := jsonb_set(row_data, '{customer_id}', row_data -> 'user_id');
  end if;

  return jsonb_populate_record(new, row_data);
end;
$$;

drop trigger if exists wecafe_sync_order_user_id on public.orders;
create trigger wecafe_sync_order_user_id
  before insert or update on public.orders
  for each row execute function public.wecafe_sync_order_user_id();

alter table public.order_items
  add column if not exists is_kitchen_done boolean not null default false;

update public.order_items as item
set is_kitchen_done = true
from public.orders as order_row
where order_row.id = item.order_id
  and order_row.status in ('served', 'paid')
  and item.is_kitchen_done is false;

drop policy if exists tables_related_orders_select on public.tables;
create policy tables_related_orders_select
  on public.tables for select to authenticated
  using (
    exists (
      select 1
      from public.orders as order_row
      where order_row.table_id = tables.id
    )
  );

alter table public.tables enable row level security;
drop policy if exists tables_authenticated_read_all on public.tables;
create policy tables_authenticated_read_all
  on public.tables for select to authenticated
  using (true);

alter table public.orders enable row level security;
alter table public.order_items enable row level security;

do $$
declare
  policy_row record;
begin
  for policy_row in
    select policy.tablename, policy.policyname
    from pg_policies as policy
    where policy.schemaname = 'public'
      and policy.tablename = any (array['orders', 'order_items'])
  loop
    execute format(
      'drop policy %I on public.%I',
      policy_row.policyname,
      policy_row.tablename
    );
  end loop;
end;
$$;

revoke all on table public.orders, public.order_items
  from public, anon, authenticated;
grant select, insert, update, delete on table public.orders, public.order_items
  to authenticated;

create policy orders_user_select
  on public.orders for select to authenticated
  using (user_id = (select auth.uid()));

create policy orders_staff_select
  on public.orders for select to authenticated
  using (
    exists (
      select 1
      from public.users as profile
      where profile.id = (select auth.uid())
        and profile.role in (
          'admin'::public.user_role,
          'kasir'::public.user_role,
          'kitchen'::public.user_role
        )
    )
  );

create policy orders_staff_update
  on public.orders for update to authenticated
  using (
    exists (
      select 1
      from public.users as profile
      where profile.id = (select auth.uid())
        and profile.role in (
          'admin'::public.user_role,
          'kasir'::public.user_role,
          'kitchen'::public.user_role
        )
    )
  )
  with check (
    exists (
      select 1
      from public.users as profile
      where profile.id = (select auth.uid())
        and profile.role in (
          'admin'::public.user_role,
          'kasir'::public.user_role,
          'kitchen'::public.user_role
        )
    )
  );

create policy orders_admin_all
  on public.orders for all to authenticated
  using (
    exists (
      select 1
      from public.users as profile
      where profile.id = (select auth.uid())
        and profile.role = 'admin'::public.user_role
    )
  )
  with check (
    exists (
      select 1
      from public.users as profile
      where profile.id = (select auth.uid())
        and profile.role = 'admin'::public.user_role
    )
  );

create policy order_items_user_select
  on public.order_items for select to authenticated
  using (
    exists (
      select 1
      from public.orders as order_row
      where order_row.id = order_id
        and order_row.user_id = (select auth.uid())
    )
  );

create policy order_items_staff_select
  on public.order_items for select to authenticated
  using (
    exists (
      select 1
      from public.orders as order_row
      join public.users as profile
        on profile.id = (select auth.uid())
      where order_row.id = order_id
        and profile.role in (
          'admin'::public.user_role,
          'kasir'::public.user_role,
          'kitchen'::public.user_role
        )
    )
  );

create policy order_items_kitchen_update
  on public.order_items for update to authenticated
  using (
    exists (
      select 1
      from public.orders as order_row
      join public.users as profile
        on profile.id = (select auth.uid())
      where order_row.id = order_id
        and profile.role in (
          'admin'::public.user_role,
          'kitchen'::public.user_role
        )
    )
  )
  with check (
    exists (
      select 1
      from public.orders as order_row
      join public.users as profile
        on profile.id = (select auth.uid())
      where order_row.id = order_id
        and profile.role in (
          'admin'::public.user_role,
          'kitchen'::public.user_role
        )
    )
  );

create policy order_items_admin_all
  on public.order_items for all to authenticated
  using (
    exists (
      select 1
      from public.users as profile
      where profile.id = (select auth.uid())
        and profile.role = 'admin'::public.user_role
    )
  )
  with check (
    exists (
      select 1
      from public.users as profile
      where profile.id = (select auth.uid())
        and profile.role = 'admin'::public.user_role
    )
  );

notify pgrst, 'reload schema';
