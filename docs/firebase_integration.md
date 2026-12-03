# Tích hợp Firebase vào TaskFlow

Bản hiện tại chạy **offline-first** với `SharedPreferences`. Tài liệu này mô tả cách chuyển sang **Firebase Auth + Cloud Firestore + Storage + FCM** mà **không phải sửa bất kỳ file UI nào**, vì toàn bộ truy cập dữ liệu đã đi qua Repository.

## 1. Cài đặt

```bash
dart pub global activate flutterfire_cli

cd taskflow
flutter pub add firebase_core firebase_auth google_sign_in cloud_firestore \
  firebase_storage firebase_messaging flutter_local_notifications workmanager
flutterfire configure          # tạo lib/firebase_options.dart + google-services.json
```

`flutterfire configure` sẽ tạo file `android/app/google-services.json` và `lib/firebase_options.dart`. **Không commit** `google-services.json` nếu repo public.

`main.dart` thêm 3 dòng:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final store = await LocalStore.open(); // vẫn dùng cho cache/offline
  runApp(ProviderScope(
    overrides: [localStoreProvider.overrideWithValue(store)],
    child: const TaskFlowApp(),
  ));
}
```

## 2. Đổi Repository (chỉ 1 file)

`lib/data/providers.dart`:

```dart
final taskRepositoryProvider = Provider<TaskRepository>(
  (ref) => FirestoreTaskRepository(
    userId: ref.watch(authRepositoryProvider).currentUser()!.id,
  ),
);
```

## 3. Firebase Auth

```dart
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth, this._store);
  final FirebaseAuth _auth;
  final LocalStore _store;

  @override
  AppUser? currentUser() {
    final user = _auth.currentUser;
    if (user == null) return null;
    return AppUser(
      id: user.uid,
      displayName: user.displayName ?? 'TaskFlow User',
      email: user.email ?? '',
      photoUrl: user.photoURL,
      isDemo: false,
    );
  }

  @override
  Future<AppUser> signInWithGoogle() async {
    final googleUser = await GoogleSignIn(scopes: ['email']).signIn();
    if (googleUser == null) throw StateError('Cancelled');
    final credential = GoogleAuthProvider.credential(
      accessToken: (await googleUser.authentication).accessToken,
      idToken: googleUser.authentication.idToken,
    );
    final result = await _auth.signInWithCredential(credential);
    final user = result.user!;
    return AppUser(
      id: user.uid,
      displayName: user.displayName ?? 'TaskFlow User',
      email: user.email ?? '',
      isDemo: false,
    );
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Stream<AppUser?> watch() => _auth.authStateChanges().map((u) {
        if (u == null) return null;
        return AppUser(
          id: u.uid,
          displayName: u.displayName ?? 'TaskFlow User',
          email: u.email ?? '',
          isDemo: false,
        );
      });
}
```

Android cần SHA-1/SHA-256 của keystore (kể cả keystore release) trong Firebase Console, nếu không Google Sign-In sẽ báo lỗi `ApiException: 10`.

## 4. Cloud Firestore

Cấu trúc dữ liệu trùng với model hiện tại:

```
users/{uid}/tasks/{taskId}
users/{uid}/projects/{projectId}
users/{uid}/notes/{noteId}
users/{uid}/focus_sessions/{sessionId}
users/{uid}/notifications/{notificationId}
users/{uid}/settings/preferences
```

```dart
class FirestoreTaskRepository implements TaskRepository {
  FirestoreTaskRepository({required this.userId});
  final String userId;

  CollectionReference<Map<String, dynamic>> get _col => FirebaseFirestore
      .instance
      .collection('users')
      .doc(userId)
      .collection('tasks');

  @override
  List<Task> readAll() => const []; // dữ liệu thật đến từ watch()

  @override
  Stream<List<Task>> watch() => _col
      .orderBy('dueDate')
      .snapshots()
      .map((snap) => snap.docs
          .map((d) => Task.fromJson({...d.data(), 'id': d.id}))
          .toList());

  @override
  Future<void> upsert(Task task) =>
      _col.doc(task.id).set(task.toJson(), SetOptions(merge: true));

  @override
  Future<void> deleteById(String id) => _col.doc(id).delete();

  @override
  Future<void> replaceAll(List<Task> tasks) async {
    final batch = FirebaseFirestore.instance.batch();
    for (final task in tasks) {
      batch.set(_col.doc(task.id), task.toJson());
    }
    await batch.commit();
  }
}
```

ViewModel đọc dữ liệu đồng bộ qua `readAll()`. Khi chuyển sang Firestore, đổi `TasksViewModel.build()` sang `AsyncNotifier` và `StreamProvider`:

```dart
final tasksStreamProvider = StreamProvider.autoDispose<List<Task>>(
  (ref) => ref.watch(taskRepositoryProvider).watch(),
);
```

### Offline

`FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: true);`
Firestore tự cache và tự đẩy dữ liệu khi có mạng lại — đáp ứng yêu cầu "Offline Mode".

### Security Rules

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId}/{document=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

## 5. Firebase Storage (đính kèm tệp)

```dart
Future<String> uploadAttachment(String taskId, XFile file) async {
  final ref = FirebaseStorage.instance
      .ref('users/$uid/tasks/$taskId/${file.name}');
  await ref.putFile(File(file.path));
  return ref.getDownloadURL();
}
```

Lưu URL vào `Task.attachmentName` (hoặc thêm field `attachmentUrl`).

## 6. FCM + Local Notification

```dart
final messaging = FirebaseMessaging.instance;
await messaging.requestPermission();
final token = await messaging.getToken();

FirebaseMessaging.onMessage.listen((message) {
  // Hiển thị bằng flutter_local_notifications khi app đang mở
});

FirebaseMessaging.onBackgroundMessage(_backgroundHandler);
```

Nhắc hạn theo giờ: dùng `workmanager` để chạy tác vụ nền kiểm tra task sắp đến hạn, hoặc Cloud Functions + `sendToDevice`.

## 7. Firebase Hosting (web)

```bash
flutter build web --release
firebase init hosting      # public dir: build/web, SPA rewrite -> /index.html
firebase deploy --only hosting
```

`firebase.json` cần rewrite để GoRouter không bị 404 khi refresh:

```json
{
  "hosting": {
    "public": "build/web",
    "ignore": ["firebase.json", "**/.*", "**/node_modules/**"],
    "rewrites": [{ "source": "**", "destination": "/index.html" }]
  }
}
```

## 8. Index đề xuất

| Collection | Index |
|---|---|
| tasks | `dueDate ASC`, `status ASC` |
| tasks | `projectId ASC`, `dueDate ASC` |
| focus_sessions | `startedAt DESC` |
| notifications | `createdAt DESC` |

## 9. Checklist chuyển đổi

1. `flutterfire configure` → có `firebase_options.dart`.
2. Thêm SHA-1/SHA-256 cho Google Sign-In.
3. Bật Google provider trong Firebase Auth.
4. Tạo Firestore (production mode) + dán Security Rules.
5. Đổi 2 provider trong `data/providers.dart`.
6. Đổi `TasksViewModel` sang `AsyncNotifier` + stream.
7. Test offline: tắt mạng → thêm task → bật mạng → dữ liệu tự đồng bộ.
