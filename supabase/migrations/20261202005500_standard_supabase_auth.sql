drop function if exists public.wecafe_user_email_exists(text);

drop policy if exists users_customer_insert_self on public.users;

create policy users_customer_insert_self
  on public.users for insert to authenticated
  with check (
    id = (select auth.uid())
    and email is not distinct from (select auth.jwt() ->> 'email')
    and role = 'customer'::public.user_role
  );

notify pgrst, 'reload schema';
