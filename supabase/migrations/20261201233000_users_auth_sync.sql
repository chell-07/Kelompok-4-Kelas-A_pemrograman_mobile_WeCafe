do $$
declare
  role_labels text[];
begin
  if to_regtype('public.user_role') is null then
    create type public.user_role as enum (
      'admin',
      'customer',
      'kasir',
      'kitchen'
    );
  end if;

  select array_agg(enum_value.enumlabel::text order by enum_value.enumlabel)
  into role_labels
  from pg_enum as enum_value
  join pg_type as enum_type on enum_type.oid = enum_value.enumtypid
  join pg_namespace as enum_schema on enum_schema.oid = enum_type.typnamespace
  where enum_schema.nspname = 'public'
    and enum_type.typname = 'user_role';

  if role_labels is distinct from
    array['admin', 'customer', 'kasir', 'kitchen']::text[] then
    raise exception
      'public.user_role must contain admin, customer, kasir, and kitchen; found %',
      role_labels;
  end if;
end;
$$;

create table if not exists public.users (
  id uuid primary key,
  nama text not null,
  role public.user_role not null default 'customer'::public.user_role,
  email text,
  created_at timestamptz not null default now()
);

alter table public.users
  add column if not exists id uuid,
  add column if not exists nama text,
  add column if not exists role public.user_role,
  add column if not exists email text,
  add column if not exists created_at timestamptz;

alter table public.users
  alter column id type uuid using id::uuid,
  alter column nama type text using nama::text,
  alter column role drop default,
  alter column role type public.user_role using role::text::public.user_role,
  alter column email type text using email::text,
  alter column created_at type timestamptz using created_at::timestamptz;

update public.users as profile
set id = auth_user.id
from auth.users as auth_user
where profile.id is null
  and profile.email is not null
  and lower(profile.email) = lower(auth_user.email);

update public.users as profile
set email = auth_user.email
from auth.users as auth_user
where profile.id = auth_user.id
  and profile.email is distinct from auth_user.email;

update public.users
set nama = coalesce(
  nullif(btrim(nama), ''),
  nullif(split_part(coalesce(email, ''), '@', 1), ''),
  'Pengunjung'
)
where nama is null or btrim(nama) = '';

update public.users
set role = 'customer'::public.user_role
where role is null;

update public.users
set created_at = now()
where created_at is null;

alter table public.users
  alter column nama set not null,
  alter column role set default 'customer'::public.user_role,
  alter column role set not null,
  alter column email drop not null,
  alter column created_at set default now(),
  alter column created_at set not null;

do $$
declare
  id_attribute smallint;
begin
  select attribute.attnum::smallint
  into id_attribute
  from pg_attribute as attribute
  where attribute.attrelid = 'public.users'::regclass
    and attribute.attname = 'id'
    and not attribute.attisdropped;

  if not exists (
    select 1
    from pg_constraint as constraint_row
    where constraint_row.conrelid = 'public.users'::regclass
      and constraint_row.contype = 'p'
      and constraint_row.conkey = array[id_attribute]
  ) then
    if exists (
      select 1
      from pg_constraint as constraint_row
      where constraint_row.conrelid = 'public.users'::regclass
        and constraint_row.contype = 'p'
    ) then
      raise exception 'public.users already has a primary key other than id';
    end if;

    alter table public.users
      add constraint users_pkey primary key (id);
  end if;

  if not exists (
    select 1
    from pg_constraint as constraint_row
    where constraint_row.conrelid = 'public.users'::regclass
      and constraint_row.confrelid = 'auth.users'::regclass
      and constraint_row.contype = 'f'
      and constraint_row.conkey = array[id_attribute]
  ) then
    alter table public.users
      add constraint users_id_auth_users_fkey
      foreign key (id) references auth.users(id)
      on delete cascade not valid;
  end if;
end;
$$;

alter table public.orders
  add column if not exists user_id uuid;

do $$
declare
  user_id_attribute smallint;
begin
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

create or replace function public.wecafe_is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.users as profile
    where profile.id = (select auth.uid())
      and profile.role = 'admin'::public.user_role
  );
$$;

revoke all on function public.wecafe_is_admin() from public;
grant execute on function public.wecafe_is_admin() to authenticated;

do $$
declare
  trigger_name text;
begin
  for trigger_name in
    select trigger_row.tgname
    from pg_trigger as trigger_row
    join pg_proc as trigger_function
      on trigger_function.oid = trigger_row.tgfoid
    join pg_namespace as function_schema
      on function_schema.oid = trigger_function.pronamespace
    where trigger_row.tgrelid = 'auth.users'::regclass
      and not trigger_row.tgisinternal
      and (
        trigger_row.tgname in (
          'on_auth_user_created',
          'wecafe_auth_user_created'
        )
        or (
          function_schema.nspname = 'public'
          and trigger_function.proname in (
            'handle_new_user',
            'wecafe_handle_auth_user_created'
          )
        )
      )
  loop
    execute format('drop trigger %I on auth.users', trigger_name);
  end loop;
end;
$$;

drop function if exists public.wecafe_handle_auth_user_created();

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  new_name text;
begin
  new_name := coalesce(
    nullif(btrim(new.raw_user_meta_data ->> 'nama'), ''),
    nullif(split_part(coalesce(new.email, ''), '@', 1), ''),
    'Pengunjung'
  );

  insert into public.users (id, nama, role, email)
  values (
    new.id,
    new_name,
    'customer'::public.user_role,
    new.email
  )
  on conflict (id) do nothing;

  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

