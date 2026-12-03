# Lokma (لقمة)

Egyptian food, drinks and table-booking app. Flutter, Arabic (RTL) and English, light and dark mode.
University practical project. Demo only: all data (cart, orders, bookings, favorites, addresses) is stored locally on the device. Nothing is sent to a restaurant and no payment is made.

## Features
- Splash, onboarding, local sign-in or guest
- 129 dishes in 12 categories, 10 restaurants, prices in EGP
- Search, category filters, veggie filter, sort by rating, price or time
- Item page with sizes, extras, notes; cart with swipe to delete; promo code `LOKMA10`
- Checkout, animated order confirmation, live order tracking
- Table booking (restaurant, date, time, guests, seating) with a QR-style ticket, cancel booking
- Favorites, addresses, profile, language switch, dark mode

## Run
```
flutter pub get
flutter run
flutter build apk --release
flutter build web --release
```
Colors from the original Lokma Figma: red #EF2A39, light red #FB7979, cream #FAF6F6.
Photos: see PHOTO_CREDITS.md.
