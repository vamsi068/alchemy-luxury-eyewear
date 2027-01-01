-- ============================================================================
-- ALCHEMY LUXURY EYEWEAR — SUPABASE POSTGRESQL SCHEMA & SEED DATA
-- ============================================================================
-- Run this entire script once in your Supabase Dashboard -> SQL Editor.
-- Project REST API: https://ilxcmnovrpwsvhkyuldh.supabase.co/rest/v1/
-- ============================================================================

-- 1. CATEGORIES
create table if not exists public.categories (
  id bigint generated always as identity primary key,
  slug text not null unique,
  name text not null,
  subtitle text not null,
  image_url text not null,
  display_order integer not null default 0,
  created_at timestamptz not null default now()
);

-- 2. BRANDS
create table if not exists public.brands (
  id bigint generated always as identity primary key,
  slug text not null unique,
  name text not null,
  tagline text not null,
  styles_count text not null,
  badge text,
  category_tags text[] not null default '{}',
  image_url text not null,
  is_featured boolean not null default true,
  display_order integer not null default 0,
  created_at timestamptz not null default now()
);

-- 3. PRODUCTS
create table if not exists public.products (
  id bigint generated always as identity primary key,
  sku text not null unique,
  slug text not null unique,
  brand_id bigint references public.brands(id) on delete set null,
  brand_name text not null,
  name text not null,
  model_code text not null default '',
  subtitle text not null default '',
  description text not null,
  specifications jsonb not null default '{}'::jsonb,
  shipping_info text not null default 'Free insured pan-India delivery in 2-4 business days. 7-day easy returns & exchange.',
  category text not null check (category in ('Sunglasses', 'Eyeglasses', 'Contact Lenses', 'Kids')),
  gender text not null check (gender in ('Men', 'Women', 'Unisex', 'Kids')),
  frame_shape text not null default 'Wayfarer',
  frame_color text not null default 'Black',
  price numeric(10, 2) not null check (price >= 0),
  mrp numeric(10, 2) not null check (mrp >= 0),
  rating numeric(2, 1) not null default 4.8,
  review_count integer not null default 0,
  sold_count_label text not null default '1k+ Sold',
  badge text,
  in_stock boolean not null default true,
  is_bestseller boolean not null default false,
  is_featured boolean not null default true,
  image_url text not null,
  gallery_urls text[] not null default '{}',
  lens_options jsonb not null default '[]'::jsonb,
  frame_sizes text[] not null default '{"Medium (58mm)", "Large (62mm)", "Small (55mm)"}',
  frame_colors jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now()
);

create index if not exists idx_products_brand_id on public.products (brand_id);
create index if not exists idx_products_category on public.products (category);
create index if not exists idx_products_bestseller on public.products (is_bestseller) where is_bestseller = true;