alter table public.users enable row level security;
alter table public.menus enable row level security;
alter table public.tables enable row level security;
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
      and policy.tablename = any (
        array['users', 'menus', 'tables', 'orders', 'order_items']
      )
  loop
    execute format(
      'drop policy %I on public.%I',
      policy_row.policyname,
      policy_row.tablename
    );
  end loop;
end;
$$;

revoke all on table public.users, public.menus, public.tables,
  public.orders, public.order_items
  from public, anon, authenticated;

grant select on table public.users to authenticated;
grant insert, update, delete on table public.users to authenticated;
grant select on table public.menus, public.tables to anon, authenticated;
grant insert, update, delete on table public.menus, public.tables
  to authenticated;
grant select, insert, update, delete on table public.orders,
  public.order_items to authenticated;

create policy users_select_self
  on public.users for select to authenticated
  using (id = (select auth.uid()));

create policy users_customer_insert_self
  on public.users for insert to authenticated
  with check (
    id = (select auth.uid())
    and email is not distinct from (select auth.jwt() ->> 'email')
    and role = 'customer'::public.user_role
  );

create policy users_admin_all
  on public.users for all to authenticated
  using ((select public.wecafe_is_admin()))
  with check ((select public.wecafe_is_admin()));

create policy menus_read_available
  on public.menus for select to anon
  using (is_available is true);

create policy menus_read_authenticated
  on public.menus for select to authenticated
  using (true);

create policy menus_admin_all
  on public.menus for all to authenticated
  using ((select public.wecafe_is_admin()))
  with check ((select public.wecafe_is_admin()));

create policy tables_read_available
  on public.tables for select to anon, authenticated
  using (status = 'available');

create policy tables_related_orders_select
  on public.tables for select to authenticated
  using (
    exists (
      select 1
      from public.orders as order_row
      where order_row.table_id = tables.id
    )
  );

create policy tables_admin_all
  on public.tables for all to authenticated
  using ((select public.wecafe_is_admin()))
  with check ((select public.wecafe_is_admin()));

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
  using ((select public.wecafe_is_admin()))
  with check ((select public.wecafe_is_admin()));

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
  using ((select public.wecafe_is_admin()))
  with check ((select public.wecafe_is_admin()));

create or replace function public.wecafe_place_order(
  p_table_id integer,
  p_items jsonb
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  customer_user_id uuid := (select auth.uid());
  expected_line_count integer;
  available_line_count integer;
  order_total bigint;
  new_order_id uuid;
begin
  if customer_user_id is null then
    raise exception 'Sign in before placing an order'
      using errcode = '42501';
  end if;

  if not exists (
    select 1
    from public.users as profile
    where profile.id = customer_user_id
      and profile.role = 'customer'::public.user_role
  ) then
    raise exception 'Only customer accounts can place orders'
      using errcode = '42501';
  end if;

  if p_table_id is null or p_table_id <= 0 then
    raise exception 'A valid table ID is required'
      using errcode = '22023';
  end if;

  if not exists (
    select 1
    from public.tables as cafe_table
    where cafe_table.id = p_table_id
      and cafe_table.status = 'available'
  ) then
    raise exception 'The selected table is unavailable'
      using errcode = '22023';
  end if;

  if jsonb_typeof(p_items) is distinct from 'array' then
    raise exception 'Order items must be a JSON array'
      using errcode = '22023';
  end if;

  if jsonb_array_length(p_items) = 0 then
    raise exception 'An order needs at least one item'
      using errcode = '22023';
  end if;

  select jsonb_array_length(p_items)
  into expected_line_count;

  if exists (
    select 1
    from jsonb_to_recordset(p_items)
      as line(menu_id text, quantity integer, notes text)
    where line.menu_id is null
      or btrim(line.menu_id) = ''
      or line.quantity is null
      or line.quantity <= 0
  ) then
    raise exception 'Each order item needs a menu ID and positive quantity'
      using errcode = '22023';
  end if;

  if exists (
    select 1
    from jsonb_to_recordset(p_items)
      as line(menu_id text, quantity integer, notes text)
    join public.menus as menu
      on menu.id::text = line.menu_id
      and menu.is_available is true
    where menu.price < 0
  ) then
    raise exception 'Menu prices cannot be negative'
      using errcode = '22023';
  end if;

  select count(*), coalesce(sum(menu.price::bigint * line.quantity), 0)
  into available_line_count, order_total
  from jsonb_to_recordset(p_items)
    as line(menu_id text, quantity integer, notes text)
  join public.menus as menu
    on menu.id::text = line.menu_id
    and menu.is_available is true;

  if available_line_count <> expected_line_count then
    raise exception 'One or more selected menu items are unavailable'
      using errcode = '22023';
  end if;

  if order_total < 0 or order_total > 2147483647 then
    raise exception 'Order total exceeds the supported range'
      using errcode = '22003';
  end if;

  insert into public.orders (table_id, user_id, total_price, status)
  values (p_table_id, customer_user_id, order_total::integer, 'pending')
  returning id into new_order_id;

  insert into public.order_items (order_id, menu_id, quantity, notes)
  select
    new_order_id,
    menu.id,
    line.quantity,
    nullif(btrim(line.notes), '')
  from jsonb_to_recordset(p_items)
    as line(menu_id text, quantity integer, notes text)
  join public.menus as menu
    on menu.id::text = line.menu_id
    and menu.is_available is true;

  return new_order_id;
end;
$$;

revoke all on function public.wecafe_place_order(integer, jsonb) from public;
grant execute on function public.wecafe_place_order(integer, jsonb)
  to authenticated;

grant usage on schema public to anon, authenticated;

notify pgrst, 'reload schema';
