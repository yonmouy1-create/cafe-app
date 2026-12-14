# Brew Café – Flutter app

Mobile app for the Laravel `cafe-api` backend, built from the Stitch design
(`stitch_brew_caf_mobile_app`): Menu, Product Detail, Your Order (cart),
Order Information (checkout) and Profile, plus sign in / register, My Orders and Favorites.
Design tokens (colors, Wix Madefor Display + Instrument Sans, radii, spacing) are in `lib/theme/app_theme.dart`.

## Run

1. Start the API: in `cafe-api` run `php artisan migrate:fresh --seed && php artisan serve --host=0.0.0.0`
2. Create the platform folders once (this repo only ships `lib/` + `pubspec.yaml`):
   ```bash
   flutter create . --project-name brew_cafe --platforms=android,ios
   flutter pub get
   ```
3. Android needs internet permission, and cleartext HTTP while developing.
   In `android/app/src/main/AndroidManifest.xml`:
   ```xml
   <uses-permission android:name="android.permission.INTERNET"/>
   <application android:usesCleartextTraffic="true" ...>
   ```
   (iOS: add `NSAppTransportSecurity > NSAllowsArbitraryLoads` to `Info.plist` for http during development.)
4. Run, pointing at the API:
   ```bash
   flutter run                                              # Chrome -> localhost:8000, Android emulator -> 10.0.2.2:8000
   flutter run --dart-define=API_BASE_URL=http://localhost:8000/api        # iOS simulator
   flutter run --dart-define=API_BASE_URL=http://192.168.1.20:8000/api     # real phone, your PC's LAN IP
   ```
Demo login: `maya.lin@brewcafe.co` / `password`.

## Structure (`lib/`)
- `config/` API base URL · `theme/` design tokens
- `models/` JSON models · `services/` `ApiClient` (Sanctum bearer token, Laravel error parsing) + `CafeApi` (one method per endpoint)
- `providers/` Auth, Menu, Cart, tab navigation (`provider` package)
- `screens/` and `widgets/` UI

| Screen | API |
|---|---|
| Menu | `GET /categories`, `GET /menu-items?category=&search=` |
| Product detail | `GET /menu-items/{id}`, `POST /menu-items/{id}/favorite`, `POST /cart` |
| Your Order | `GET /cart`, `PUT /cart/{id}`, `DELETE /cart/{id}` |
| Order Information | `POST /orders` |
| Profile / Edit / Orders / Favorites | `GET,PUT /me`, `GET /orders`, `POST /orders/{id}/cancel`, `GET /favorites` |
# https-github.com-yonmouy1-create-cafe-app
