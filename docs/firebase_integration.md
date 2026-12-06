# Kết nối Firebase — TaskFlow

Tài liệu này mô tả **chính xác** những gì đã được viết trong code, và những gì
bạn phải làm trên Firebase Console (những việc chỉ bạn làm được vì cần tài khoản
Google của bạn).

---

## 1. Code đã có gì

| Thành phần | Trạng thái | File |
|---|---|---|
| Khởi tạo Firebase, tự fallback khi chưa cấu hình | ✅ Xong | `lib/firebase/firebase_bootstrap.dart` |
| Đọc/kiểm tra `firebase_options.dart` | ✅ Xong | `lib/firebase/firebase_config.dart` |
| Đăng nhập Google (web + iOS + Android) | ✅ Xong | `lib/data/firebase/firebase_auth_repository.dart` |
| Đăng xuất, theo dõi `authStateChanges()` | ✅ Xong | nt |
| 6 repository Firestore (tasks, projects, notes, focus, notifications, settings) | ✅ Xong | `lib/data/firebase/firestore_repositories.dart` |
| Realtime: mọi màn hình tự cập nhật khi dữ liệu đổi | ✅ Xong | các `*_view_model.dart` |
| Tự tạo `users/{uid}` + seed dữ liệu demo lần đầu đăng nhập | ✅ Xong | `lib/data/firebase/firestore_seeder.dart` |
| Security Rules | ✅ Xong | `firestore.rules`, `storage.rules` |
| Cấu hình Hosting | ✅ Xong | `firebase.json` |
| **Giá trị project thật** | ❌ **Bạn phải điền** | `lib/firebase_options.dart` |
| **Bật Google provider trên Console** | ❌ **Bạn phải bấm** | Firebase Console |

Điểm quan trọng: **app không bị chặn nếu chưa có Firebase.** Nếu
`firebase_options.dart` còn là template, app chạy ở *demo mode* (lưu
`SharedPreferences`) và mọi màn hình vẫn hoạt động. Điền config xong là nó tự
chuyển sang cloud, không cần sửa dòng code nào.

---

## 2. Setup 15 phút

### Bước 1 — Tạo project Firebase

1. https://console.firebase.google.com → **Add project**
2. Tên: `taskflow` (hoặc gì cũng được). Có thể tắt Google Analytics cho nhanh.

### Bước 2 — Bật đăng nhập Google

**Authentication → Get started → Sign-in method → Google → Enable**

- Chọn *Project support email*.
- Bấm **Save**.

Đây là bước duy nhất không thể làm hộ bạn. Nếu bỏ qua, đăng nhập sẽ trả về lỗi
`operation-not-allowed`.

### Bước 3 — Tạo Firestore

**Firestore Database → Create database → Start in production mode → chọn region
`asia-southeast1` (Singapore)** cho gần Việt Nam.

Sau đó deploy rules ở Bước 5 (production mode sẽ chặn hết cho tới khi có rules).

### Bước 4 — Nối Flutter vào project

Chạy trong thư mục `taskflow/`:

```bash
dart pub global activate flutterfire_cli
flutterfire configure --platforms=android,ios,web
```

Chọn project vừa tạo. Lệnh này sẽ:

- **ghi đè** `lib/firebase_options.dart` bằng giá trị thật (đúng class
  `DefaultFirebaseOptions` mà code đang dùng — không cần sửa gì),
- tạo `android/app/google-services.json`,
- tạo `ios/Runner/GoogleService-Info.plist`,
- thêm plugin `google-services` vào Gradle.

Kiểm tra lại:

```bash
flutter run -d chrome
```

Màn hình login phải hiện badge **“Đã kết nối Firebase”** (xanh) thay vì
“Chế độ demo”. Bấm Google → chọn tài khoản → vào Dashboard.

### Bước 4b — Nếu `flutterfire` lỗi, điền tay (5 phút)

CLI đôi khi fail trên Windows (thiếu Node, proxy...). Không sao — mở
`lib/firebase_options.dart` và thay các giá trị `PASTE_ME` bằng số thật.

Lấy ở **Project settings → General → Your apps → chọn app → SDK setup and
configuration → Config**:

| Trường trong file | Giá trị trên Console |
|---|---|
| `apiKey` | `apiKey` |
| `appId` (web) | `appId` của Web app (`1:...:web:...`) |
| `appId` (android/ios) | `mobilesdk_app_id` / `GOOGLE_APP_ID` |
| `messagingSenderId` | `messagingSenderId` / `GCM_SENDER_ID` |
| `projectId` | `projectId` |
| `authDomain` | `<projectId>.firebaseapp.com` |
| `storageBucket` | `<projectId>.appspot.com` |

