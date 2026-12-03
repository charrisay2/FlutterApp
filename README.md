# TaskFlow – Smart Personal Workspace

Hệ thống quản lý công việc và nâng cao năng suất cá nhân đa nền tảng, viết bằng **Flutter** cho cả **Web** và **Mobile (Android)**.

> Đồ án môn Lập trình di động · Flutter · Material 3 · MVVM · Riverpod · GoRouter · Repository Pattern

---

## 1. Tính năng đã triển khai (V1.0)

| # | Màn hình | Nội dung |
|---|---|---|
| 1 | Đăng nhập | Google sign-in (chế độ demo), màn hình giới thiệu sản phẩm |
| 2 | Dashboard | 8 chỉ số KPI, biểu đồ hiệu suất 7 ngày, việc ưu tiên, tiến độ dự án |
| 3 | My Tasks | Thêm/sửa/xóa, 11 thuộc tính công việc, công việc con, 6 bộ lọc, tìm kiếm |
| 4 | Projects | Danh sách dự án + tiến độ tự động, tạo/sửa/xóa, trang chi tiết dự án |
| 5 | Kanban | 4 cột, kéo–thả để đổi trạng thái, cập nhật tức thời |
| 6 | Calendar | Xem tháng/tuần/ngày, chấm sự kiện, thêm việc trực tiếp theo ngày |
| 7 | Pomodoro | Tập trung/nghỉ ngắn/nghỉ dài, chọn công việc, lưu lịch sử phiên |
| 8 | Analytics | Tỷ lệ hoàn thành, việc theo ngày, thời gian tập trung, hiệu suất dự án, heatmap, streak, tỷ lệ quá hạn |
| 9 | Notes | Ghi chú màu, ghim, tìm kiếm, sửa/xóa |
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
│   └── providers.dart            # DI bằng Riverpod
├── l10n/                     # app_en.arb / app_vi.arb (gen-l10n)
└── presentation/
    ├── auth/ dashboard/ tasks/ projects/ kanban/ calendar/
    ├── focus/ analytics/ notes/ notifications/ settings/ search/
    ├── common/                   # widget dùng chung, chart, formatter
    ├── shell/app_shell.dart      # sidebar web / bottom nav mobile
    └── router/                   # GoRouter + typed routes
```

Luồng dữ liệu: **View → ViewModel (Riverpod Notifier) → Repository → LocalStore**.
View không bao giờ đọc storage trực tiếp, nên chỉ cần thay implementation repository là chuyển được sang Firebase/Supabase.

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
| Lịch | table_calendar 3.3 |
| Lưu trữ (demo) | shared_preferences (JSON) |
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

# Build
flutter build web --release
flutter build apk --release
```

Lần chạy đầu tiên app tự seed dữ liệu demo (5 dự án, 23 công việc, 4 ghi chú, 18 phiên tập trung) để mọi màn hình có nội dung ngay.

## 5. Kiểm thử

```bash
flutter analyze   # 0 issue
flutter test      # 27 test pass
```

| Loại | Số lượng | Nội dung |
|---|---|---|
| Unit test | 23 | công thức tiến độ, tỷ lệ hoàn thành, streak, heatmap, serialization, repository, auth, date helpers |
| Widget test | 4 | màn đăng nhập, luồng đăng nhập → dashboard, dashboard KPI, 4 cột Kanban |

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
| Remote database | Adapter Firestore sẵn sàng (`docs/firebase_integration.md`) |
| Offline | Toàn bộ dữ liệu lưu local, hoạt động không cần mạng |
| Cloud storage | Trường `attachmentName` + hướng dẫn Firebase Storage |
| Notification | Trung tâm thông báo + nhắc hạn/Pomodoro (in-app) |
| ≥ 3 unit test | 23 |
| ≥ 1 UI test | 4 |
| CI | `.github/workflows/flutter.yml` |
| Hai ngôn ngữ | Tiếng Việt / English, đổi trong Settings |
| Animation | `CustomTransitionPage` fade+slide, `AnimatedContainer`, `AnimatedSwitcher` |
| Tablet / responsive | 3 breakpoint: <760, 760–1180, >1180 |
| Website | `flutter build web` + Firebase Hosting |

## 7. Chế độ demo và Firebase

Bản này chạy **offline-first**: `LocalTaskRepository`, `LocalProjectRepository`… ghi vào `SharedPreferences`.
`signInWithGoogle()` hiện tạo profile local thay vì gọi Google.

Muốn bật Firebase thật, xem **`docs/firebase_integration.md`**: có sẵn code mẫu `FirebaseAuth`, `FirestoreTaskRepository`, Security Rules, FCM và các bước cấu hình.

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
| 2 | Authentication | ✅ (demo) |
| 3 | Task + Project CRUD | ✅ |
| 4 | Dashboard + Kanban | ✅ |
| 5 | Calendar + Notification | ✅ (in-app) |
| 6 | Pomodoro + Notes | ✅ |
| 7 | Analytics | ✅ |
| 8 | Offline + đồng bộ | ✅ offline, chờ Firebase |
| 9 | Responsive web/mobile/tablet | ✅ |
| 10 | Đa ngôn ngữ, dark mode, animation | ✅ |
| 11 | Testing + CI | ✅ (Security Rules: xem docs) |
| 12 | Deploy + APK/AAB + demo video | ⏳ cần tài khoản Firebase/Google Play |

## 10. Hạn chế đã biết

- Đăng nhập Google và đồng bộ nhiều thiết bị cần Firebase project thật (chưa cấu hình).
- Push notification (FCM) chưa bật; hiện dùng thông báo trong app.
- Đính kèm tệp mới lưu **tên tệp**, chưa upload lên Cloud Storage.
- Kanban kéo–thả dùng long-press drag (phù hợp cả web và mobile).
