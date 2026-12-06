# TaskFlow – Smart Personal Workspace

Hệ thống quản lý công việc và nâng cao năng suất cá nhân đa nền tảng, viết bằng **Flutter** cho **Web**, **Android** và **iOS**, đồng bộ qua **Firebase**.

> Đồ án môn Lập trình di động · Flutter · Material 3 · MVVM · Riverpod · GoRouter · Repository Pattern

---

## 0. Video demo (quay trên điện thoại)

[![TaskFlow demo](docs/demo/poster.png)](docs/demo/taskflow_demo_mobile.mp4)

**`docs/demo/taskflow_demo_mobile.mp4`** · 1 phút 15 giây · 1080×1920 (dọc, đúng tỉ lệ điện thoại) · có phụ đề tiếng Việt.

Video đi qua **toàn bộ 12 màn hình** theo đúng thứ tự sử dụng thật trên iPhone:
đăng nhập Google → tổng quan → công việc → dự án → kanban → lịch → pomodoro →
thống kê → ghi chú (dán sticker) → thông báo → cài đặt (đổi dark mode) → tổng quan dark.

- Kịch bản chi tiết, phụ đề và lời bình: **`docs/demo/demo_script.md`**
- Ảnh từng màn hình (1170×2532): **`docs/screens/mobile/`**
- Tài khoản demo: **Nguyễn Phú Quốc** · `phuquoc@taskflow.app`

---

## 1. Tính năng đã triển khai (V1.0)

| # | Màn hình | Nội dung |
|---|---|---|
| 1 | Đăng nhập | Google sign-in qua Firebase Auth, badge trạng thái cloud/demo, xử lý lỗi & huỷ |
| 2 | Dashboard | 8 chỉ số KPI, biểu đồ hiệu suất 7 ngày, việc ưu tiên, tiến độ dự án |
| 3 | My Tasks | Thêm/sửa/xóa, 11 thuộc tính công việc, công việc con, 6 bộ lọc, tìm kiếm |
| 4 | Projects | Danh sách dự án + tiến độ tự động, tạo/sửa/xóa, trang chi tiết dự án |
| 5 | Kanban | 4 cột, kéo–thả để đổi trạng thái, cập nhật tức thời |
| 6 | Calendar | Xem tháng/tuần/ngày, chấm sự kiện, thêm việc trực tiếp theo ngày |
| 7 | Pomodoro | Tập trung/nghỉ ngắn/nghỉ dài, chọn công việc, lưu lịch sử phiên |
| 8 | Analytics | Tỷ lệ hoàn thành, việc theo ngày, thời gian tập trung, hiệu suất dự án, heatmap, streak, tỷ lệ quá hạn |
| 9 | Notes | Ghi chú màu, ghim, tìm kiếm, sửa/xóa, **dán sticker** (20 mẫu) và **đính kèm ảnh** |
| 10 | Notifications | Trung tâm thông báo, đánh dấu đã đọc, xóa |
| 11 | Settings | Hồ sơ, sáng/tối, Việt/Anh, nhắc nhở, thời lượng Pomodoro, reset dữ liệu, đăng xuất |
| 12 | Search | Tìm kiếm hợp nhất công việc / dự án / ghi chú |

Ngoài ra: responsive 3 mức (điện thoại – tablet – web), animation chuyển màn hình, dark mode, đa ngôn ngữ, offline-first.

### Ảnh giao diện

| Dashboard | Kanban | Analytics |
|---|---|---|
| ![Dashboard](docs/screens/02_dashboard.png) | ![Kanban](docs/screens/05_kanban.png) | ![Analytics](docs/screens/08_analytics.png) |

| Calendar | Pomodoro | Notes |
|---|---|---|
| ![Calendar](docs/screens/06_calendar.png) | ![Pomodoro](docs/screens/07_pomodoro.png) | ![Notes](docs/screens/09_notes.png) |

| My Tasks | Task editor | Mobile (dark) |
|---|---|---|
| ![Tasks](docs/screens/03_tasks.png) | ![Editor](docs/screens/13_task_editor.png) | ![Mobile](docs/screens/16_mobile_dashboard.png) |

| Notes + sticker | Note editor (sticker & ảnh) |
|---|---|
| ![Notes](docs/screens/09_notes.png) | ![Note editor](docs/screens/20_note_editor.png) |

### Giao diện điện thoại (dùng trong video demo)

| Đăng nhập | Tổng quan | Công việc |
|---|---|---|
| ![Login](docs/screens/mobile/01_login.png) | ![Dashboard](docs/screens/mobile/02_dashboard.png) | ![Tasks](docs/screens/mobile/03_tasks.png) |

| Dự án | Kanban | Lịch |
|---|---|---|
| ![Projects](docs/screens/mobile/04_projects.png) | ![Kanban](docs/screens/mobile/06_kanban.png) | ![Calendar](docs/screens/mobile/07_calendar.png) |

| Pomodoro | Thống kê | Ghi chú + sticker |
|---|---|---|
| ![Pomodoro](docs/screens/mobile/08_pomodoro.png) | ![Analytics](docs/screens/mobile/09_analytics.png) | ![Notes](docs/screens/mobile/11_note_sticker.png) |