Điền xong chạy lại app là được.

> Vì app truyền `FirebaseOptions` trực tiếp bằng Dart, bạn **không cần**
> `google-services.json` hay `GoogleService-Info.plist` để Firebase hoạt động.
> Hai file đó chỉ cần nếu dùng Google Sign-In native (xem mục 4).

### Bước 5 — Deploy rules

```bash
npm i -g firebase-tools
firebase login
firebase use --add            # chọn project của bạn
firebase deploy --only firestore:rules,storage
```

---

## 3. Chạy trên iPhone — bạn chỉ có iPhone

Đây là phần quan trọng nhất với trường hợp của bạn. Có 3 đường, xếp theo độ dễ.

### Đường A — Web trên Safari (khuyên dùng, làm được ngay hôm nay)

Flutter Web chạy tốt trên Safari iOS, và đây là cách duy nhất **không cần máy
Mac**.

```bash
flutter build web --release
firebase deploy --only hosting
```

Firebase in ra URL dạng `https://taskflow-xxxx.web.app`. Mở URL đó bằng Safari
trên iPhone → **Share → Add to Home Screen** là bạn có icon như app thật.

Ưu điểm:

- Không cần Mac, không cần Apple Developer.
- Google Sign-In dùng popup, domain `*.web.app` **đã được Firebase tự thêm** vào
  *Authorized domains* nên đăng nhập chạy ngay.
- Sửa code → deploy 30 giây → tải lại là thấy.

Hạn chế: không phải app native (không có push notification, không có icon ở
App Store). Với đồ án thì hoàn toàn ổn — và bạn vẫn có APK/AAB cho Android.

> Nếu deploy hosting báo lỗi `Hosting site not found`, chạy
> `firebase hosting:sites:create <tên-site>` rồi deploy lại.

### Đường B — Build iOS thật, cần một máy Mac

Windows **không build được iOS**. Cần Mac (của bạn, phòng lab, hoặc thuê theo
giờ) với Xcode:

```bash
flutter build ios --release
open ios/Runner.xcworkspace
```

Trong Xcode:

1. Chọn target **Runner → Signing & Capabilities**.
2. Tick *Automatically manage signing*, chọn Apple ID của bạn (Apple ID miễn phí
   cũng được, app hết hạn sau 7 ngày).
3. Đổi **Bundle Identifier** cho khớp với cái bạn đã đăng ký trong Firebase
   (mặc định `com.taskflow.taskflow`).
4. Cắm iPhone → chọn thiết bị → **Run** (⌘R).
5. Trên iPhone: **Settings → General → VPN & Device Management → Trust** profile
   của bạn.

Nếu dùng Google Sign-In native (không phải popup), cần thêm URL scheme — xem
comment trong `ios/Runner/Info.plist`.

### Đường C — Cloud Mac (Codemagic / GitHub Actions)

Nếu không mượn được Mac: **Codemagic** có free tier 500 phút/tháng, build iOS
trên máy Mac của họ.

1. Đẩy repo lên GitHub.
2. codemagic.io → Add application → chọn repo.
3. Chọn workflow **iOS**.
4. Cần **App Store Connect API key** (tài khoản Developer trả phí 99$) để ký và
   đẩy lên TestFlight, hoặc **Firebase App Distribution** để gửi bản build cho
   chính bạn.

Đường này nhiều bước nhất; chỉ nên làm nếu bạn thực sự cần file `.ipa`.

---

## 4. Kiến trúc sau khi nối Firebase

```
main()
 ├─ FirebaseBootstrap.initialize()
 │    ├─ chưa có config  → FirebaseMode.demo
 │    ├─ có config       → Firebase.initializeApp() → FirebaseMode.cloud
 │    └─ lỗi mạng/key    → FirebaseMode.error  (vẫn chạy local)
 └─ ProviderScope(overrides: [firebaseStatusProvider, localStoreProvider])

data/providers.dart
 ├─ isCloudProvider        = status.isCloud
 ├─ currentUidProvider     = authViewModel?.id   (null khi demo/chưa login)
 └─ xxxRepositoryProvider  = uid == null ? LocalXxxRepository
                                          : FirestoreXxxRepository(uid)
```

Vì repository được chọn theo `uid`, **đăng nhập/đăng xuất là toàn bộ tầng dữ
liệu tự rebuild** — không cần gọi `invalidate` thủ công.

### Cấu trúc Firestore