-- 4. COUPONS
create table if not exists public.coupons (
  id bigint generated always as identity primary key,
  code text not null unique,
  description text not null,
  discount_percent integer not null check (discount_percent between 1 and 90),
  min_order_amount numeric(10, 2) not null default 0,
  max_discount numeric(10, 2),
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

-- 5. CART ITEMS (Guest session-based shopping bag)
create table if not exists public.cart_items (
  id bigint generated always as identity primary key,
  session_id text not null,
  product_id bigint references public.products(id) on delete cascade,
  product_name text not null,
  brand_name text not null,
  category text not null,
  variant_label text not null default '',
  lens_type text not null default '',
  frame_size text not null default '',
  frame_color text not null default '',
  image_url text not null default '',
  unit_price numeric(10, 2) not null check (unit_price >= 0),
  mrp numeric(10, 2) not null check (mrp >= 0),
  quantity integer not null default 1 check (quantity > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists idx_cart_items_session_id on public.cart_items (session_id);
create index if not exists idx_cart_items_product_id on public.cart_items (product_id);

-- 6. WISHLIST ITEMS
create table if not exists public.wishlist_items (
  id bigint generated always as identity primary key,
  session_id text not null,
  product_id bigint not null references public.products(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique (session_id, product_id)
);

create index if not exists idx_wishlist_items_session_id on public.wishlist_items (session_id);

-- 7. ORDERS
create table if not exists public.orders (
  id bigint generated always as identity primary key,
  order_number text not null unique,
  session_id text not null,
  customer_name text not null,
  phone text not null,
  email text not null,
  address text not null,
  city text not null,
  state text not null,
  pincode text not null,
  delivery_type text not null check (delivery_type in ('standard', 'express')),
  delivery_charge numeric(10, 2) not null default 0,
  payment_method text not null check (payment_method in ('upi', 'card', 'net_banking', 'cod')),
  upi_id text,
  coupon_code text,
  subtotal numeric(10, 2) not null,
  discount_amount numeric(10, 2) not null default 0,
  total_amount numeric(10, 2) not null,
  status text not null default 'confirmed',
  created_at timestamptz not null default now()
);

create index if not exists idx_orders_session_id on public.orders (session_id);

-- 8. ORDER ITEMS
create table if not exists public.order_items (
  id bigint generated always as identity primary key,
  order_id bigint not null references public.orders(id) on delete cascade,
  product_id bigint references public.products(id) on delete set null,
  product_name text not null,
  brand_name text not null,
  variant_label text not null default '',
  unit_price numeric(10, 2) not null,
  quantity integer not null check (quantity > 0),
  line_total numeric(10, 2) not null,
  created_at timestamptz not null default now()
);

create index if not exists idx_order_items_order_id on public.order_items (order_id);

-- 9. EYE TEST BOOKINGS
create table if not exists public.eye_test_bookings (
  id bigint generated always as identity primary key,
  booking_ref text not null unique,
  full_name text not null,
  phone text not null,
  preferred_date date not null,
  preferred_time text not null,
  store_location text not null,
  service_type text not null,
  message text,
  agreed_contact boolean not null default true,
  status text not null default 'pending_confirmation',
  created_at timestamptz not null default now()
);

-- 10. CUSTOMER REVIEWS (About Us & Social Proof)
create table if not exists public.reviews (
  id bigint generated always as identity primary key,
  customer_name text not null,
  city text not null default 'Bengaluru',
  rating integer not null default 5 check (rating between 1 and 5),
  comment text not null,
  avatar_url text not null default '',
  source text not null default 'Google',
  is_featured boolean not null default true,
  created_at timestamptz not null default now()
);

-- ============================================================================
-- EXPLICIT DATA API GRANTS & ROW LEVEL SECURITY (RLS)
-- ============================================================================
grant usage on schema public to anon, authenticated;

grant select on public.categories, public.brands, public.products, public.coupons, public.reviews
  to anon, authenticated;

grant select, insert, update, delete on public.cart_items, public.wishlist_items
  to anon, authenticated;

grant select, insert on public.orders, public.order_items, public.eye_test_bookings
  to anon, authenticated;

grant usage, select on all sequences in schema public to anon, authenticated;

-- Enable RLS on all exposed public tables
alter table public.categories enable row level security;
alter table public.brands enable row level security;
alter table public.products enable row level security;
alter table public.coupons enable row level security;
alter table public.cart_items enable row level security;
alter table public.wishlist_items enable row level security;
alter table public.orders enable row level security;
alter table public.order_items enable row level security;
alter table public.eye_test_bookings enable row level security;
alter table public.reviews enable row level security;

-- Public read-only catalog policies
drop policy if exists "Public read categories" on public.categories;
create policy "Public read categories" on public.categories
  for select to anon, authenticated using (true);

drop policy if exists "Public read brands" on public.brands;
create policy "Public read brands" on public.brands
  for select to anon, authenticated using (true);

drop policy if exists "Public read products" on public.products;
create policy "Public read products" on public.products
  for select to anon, authenticated using (true);

drop policy if exists "Public read active coupons" on public.coupons;
create policy "Public read active coupons" on public.coupons
  for select to anon, authenticated using (is_active = true);

drop policy if exists "Public read featured reviews" on public.reviews;
create policy "Public read featured reviews" on public.reviews
  for select to anon, authenticated using (is_featured = true);

-- Storefront interactive guest policies (no login required)
drop policy if exists "Guest cart select" on public.cart_items;
create policy "Guest cart select" on public.cart_items
  for select to anon, authenticated using (true);

drop policy if exists "Guest cart insert" on public.cart_items;
create policy "Guest cart insert" on public.cart_items
  for insert to anon, authenticated with check (quantity > 0 and length(session_id) > 0);

drop policy if exists "Guest cart update" on public.cart_items;
create policy "Guest cart update" on public.cart_items
  for update to anon, authenticated
  using (length(session_id) > 0)
  with check (quantity > 0 and length(session_id) > 0);

drop policy if exists "Guest cart delete" on public.cart_items;
create policy "Guest cart delete" on public.cart_items
  for delete to anon, authenticated using (length(session_id) > 0);

drop policy if exists "Guest wishlist select" on public.wishlist_items;
create policy "Guest wishlist select" on public.wishlist_items
  for select to anon, authenticated using (true);

drop policy if exists "Guest wishlist insert" on public.wishlist_items;
create policy "Guest wishlist insert" on public.wishlist_items
  for insert to anon, authenticated with check (length(session_id) > 0);

drop policy if exists "Guest wishlist delete" on public.wishlist_items;
create policy "Guest wishlist delete" on public.wishlist_items
  for delete to anon, authenticated using (length(session_id) > 0);

drop policy if exists "Guest orders insert" on public.orders;
create policy "Guest orders insert" on public.orders
  for insert to anon, authenticated with check (total_amount >= 0 and length(customer_name) > 0);

drop policy if exists "Guest orders select" on public.orders;
create policy "Guest orders select" on public.orders
  for select to anon, authenticated using (true);

drop policy if exists "Guest order items insert" on public.order_items;
create policy "Guest order items insert" on public.order_items
  for insert to anon, authenticated with check (quantity > 0);

drop policy if exists "Guest order items select" on public.order_items;
create policy "Guest order items select" on public.order_items
  for select to anon, authenticated using (true);

drop policy if exists "Guest bookings insert" on public.eye_test_bookings;
create policy "Guest bookings insert" on public.eye_test_bookings
  for insert to anon, authenticated with check (length(full_name) > 0 and length(phone) > 0);

drop policy if exists "Guest bookings select" on public.eye_test_bookings;
create policy "Guest bookings select" on public.eye_test_bookings
  for select to anon, authenticated using (true);

-- ============================================================================
-- SEED DATA (Matches every item, brand, review & coupon in the UI designs)
-- ============================================================================

-- Seed Categories
insert into public.categories (slug, name, subtitle, image_url, display_order) values
  ('sunglasses', 'Sunglasses', '120+ Styles', 'https://images.unsplash.com/photo-1511499767150-a48a237f0083?auto=format&fit=crop&w=800&q=80', 1),
  ('eyeglasses', 'Eyeglasses', '150+ Styles', 'https://images.unsplash.com/photo-1574258495973-f010dfbb5371?auto=format&fit=crop&w=800&q=80', 2),
  ('contact-lenses', 'Contact Lenses', 'Daily & Monthly', 'https://images.unsplash.com/photo-1583394838336-acd977736f90?auto=format&fit=crop&w=800&q=80', 3),
  ('kids', 'Kids', 'Fun & Durable', 'https://images.unsplash.com/photo-1591076482161-42ce6da69f67?auto=format&fit=crop&w=800&q=80', 4)
on conflict (slug) do nothing;

-- Seed Brands
insert into public.brands (slug, name, tagline, styles_count, badge, category_tags, image_url, is_featured, display_order) values
  ('ray-ban', 'Ray-Ban', 'Iconic style since 1937. Timeless frames & legendary sunglasses.', '120+ Styles', 'BESTSELLER', '{"Sunglasses","Eyeglasses","Premium","Trending"}', 'https://images.unsplash.com/photo-1572635196237-14b3f281503f?auto=format&fit=crop&w=800&q=80', true, 1),
  ('oakley', 'OAKLEY', 'Performance eyewear engineered for sport & beyond.', '85+ Styles', 'TRENDING', '{"Sunglasses","Trending"}', 'https://images.unsplash.com/photo-1508296695146-257a814070b4?auto=format&fit=crop&w=800&q=80', true, 2),
  ('vogue', 'VOGUE', 'Fashion-forward frames designed for the modern you.', '95+ Styles', 'NEW', '{"Eyeglasses","Sunglasses","New Arrivals"}', 'https://images.unsplash.com/photo-1509695507497-903c140c43b0?auto=format&fit=crop&w=800&q=80', true, 3),
  ('titan-eyewear', 'TITAN EYEWEAR', 'Precision-crafted eyewear with contemporary appeal.', '110+ Styles', null, '{"Eyeglasses","Sunglasses"}', 'https://images.unsplash.com/photo-1577803645773-f96470509666?auto=format&fit=crop&w=800&q=80', true, 4),
  ('fastrack', 'Fastrack', 'Bold, youthful styles made to stand out every day.', '75+ Styles', null, '{"Sunglasses","Trending"}', 'https://images.unsplash.com/photo-1511499767150-a48a237f0083?auto=format&fit=crop&w=800&q=80', true, 5),
  ('carrera', 'Carrera', 'Racing heritage. Bold design. Unmistakable attitude.', '60+ Styles', 'NEW', '{"Sunglasses","New Arrivals"}', 'https://images.unsplash.com/photo-1572635196184-84e35138cf62?auto=format&fit=crop&w=800&q=80', true, 6),
  ('tom-ford', 'TOM FORD', 'Luxury craftsmanship with iconic sophistication.', '45+ Styles', null, '{"Sunglasses","Eyeglasses","Premium"}', 'https://images.unsplash.com/photo-1574258495973-f010dfbb5371?auto=format&fit=crop&w=800&q=80', true, 7),
  ('gucci', 'GUCCI', 'Timeless luxury and signature Italian elegance.', '40+ Styles', null, '{"Sunglasses","Eyeglasses","Premium","New Arrivals"}', 'https://images.unsplash.com/photo-1589782182703-2aaa69037b5b?auto=format&fit=crop&w=800&q=80', true, 8),
  ('prada', 'PRADA', 'Avant-garde Italian luxury sculpted in refined acetate.', '35+ Styles', null, '{"Sunglasses","Eyeglasses","Premium"}', 'https://images.unsplash.com/photo-1511499767150-a48a237f0083?auto=format&fit=crop&w=800&q=80', false, 9),
  ('persol', 'PERSOL', 'Handcrafted in Italy with signature Meflecto comfort.', '30+ Styles', null, '{"Sunglasses","Premium"}', 'https://images.unsplash.com/photo-1473496169904-658ba7c44d8a?auto=format&fit=crop&w=800&q=80', false, 10)
on conflict (slug) do nothing;

-- Seed Products
insert into public.products (
  sku, slug, brand_id, brand_name, name, model_code, subtitle, description,
  specifications, category, gender, frame_shape, frame_color,
  price, mrp, rating, review_count, sold_count_label, badge,
  in_stock, is_bestseller, is_featured, image_url, gallery_urls,
  lens_options, frame_sizes, frame_colors
) values
(
  'RB3025-00158', 'ray-ban-aviator-classic-rb3025',
  (select id from public.brands where slug = 'ray-ban'),
  'RAY-BAN', 'Aviator Classic', 'RB3025',
  'Timeless Gold Frame | Green G-15 Lens',
  'The iconic Aviator, originally designed in 1937 for pilots, features a timeless gold frame and signature green lenses that offer superior UV protection with unmatched style.',
  '{"Frame Material":"Gold-plated Metal","Lens Width":"58 mm","Bridge Width":"14 mm","Temple Length":"135 mm","UV Protection":"100% UVA/UVB","Origin":"Made in Italy"}'::jsonb,
  'Sunglasses', 'Men', 'Aviator', 'Gold',
  12990, 16990, 4.8, 324, '2k+ Sold', 'BESTSELLER',
  true, true, true,
  'https://images.unsplash.com/photo-1511499767150-a48a237f0083?auto=format&fit=crop&w=900&q=80',
  array[
    'https://images.unsplash.com/photo-1511499767150-a48a237f0083?auto=format&fit=crop&w=900&q=80',
    'https://images.unsplash.com/photo-1572635196237-14b3f281503f?auto=format&fit=crop&w=900&q=80',
    'https://images.unsplash.com/photo-1473496169904-658ba7c44d8a?auto=format&fit=crop&w=900&q=80',
    'https://images.unsplash.com/photo-1508296695146-257a814070b4?auto=format&fit=crop&w=900&q=80'
  ],
  '[{"name":"G-15 Green","tag":"Classic","hex":"#2E4234"},{"name":"Blue Mirror","tag":"Trending","hex":"#356B9A"},{"name":"Brown Classic","tag":"UV400","hex":"#7A4B2B"}]'::jsonb,
  array['Medium (58mm)', 'Large (62mm)', 'Small (55mm)'],
  '[{"name":"Forest Gold","hex":"#3B4D36"},{"name":"Arista Gold","hex":"#C8A96A"},{"name":"Brushed Silver","hex":"#B8BCC2"},{"name":"Matte Black","hex":"#1A1D24"}]'::jsonb
),
(
  'RB2140-90150', 'ray-ban-wayfarer-classic-rb2140',
  (select id from public.brands where slug = 'ray-ban'),
  'RAY-BAN', 'Wayfarer Classic RB2140', 'RB2140',
  'Black Acetate Frame | G-15 Green Lens',
  'The most recognizable style in the history of sunglasses. Since its initial design in 1952, Wayfarer Classic gained popularity among celebrities, musicians, artists and those with an impeccable fashion sense.',
  '{"Frame Material":"Polished Acetate","Lens Width":"50 mm","Bridge Width":"22 mm","Temple Length":"150 mm","UV Protection":"100% UVA/UVB","Origin":"Made in Italy"}'::jsonb,
  'Sunglasses', 'Unisex', 'Wayfarer', 'Black',
  11990, 14990, 4.7, 128, '1.8k+ Sold', 'BESTSELLER',
  true, true, true,
  'https://images.unsplash.com/photo-1572635196237-14b3f281503f?auto=format&fit=crop&w=900&q=80',
  array[
    'https://images.unsplash.com/photo-1572635196237-14b3f281503f?auto=format&fit=crop&w=900&q=80',
    'https://images.unsplash.com/photo-1511499767150-a48a237f0083?auto=format&fit=crop&w=900&q=80'
  ],
  '[{"name":"G-15 Green","tag":"Classic","hex":"#2E4234"},{"name":"Polarized Black","tag":"Glare Free","hex":"#1F242D"},{"name":"Brown Gradient","tag":"UV400","hex":"#7A4B2B"}]'::jsonb,
  array['Medium (50mm)', 'Large (54mm)', 'Small (48mm)'],
  '[{"name":"Polished Black","hex":"#181A20"},{"name":"Tortoise","hex":"#6B4423"},{"name":"Matte Havana","hex":"#8C6239"}]'::jsonb
),
(
  'TF5736B-052', 'tom-ford-ft5736-b-rectangle',
  (select id from public.brands where slug = 'tom-ford'),
  'TOM FORD', 'FT5736-B Rectangle', 'FT5736-B',
  'Tortoise Acetate | Blue-Block Clear Lens',
  'Refined rectangular eyeglasses crafted from hand-finished Italian acetate with signature Tom Ford gold T-temple detailing and blue-light filtering optical lenses.',
  '{"Frame Material":"Italian Mazzucchelli Acetate","Lens Width":"53 mm","Bridge Width":"18 mm","Temple Length":"145 mm","Lens Coating":"Blue-Light Block","Origin":"Made in Italy"}'::jsonb,
  'Eyeglasses', 'Men', 'Rectangle', 'Tortoise',
  24990, 29990, 4.9, 86, '950+ Sold', 'TRENDING',
  true, true, true,
  'https://images.unsplash.com/photo-1574258495973-f010dfbb5371?auto=format&fit=crop&w=900&q=80',
  array[
    'https://images.unsplash.com/photo-1574258495973-f010dfbb5371?auto=format&fit=crop&w=900&q=80',
    'https://images.unsplash.com/photo-1577803645773-f96470509666?auto=format&fit=crop&w=900&q=80'
  ],
  '[{"name":"Clear Blue-Block","tag":"Classic","hex":"#DCE6F2"},{"name":"Photochromic","tag":"Adaptive","hex":"#8D99AE"},{"name":"Anti-Reflective","tag":"HD Clarity","hex":"#E5E5E5"}]'::jsonb,
  array['Medium (53mm)', 'Large (56mm)', 'Small (50mm)'],
  '[{"name":"Dark Havana","hex":"#6B4423"},{"name":"Shiny Black","hex":"#1A1D24"},{"name":"Warm Gold","hex":"#C8A96A"}]'::jsonb
),
(
  'GG1158-001', 'gucci-gg1158-round-gold',
  (select id from public.brands where slug = 'gucci'),
  'GUCCI', 'GG1158 Round Gold', 'GG1158',
  'Ultra-Thin Gold Metal | Optical Clear Lens',
  'Minimalist Italian luxury in featherlight brushed gold titanium-alloy wireframes, finished with subtle interlocking GG temple accents.',
  '{"Frame Material":"Brushed Gold Metal","Lens Width":"51 mm","Bridge Width":"20 mm","Temple Length":"145 mm","Weight":"16 grams","Origin":"Made in Japan"}'::jsonb,
  'Eyeglasses', 'Women', 'Round', 'Gold',
  21990, 26990, 4.8, 74, '620+ Sold', 'NEW',
  true, true, true,
  'https://images.unsplash.com/photo-1589782182703-2aaa69037b5b?auto=format&fit=crop&w=900&q=80',
  array[
    'https://images.unsplash.com/photo-1589782182703-2aaa69037b5b?auto=format&fit=crop&w=900&q=80',
    'https://images.unsplash.com/photo-1509695507497-903c140c43b0?auto=format&fit=crop&w=900&q=80'
  ],
  '[{"name":"Clear Optical","tag":"Classic","hex":"#E9EEF5"},{"name":"Blue Cut Pro","tag":"Screen Safe","hex":"#C7DBEE"},{"name":"Warm Tint","tag":"Fashion","hex":"#E3C79E"}]'::jsonb,
  array['Medium (51mm)', 'Small (48mm)', 'Large (54mm)'],
  '[{"name":"Light Gold","hex":"#D4AF6A"},{"name":"Rose Gold","hex":"#C98E7E"},{"name":"Silver","hex":"#BFC3CA"}]'::jsonb
),
(
  'OO9102-01', 'oakley-holbrook-oo9102',
  (select id from public.brands where slug = 'oakley'),
  'OAKLEY', 'Holbrook OO9102', 'OO9102',
  'Matte Black O-Matter | Prizm Grey Lens',
  'Holbrook is a timeless, classic design fused with modern Oakley technology. Featuring metal rivets, Oakley icons, and Prizm lens clarity.',
  '{"Frame Material":"Lightweight O-Matter","Lens Width":"57 mm","Bridge Width":"18 mm","Temple Length":"137 mm","Lens Tech":"Prizm Polarized","Origin":"USA Engineered"}'::jsonb,
  'Sunglasses', 'Men', 'Wayfarer', 'Black',
  13990, 16990, 4.7, 112, '1.4k+ Sold', 'BESTSELLER',
  true, true, true,
  'https://images.unsplash.com/photo-1508296695146-257a814070b4?auto=format&fit=crop&w=900&q=80',
  array[
    'https://images.unsplash.com/photo-1508296695146-257a814070b4?auto=format&fit=crop&w=900&q=80'
  ],
  '[{"name":"Prizm Black","tag":"Sport","hex":"#212529"},{"name":"Prizm Sapphire","tag":"Trending","hex":"#2B6CB0"},{"name":"Prizm Ruby","tag":"High Contrast","hex":"#B83227"}]'::jsonb,
  array['Medium (57mm)', 'Large (59mm)'],
  '[{"name":"Matte Black","hex":"#1A1D24"},{"name":"Smoke Grey","hex":"#5B616E"}]'::jsonb
),
(
  'PR17WS-1AB', 'prada-pr17ws-cat-eye',
  (select id from public.brands where slug = 'prada'),
  'PRADA', 'PR17WS Cat Eye Black', 'PR17WS',
  'Sculpted Black Acetate | Dark Grey Lens',
  'Architectural low-profile cat-eye silhouette with bold beveled temples and the iconic Prada Milano lettermark.',
  '{"Frame Material":"Heavyweight Acetate","Lens Width":"49 mm","Bridge Width":"20 mm","Temple Length":"145 mm","UV Protection":"100% UVA/UVB","Origin":"Made in Italy"}'::jsonb,
  'Sunglasses', 'Women', 'Cat Eye', 'Black',
  19990, 24990, 4.6, 58, '540+ Sold', null,
  true, false, true,
  'https://images.unsplash.com/photo-1509695507497-903c140c43b0?auto=format&fit=crop&w=900&q=80',
  array['https://images.unsplash.com/photo-1509695507497-903c140c43b0?auto=format&fit=crop&w=900&q=80'],
  '[{"name":"Dark Grey","tag":"Classic","hex":"#2E323B"},{"name":"Brown Tortoise","tag":"Warm","hex":"#6B4423"}]'::jsonb,
  array['Medium (49mm)', 'Large (52mm)'],
  '[{"name":"Glossy Black","hex":"#14161B"},{"name":"Havana","hex":"#7C502E"}]'::jsonb
),
(
  'TF54B-001', 'tom-ford-tf54-b-aviator',
  (select id from public.brands where slug = 'tom-ford'),
  'TOM FORD', 'TF54-B Aviator Black', 'TF54-B',
  'Matte Black Titanium | Polarized Smoke Lens',
  'Bold modern aviator featuring double-bridge architecture, polarized smoke lenses, and signature Tom Ford gold inlays.',
  '{"Frame Material":"Japanese Titanium","Lens Width":"59 mm","Bridge Width":"15 mm","Temple Length":"145 mm","UV Protection":"100% Polarized","Origin":"Made in Italy"}'::jsonb,
  'Sunglasses', 'Men', 'Aviator', 'Black',
  26990, 31990, 4.7, 67, '410+ Sold', null,
  true, false, true,
  'https://images.unsplash.com/photo-1572635196184-84e35138cf62?auto=format&fit=crop&w=900&q=80',
  array['https://images.unsplash.com/photo-1572635196184-84e35138cf62?auto=format&fit=crop&w=900&q=80'],
  '[{"name":"Polarized Smoke","tag":"Classic","hex":"#2D3138"},{"name":"G-15 Green","tag":"Heritage","hex":"#2E4234"}]'::jsonb,
  array['Medium (59mm)', 'Large (62mm)'],
  '[{"name":"Matte Black","hex":"#191C22"},{"name":"Gunmetal","hex":"#585F6B"}]'::jsonb
),
(
  'OO9013-C4', 'oakley-frogskins-oo9013',
  (select id from public.brands where slug = 'oakley'),
  'OAKLEY', 'Frogskins OO9013 Matte Black', 'OO9013',
  'Matte Black Frame | Prizm Grey Lens',
  'Pop-culture icon from the 1980s reimagined with ultra-lightweight durability and crisp Prizm colour enhancement.',
  '{"Frame Material":"O-Matter","Lens Width":"55 mm","Bridge Width":"17 mm","Temple Length":"139 mm","UV Protection":"Plutonite 100% UV","Origin":"USA Engineered"}'::jsonb,
  'Sunglasses', 'Unisex', 'Wayfarer', 'Black',
  11990, 14990, 4.6, 93, '870+ Sold', null,
  true, false, true,
  'https://images.unsplash.com/photo-1511499767150-a48a237f0083?auto=format&fit=crop&w=900&q=80',
  array['https://images.unsplash.com/photo-1511499767150-a48a237f0083?auto=format&fit=crop&w=900&q=80'],
  '[{"name":"Prizm Grey","tag":"Classic","hex":"#3A3F47"},{"name":"Blue Iridium","tag":"Trending","hex":"#2B6CB0"}]'::jsonb,
  array['Medium (55mm)', 'Small (52mm)'],
  '[{"name":"Matte Black","hex":"#1A1D24"},{"name":"Clear Smoke","hex":"#9DA3AE"}]'::jsonb
),
(
  'PO2720S-2431', 'persol-2720-s-havana',
  (select id from public.brands where slug = 'persol'),
  'PERSOL', '2720-S Havana', '2720-S',
  'Classic Havana Acetate | Crystal Green Lens',
  'Handcrafted in Turin with Persol''s patented Meflecto flexible stem system and Supreme Arrow hinges for timeless Italian cinema elegance.',
  '{"Frame Material":"Hand-Polished Acetate","Lens Width":"57 mm","Bridge Width":"16 mm","Temple Length":"145 mm","Lens Material":"Barberini Crystal","Origin":"Made in Italy"}'::jsonb,
  'Sunglasses', 'Men', 'Rectangle', 'Tortoise',
  18490, 21990, 4.7, 81, '510+ Sold', null,
  true, false, true,
  'https://images.unsplash.com/photo-1473496169904-658ba7c44d8a?auto=format&fit=crop&w=900&q=80',
  array['https://images.unsplash.com/photo-1473496169904-658ba7c44d8a?auto=format&fit=crop&w=900&q=80'],
  '[{"name":"Crystal Green","tag":"Classic","hex":"#2E4234"},{"name":"Polarized Brown","tag":"UV400","hex":"#7A4B2B"}]'::jsonb,
  array['Medium (57mm)', 'Large (60mm)'],
  '[{"name":"Havana","hex":"#7A4B2B"},{"name":"Black","hex":"#1A1D24"}]'::jsonb
),
(
  'ACUVUE-MOIST-30', 'acuvue-moist-daily-lenses-30',
  null,
  'ACUVUE', 'Moist Daily Lenses (30 Pack)', 'MOIST-30',
  'Contact Lenses • -2.50 / Base Curve 8.6',
  '1-Day Acuvue Moist daily disposable hydrogel contact lenses with LACREON technology that locks in moisture for up to 20 hours of comfortable wear.',
  '{"Pack Size":"30 Daily Lenses","Base Curve":"8.6 mm","Diameter":"14.2 mm","Water Content":"58%","UV Blocking":"Class 2 UV Blocker"}'::jsonb,
  'Contact Lenses', 'Unisex', 'Round', 'Clear',
  1398, 1598, 4.9, 215, '3k+ Sold', 'BESTSELLER',
  true, false, true,
  'https://images.unsplash.com/photo-1583394838336-acd977736f90?auto=format&fit=crop&w=900&q=80',
  array['https://images.unsplash.com/photo-1583394838336-acd977736f90?auto=format&fit=crop&w=900&q=80'],
  '[{"name":"Power -2.50","tag":"Standard","hex":"#DCE6F2"},{"name":"Power -1.50","tag":"Standard","hex":"#DCE6F2"},{"name":"Zero Power","tag":"Plano","hex":"#EEF4FA"}]'::jsonb,
  array['Base Curve 8.5', 'Base Curve 8.6'],
  '[{"name":"Crystal Clear","hex":"#DDE7F0"}]'::jsonb
),
(
  'RB9060S-KIDS', 'ray-ban-junior-wayfarer-kids',
  (select id from public.brands where slug = 'ray-ban'),
  'RAY-BAN', 'Junior Izaz Kids Flex', 'RJ9060S',
  'Durable Kids Acetate | UV400 Impact-Resistant Lens',
  'Built for active young explorers with impact-resistant polycarbonate lenses, soft nose pads, and lightweight flexible hinges.',
  '{"Frame Material":"Bio-Nylon Flex","Lens Width":"46 mm","Bridge Width":"16 mm","Temple Length":"125 mm","Age Group":"6 - 12 Years"}'::jsonb,
  'Kids', 'Kids', 'Round', 'Tortoise',
  6490, 7990, 4.8, 64, '430+ Sold', 'NEW',
  true, false, true,
  'https://images.unsplash.com/photo-1591076482161-42ce6da69f67?auto=format&fit=crop&w=900&q=80',
  array['https://images.unsplash.com/photo-1591076482161-42ce6da69f67?auto=format&fit=crop&w=900&q=80'],
  '[{"name":"Blue Cut Kids","tag":"Screen Safe","hex":"#C7DBEE"},{"name":"Sun UV400","tag":"Outdoor","hex":"#356B9A"}]'::jsonb,
  array['Small (44mm)', 'Medium (46mm)'],
  '[{"name":"Amber Tortoise","hex":"#8C6239"},{"name":"Midnight Blue","hex":"#243B55"}]'::jsonb
)
on conflict (sku) do nothing;

-- Seed Coupons
insert into public.coupons (code, description, discount_percent, min_order_amount, max_discount, is_active) values
  ('ALCHEMY10', '10% off on orders above ₹10,000', 10, 10000, 10000, true),
  ('WELCOME5', '5% welcome privilege on any order', 5, 2000, 5000, true)
on conflict (code) do nothing;

-- Seed Reviews
insert into public.reviews (customer_name, city, rating, comment, avatar_url, source, is_featured) values
  ('Arjun Mehta', 'Bengaluru', 5, 'Best eyewear store in Bengaluru! Genuine brands, beautiful collection and the staff helped me find the perfect pair.', 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=200&q=80', 'Google', true),
  ('Priya Sharma', 'Bengaluru', 5, 'Loved the premium experience. My eye test was thorough and my Tom Ford sunglasses arrived beautifully packed. Highly recommended!', 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=200&q=80', 'Google', true),
  ('Rahul Sharma', 'Bengaluru', 5, 'Exceptional optometrist consultation and curated European frames you rarely see elsewhere. Seamless store & online service.', 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=200&q=80', 'Google', true),
  ('Rahul Verma', 'Bengaluru', 5, 'From Ray-Ban to Dior, everything is 100% original. Alchemy is now my go-to for luxury eyewear and expert care.', 'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?auto=format&fit=crop&w=200&q=80', 'Google', true)
on conflict do nothing;

-- Force PostgREST schema cache reload so REST API sees all tables immediately
notify pgrst, 'reload schema';
