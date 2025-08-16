
# Delta Scan (com.delta.scan)

Flutter app for **Dispatching Orders** with 2 screens:
1) **Danh sách phiếu** (paging + search)
2) **Chi tiết phiếu** (hiển thị đầy đủ + quét barcode cho từng sản phẩm)

**API**
- `POST /api/DispatchingOrders/GetPaging` → `{ "items": [DispatchingOrder...], "total": 123 }`
- `POST /api/DispatchingOrders/GetById` → `DispatchingOrder`
- `POST /api/DispatchingProductsBarcode/Create` → wrapper with `item: { dispatchingProductID, barcode }`

**Auth**: `tokenKey` để trống (TODO) trong `lib/config/app_config.dart`.

## Setup
```bash
flutter create delta_scan
cd delta_scan
# Copy toàn bộ nội dung zip này vào project, ghi đè lib/ và pubspec.yaml
flutter pub get
flutter run -d android
```

**Android applicationId**: sửa `android/app/build.gradle` → `defaultConfig { applicationId "com.delta.scan" }`.
