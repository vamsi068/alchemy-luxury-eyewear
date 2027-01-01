# Alchemy Luxury Eyewear

Luxury eyewear e-commerce storefront & complimentary eye test booking platform built with **Flutter** and **Supabase**.

- **Live Website (GitHub Pages):** https://vamsi068.github.io/alchemy-luxury-eyewear/

## Features
- **Unified Header & Footer** across all 7 screens (Top Utility Bar, Luxury Navigation Bar with Search, Wishlist & live Cart badge, 4-column Footer).
- **7 Complete Pages:** Home, Collections (with Sunglasses/Eyeglasses filters), Product Detail, Brands, About Us, Contact & Book Eye Test, and Cart & Checkout.
- **Supabase Backend:** Powered by Supabase PostgREST (`categories`, `brands`, `products`, `coupons`, `reviews`, `cart_items`, `wishlist_items`, `orders`, `order_items`, `eye_test_bookings`).

## Supabase Setup
1. Open your Supabase Dashboard → **SQL Editor**.
2. Paste and run [`supabase/schema.sql`](supabase/schema.sql).

## Local Development
```bash
flutter pub get
flutter run -d chrome
```

## GitHub Pages Deployment
- Automatic deployment workflow is configured in [`.github/workflows/deploy-pages.yml`](.github/workflows/deploy-pages.yml).
- Pre-built web output is also available in `docs/` (`--base-href "/alchemy-luxury-eyewear/"`).
