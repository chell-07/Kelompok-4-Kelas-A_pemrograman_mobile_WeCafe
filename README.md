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
`customer` opens the customer flow, `kasir` opens Cashier Mode, `kitchen`
opens Kitchen Mode, and `admin` opens the operations dashboard. Admins can
open the existing cashier and kitchen workspaces; staff accounts enter only
their assigned workspace.

The staff workflow is customer order → cashier payment verification → kitchen
preparation and completion. The cashier queue contains unpaid orders, and the
kitchen queue contains paid orders that have not been completed. The admin
dashboard summarizes these stages and provides access to both workspaces.
New sign-ups create Supabase Auth accounts with a customer profile.

Apply the migrations in order before using login or sign-up:
[`20261201233000_users_auth_sync.sql`](./supabase/migrations/20261201233000_users_auth_sync.sql)
creates the Auth trigger and role-based RLS, and
[`20261202005500_standard_supabase_auth.sql`](./supabase/migrations/20261202005500_standard_supabase_auth.sql)
drops the legacy email lookup RPC and permits a logged-in customer to restore
their own missing profile. The client sends the sign-up name as Auth metadata;
the trigger creates the profile, with the self-only insert policy as a
customer-role fallback. Existing installations should apply the second
migration even if the first one was already run. Then apply
[`20261204005412_customer_order_history.sql`](./supabase/migrations/20261204005412_customer_order_history.sql)
to migrate order ownership to `orders.user_id`, sync legacy `customer_id`
writes, add `order_items.is_kitchen_done`, and set order/item access for
customers, staff, and admins. It removes all existing policies on `orders` and
`order_items`; preserve custom policies before applying it. Cashier and kitchen
staff can read the operational queue; staff can update order status, while
kitchen staff can update item completion.
It also lets signed-in customers and staff read table details for their visible
orders, and read table availability for the customer selector and staff board.
The first migration also replaces policies on five tables.
Guest sign-in requires anonymous sign-ins to be enabled in Supabase Auth.

The customer table selector and staff table board subscribe to Supabase
Realtime on `tables`. Customer history and staff order dashboards subscribe to
`orders` and `order_items`, then reload complete order rows with their
`tables`, `order_items`, and `menus` relations. Enable both `orders` and
`order_items`, as well as `tables`, in the `supabase_realtime` publication in
Supabase for live updates. Customer history is filtered by the signed-in user's
`user_id`;
`orders.user_id` associates each order with that Auth account. The customer
selects an available table from the live `tables` feed, and checkout calls
`create_table_order(p_table_id, p_total_price, p_items)` so the order, items,
and table occupancy are changed atomically. The cashier marks the order as
`paid`; the database trigger releases the table when no other active order
remains. Any other client using this database must use the RPC too; direct
customer inserts into `orders` and `order_items` are denied.

## Run

```shell
flutter pub get
flutter run
```