| Thông báo | Cài đặt (dark) | Tổng quan (dark) |
|---|---|---|
| ![Notifications](docs/screens/mobile/12_notifications.png) | ![Settings](docs/screens/mobile/13_settings_dark.png) | ![Dashboard dark](docs/screens/mobile/14_dashboard_dark.png) |

Xem thêm `docs/screens/` (đăng nhập, cài đặt, giao diện tiếng Anh, dashboard dark mode).

## 2. Kiến trúc

```
lib/
├── main.dart                 # khởi tạo LocalStore + ProviderScope
├── app.dart                  # MaterialApp.router, theme, locale
├── core/
│   ├── theme/app_theme.dart      # Material 3 light/dark, palette
│   └── utils/                    # date helpers, id generator
├── domain/                   # KHÔNG phụ thuộc Flutter UI
│   ├── models/                   # Task, Project, Note, FocusSession, ...
│   ├── repositories/             # interface của Repository Pattern
│   └── services/                 # ProductivityService (pure functions)
├── data/
│   ├── local/                    # LocalStore (SharedPreferences) + impl
│   ├── firebase/                 # Auth Google + 6 repository Firestore + seeder
│   └── providers.dart            # DI bằng Riverpod (tự chọn local / Firestore)
├── firebase_options.dart         # config do `flutterfire configure` sinh ra
├── firebase/                     # bootstrap + đọc config + client ID
├── l10n/                     # app_en.arb / app_vi.arb (gen-l10n)
└── presentation/
    ├── auth/ dashboard/ tasks/ projects/ kanban/ calendar/
    ├── focus/ analytics/ notes/ notifications/ settings/ search/
    ├── common/                   # widget dùng chung, chart, formatter
    ├── shell/app_shell.dart      # sidebar web / bottom nav mobile
    └── router/                   # GoRouter + typed routes
```

Luồng dữ liệu: **View → ViewModel (Riverpod Notifier) → Repository → LocalStore | Firestore**.

View không bao giờ đọc storage trực tiếp. `data/providers.dart` là nơi **duy nhất** quyết định backend:

```dart
final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  final uid = ref.watch(currentUidProvider);          // null khi demo
  return uid == null
      ? LocalTaskRepository(ref.watch(localStoreProvider))
      : FirestoreTaskRepository(db: FirebaseFirestore.instance, uid: uid);
});
```

Đăng nhập/đăng xuất làm `uid` đổi → toàn bộ repository rebuild → mọi ViewModel tự
nạp lại dữ liệu của đúng tài khoản.

### Type-safe navigation

Không dùng chuỗi rời rạc, mỗi màn hình có một route object:

```dart
context.go(const ProjectDetailRoute(id: project.id).location);
```

`AppRoute` là `sealed class` nên compiler kiểm tra được tham số và tên route.

## 3. Công nghệ

| Thành phần | Lựa chọn |
|---|---|
| UI | Flutter 3.47, Material 3 |
| Kiến trúc | MVVM + Repository Pattern |
| State / DI | Riverpod 2.6 (`Notifier`, `Provider`) |
| Navigation | GoRouter 15 + typed routes |
| Biểu đồ | fl_chart 0.70 |
| Ảnh trong ghi chú | image_picker 1.2 (nén 800px, lưu base64) |
| Lịch | table_calendar 3.3 |
| Backend | Firebase Auth + Cloud Firestore (tự fallback về local) |
| Đăng nhập | Google Sign-In 7 (native) + popup web + OAuth fallback |
| Lưu trữ offline | shared_preferences (JSON) |
| Đa ngôn ngữ | flutter_localizations + gen-l10n (ARB) |
| Test | flutter_test + mocktail |

## 4. Chạy dự án

```bash
cd taskflow
flutter pub get

# Web (Chrome)
flutter run -d chrome

# Android (cần máy thật/emulator)
flutter run -d <device-id>

# iOS (chỉ build được trên macOS)
flutter run -d <iphone-id>

# Build
flutter build web --release
flutter build apk --release
flutter build ipa --release        # macOS + Xcode
```

App khởi động ở **demo mode** nếu chưa có `firebase_options.dart` thật. Nối
Firebase xong là tự chuyển sang cloud — xem `docs/firebase_integration.md`.

Lần chạy đầu tiên app tự seed dữ liệu demo (5 dự án, 23 công việc, 4 ghi chú, 18 phiên tập trung) để mọi màn hình có nội dung ngay.

## 5. Kiểm thử

```bash
flutter analyze   # 0 issue
flutter test      # 35 test pass
```

| Loại | Số lượng | Nội dung |
|---|---|---|
| Unit test | 27 | công thức tiến độ, tỷ lệ hoàn thành, streak, heatmap, serialization, repository, auth, date helpers, model sticker/ảnh |
| Widget test | 8 | đăng nhập, luồng login → dashboard, dashboard KPI, 4 cột Kanban, StickerView, NoteImageView (data URI + fallback), StickerSelector |

## 6. Đối chiếu yêu cầu bài tập