```
users/{uid}
  ├─ displayName, email, photoUrl, createdAt, lastLoginAt, seeded
  ├─ tasks/{taskId}
  ├─ projects/{projectId}
  ├─ notes/{noteId}
  ├─ focus_sessions/{sessionId}
  ├─ notifications/{notificationId}
  └─ settings/preferences
```

Mỗi collection có một listener `snapshots()` chạy nền và đổ vào cache trong bộ
nhớ. Nhờ vậy `readAll()` (API đồng bộ mà UI đang dùng) trả về ngay, còn
`watch()` vẫn stream realtime — mở 2 tab/2 máy sẽ thấy thay đổi tức thì.

### Đăng nhập Google: 3 luồng tự chọn

| Nền tảng | Cách chạy | Cần cấu hình gì |
|---|---|---|
| Web | `signInWithPopup` | Chỉ cần bật provider + domain hợp lệ |
| iOS/Android có client ID | `google_sign_in` native sheet | `GoogleService-Info.plist` + URL scheme (iOS) |
| iOS/Android thiếu client ID | `signInWithProvider` (mở browser) | Không cần gì thêm |

Luồng 3 là lý do app **vẫn đăng nhập được** ngay cả khi bạn quên plist. Muốn
dùng sheet native cho đẹp thì điền vào `lib/firebase/firebase_config.dart`:

```dart
class GoogleSignInConfig {
  static const String? iosClientId = '1234-abc.apps.googleusercontent.com';
  static const String? webClientId = '1234-abc.apps.googleusercontent.com';
}
```

Lấy ở **Firebase Console → Project settings → Your apps → Web app → Web client
ID**; iOS lấy `CLIENT_ID` trong `GoogleService-Info.plist`.

---

## 5. Xử lý lỗi thường gặp

| Triệu chứng | Nguyên nhân | Cách sửa |
|---|---|---|
| Badge vẫn “Chế độ demo” | `firebase_options.dart` còn `PASTE_ME` | Chạy `flutterfire configure` |
| `operation-not-allowed` | Chưa bật Google provider | Authentication → Sign-in method → Google → Enable |
| `unauthorized-domain` (web) | Domain chưa được phép | Authentication → Settings → Authorized domains → thêm domain |
| `popup-closed-by-user` | Bạn đóng cửa sổ Google | Không phải lỗi, app hiện “Đã huỷ đăng nhập” |
| `permission-denied` | Rules chưa deploy | `firebase deploy --only firestore:rules` |
| Dashboard trống sau login | Seed bị tắt | `FirebaseConfig.seedDemoDataOnFirstLogin = true` |
| iOS build lỗi `minimum platform` | Pod cũ | `cd ios && pod repo update && pod install` |
| Android build lỗi `google-services.json missing` | flutterfire chưa chạy | Chạy lại `flutterfire configure` |

---

## 6. Chưa làm (và lý do)

| Hạng mục | Trạng thái | Ghi chú |
|---|---|---|
| Upload tệp đính kèm lên Storage | Chưa | Cần thêm `file_picker`; rules đã sẵn sàng |
| Ảnh trong ghi chú | Có, lưu inline | Nén 800px, base64, tối đa 600 KB/ảnh để vừa giới hạn 1 MiB của Firestore |
| Sticker ghi chú | Có | 20 mẫu emoji + màu pastel, không cần asset, đồng bộ qua Firestore |
| FCM push notification | Chưa | Cần VAPID key (web) + APNs certificate (iOS) |
| Offline persistence trên web | Một phần | Firestore web tự cache; mobile bật mặc định |
| Google Calendar sync | Chưa | V3 trong bảng phân chia giai đoạn |
| Đồng bộ settings giữa thiết bị | Có | `users/{uid}/settings/preferences` |

> **Vì sao ảnh lưu base64 thay vì Storage?** Một ghi chú là một document, nên
> ảnh nằm luôn trong document đó thì mở note là có ảnh ngay, không cần thêm
> request, không cần cấu hình bucket, và offline vẫn xem được. Đổi lại mỗi ảnh
> bị giới hạn 600 KB. Khi cần nhiều ảnh/ảnh lớn, chuyển sang
> `FirebaseStorage` + lưu `downloadUrl` — `storage.rules` đã viết sẵn.

---

## 7. Chi phí

Gói **Spark (miễn phí)** của Firebase đủ dùng cho đồ án:

- Firestore: 50.000 reads + 20.000 writes / ngày
- Auth: không giới hạn với Google Sign-In
- Hosting: 10 GB bandwidth / tháng

Một người dùng bình thường tốn vài trăm reads/ngày → thoải mái.
