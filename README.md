# WeCafe

Flutter mobile client for the existing cafe POS Supabase project.

## Supabase setup

Copy `.env.example` to `.env` and set `SUPABASE_URL` and
`SUPABASE_PUBLISHABLE_KEY` from the Supabase project's client settings. Only
the publishable key belongs in the mobile app; never put a service-role key in
`.env` or Dart source. The app loads `.env` on startup, so keep a local `.env`
file when building.

The backend uses the `users`, `menus`, `tables`, `orders`, and `order_items`
tables. Login authenticates directly with Supabase Auth, then reads the
authenticated user's own profile to resolve their role.
`users.role = admin` opens Kitchen Mode; `customer` opens the customer landing
page. New sign-ups create Supabase Auth accounts with a customer profile.

Apply the migrations in order before using login or sign-up:
[`20261201233000_users_auth_sync.sql`](./supabase/migrations/20261201233000_users_auth_sync.sql)
creates the Auth trigger and role-based RLS, and
[`20261202005500_standard_supabase_auth.sql`](./supabase/migrations/20261202005500_standard_supabase_auth.sql)
drops the legacy email lookup RPC and permits a logged-in customer to restore
their own missing profile. The client sends the sign-up name as Auth metadata;
the trigger creates the profile, with the self-only insert policy as a
customer-role fallback. Existing installations should apply the second
migration even if the first one was already run. The first migration drops and
recreates policies on five tables; preserve any project-specific policies
before applying it. Guest sign-in requires anonymous sign-ins to be enabled in
Supabase Auth.

Customers can read only their own orders and items. `orders.customer_id`
associates each order with its authenticated customer. Checkout calls
`wecafe_place_order`, which validates available menus and calculates the total
inside one database transaction. Any other client using this database must use
the RPC too; direct customer inserts into `orders` and `order_items` are denied.

## Run

```shell
flutter pub get
flutter run
```