| Yêu cầu | TaskFlow |
|---|---|
| ≥ 5 màn hình | 12 màn hình |
| Material 3 | `ThemeData(useMaterial3: true)` + seed color scheme |
| Type-safe navigation | GoRouter + sealed `AppRoute` |
| MVVM | `presentation/*/*_view_model.dart` |
| Reactive state | Riverpod `Notifier` |
| Repository pattern | `domain/repositories` + `data/local` |
| DI | `data/providers.dart` |
| Remote database | Cloud Firestore, 6 collection, realtime `snapshots()`, Security Rules |
| Offline | Toàn bộ dữ liệu lưu local, hoạt động không cần mạng |
| Cloud storage | `storage.rules` sẵn sàng; app mới lưu tên tệp |
| Notification | Trung tâm thông báo + nhắc hạn/Pomodoro (in-app) |
| ≥ 3 unit test | 27 |
| ≥ 1 UI test | 8 |
| CI | `.github/workflows/flutter.yml` |
| Hai ngôn ngữ | Tiếng Việt / English, đổi trong Settings |
| Animation | `CustomTransitionPage` fade+slide, `AnimatedContainer`, `AnimatedSwitcher` |
| Tablet / responsive | 3 breakpoint: <760, 760–1180, >1180 |
| Website | `flutter build web` + Firebase Hosting |

## 7. Chế độ demo và Firebase

App có **hai backend** và tự chọn lúc khởi động:

| Điều kiện | Backend | Dữ liệu |
|---|---|---|
| `lib/firebase_options.dart` còn placeholder `PASTE_ME` | `Local*Repository` | `SharedPreferences`, seed sẵn demo |
| Đã chạy `flutterfire configure` | `Firestore*Repository` | `users/{uid}/...`, realtime |

`main()` gọi `FirebaseBootstrap.initialize()`; nếu thiếu config hoặc lỗi mạng thì
**không crash** mà rơi về demo mode. Màn hình login hiện badge tương ứng
(“Đã kết nối Firebase” / “Chế độ demo”).

Đăng nhập Google có 3 luồng tự chọn: popup (web) → native sheet
(`google_sign_in`) → OAuth trình duyệt (`signInWithProvider`) nếu native chưa cấu
hình. Nhờ vậy app không bao giờ bị chặn vì thiếu `GoogleService-Info.plist`.

Hướng dẫn đầy đủ: **`docs/firebase_integration.md`** (gồm cả cách test trên iPhone
khi chỉ có iPhone).

> **Đang cấu hình lần đầu?** Làm theo **`SETUP.md`** — checklist 3 bước cho project
> `fina-c0728`, kèm cách kiểm tra đã kết nối hay chưa (Settings → Giới thiệu →
> Đồng bộ đám mây).

### Firestore

```
users/{uid}
  ├─ tasks / projects / notes / focus_sessions / notifications
  └─ settings/preferences
```

Rules: chỉ chủ tài khoản đọc/ghi được subtree của mình (`firestore.rules`).
Deploy: `firebase deploy --only firestore:rules,storage,hosting`.

## 8. Ký APK/AAB (Android release)

```bash
keytool -genkey -v -keystore ~/taskflow-upload.jks -keyalg RSA \
        -keysize 2048 -validity 10000 -alias upload

# android/key.properties
# storePassword=...
# keyPassword=...
# keyAlias=upload
# storeFile=../taskflow-upload.jks

flutter build appbundle --release
flutter build apk --release
```

## 9. Phân chia giai đoạn

| Phase | Nội dung | Trạng thái |
|---|---|---|
| 1 | Khởi tạo Flutter, MVVM, DI, router | ✅ |
| 2 | Authentication | ✅ Google qua Firebase (cần config project) |
| 3 | Task + Project CRUD | ✅ |
| 4 | Dashboard + Kanban | ✅ |
| 5 | Calendar + Notification | ✅ (in-app) |
| 6 | Pomodoro + Notes | ✅ |
| 7 | Analytics | ✅ |
| 8 | Offline + đồng bộ | ✅ offline local + Firestore realtime |
| 9 | Responsive web/mobile/tablet | ✅ |
| 10 | Đa ngôn ngữ, dark mode, animation | ✅ |
| 11 | Testing + CI | ✅ 35 test + CI + Security Rules |
| 12 | Deploy + APK/AAB + demo video | ✅ video demo mobile; APK/AAB cần keystore, hosting cần `firebase login` |

## 10. Hạn chế đã biết

- Cần chạy `flutterfire configure` với project Firebase **của bạn** thì cloud mới bật (xem `docs/firebase_integration.md`).
- Push notification (FCM) chưa bật; hiện dùng thông báo trong app.
- Đính kèm tệp của **công việc** mới lưu **tên tệp**, chưa upload lên Cloud Storage (rules đã sẵn sàng).
- Ảnh trong **ghi chú** được nén còn tối đa 800px và lưu inline dạng base64 (giới hạn 600 KB/ảnh) để không cần Storage; đổi sang Firebase Storage khi có nhu cầu nhiều ảnh.
- Build iOS cần macOS; trên Windows chỉ build được web + Android.
- Kanban kéo–thả dùng long-press drag (phù hợp cả web và mobile).
