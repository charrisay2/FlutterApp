# Bật Firebase cho TaskFlow — project `fina-c0728`

Tình trạng hiện tại (theo ảnh Console của bạn):

- ✅ Đã tạo project `fina-c0728`
- ✅ Đã bật **Google** trong Authentication (trạng thái "Đã kích hoạt")
- ✅ Code đã viết xong toàn bộ phần Firebase
- ❌ Chưa có **Firestore Database**
- ❌ Chưa có **Web app config** (apiKey / appId / senderId)

Còn đúng 3 việc dưới đây.

---

## 1. Tạo Firestore Database (bắt buộc, ~1 phút)

Không có bước này thì đăng nhập vẫn thành công nhưng **mọi dữ liệu sẽ rỗng**,
vì app không có chỗ ghi.

1. Trong Console, menu trái → **Cơ sở dữ liệu và lưu trữ** (Database & Storage)
2. **Firestore Database** → **Tạo cơ sở dữ liệu**
3. Chọn **Production mode** (đừng chọn Test mode)
4. Vị trí: **`asia-southeast1` (Singapore)** — gần Việt Nam nhất
5. **Bật**

> Vị trí không đổi được sau khi tạo. Chọn đúng Singapore.

## 2. Dán Security Rules (bắt buộc, 30 giây)

Vì chọn Production mode, mặc định Firestore chặn hết. Phải dán rules.

1. Firestore Database → tab **Rules**
2. Xoá hết nội dung, dán nguyên file `firestore.rules` trong thư mục dự án
3. **Publish**

Rules này cho phép mỗi người dùng chỉ đọc/ghi đúng `users/{uid}/...` của mình.

## 3. Lấy config Firebase (chọn 1 trong 2 cách)

### Cách A — dùng CLI (làm hết cho cả web/Android/iOS)

Mình đã cài sẵn trên máy bạn: **Firebase CLI 15.38.1** và **flutterfire_cli 1.5.0**.
Bạn chỉ cần 2 lệnh:

```bash
firebase login
cd "C:/Users/Lenovo/WorkBuddy AI/2026-12-02-20-05-04/taskflow"
dart pub global run flutterfire_cli:flutterfire configure --project=fina-c0728 --platforms=web,android,ios
```

- `firebase login` sẽ mở trình duyệt → chọn tài khoản Google → **Allow**.
- Nếu terminal báo `firebase: command not found`, mở terminal mới rồi thử lại.
- Nếu `flutterfire` báo `command not found`, dùng đúng lệnh dài ở trên
  (`dart pub global run flutterfire_cli:flutterfire ...`) — **không** gõ tắt
  `flutterfire`, vì thư mục đó chưa nằm trong PATH.

Lệnh này **ghi đè** `lib/firebase_options.dart` bằng giá trị thật. Không cần sửa
tay gì nữa.

### Cách B — copy tay 6 giá trị (không cần terminal)

1. Console → ⚙️ **Project settings** (bánh răng, góc trên trái) → tab **General**
2. Kéo xuống **Your apps** → bấm icon **`</>`** (Web)
3. Đặt tên app: `TaskFlow Web` → **Register app**
4. Nó hiện một khối `firebaseConfig` như sau:

```js
const firebaseConfig = {
  apiKey: "AIza...",
  authDomain: "fina-c0728.firebaseapp.com",
  projectId: "fina-c0728",
  storageBucket: "fina-c0728.firebasestorage.app",
  messagingSenderId: "123456789012",
  appId: "1:123456789012:web:abcdef123456"
};
```

5. Mở `lib/firebase_options.dart`, dán 3 giá trị vào chỗ có đánh dấu
   `▼▼▼ DÁN 3 GIÁ TRỊ WEB VÀO ĐÂY ▼▼▼`:

| Trong file | Lấy từ |
|---|---|
| `apiKey` | `apiKey` |
| `appId` | `appId` |
| `messagingSenderId` | `messagingSenderId` |

`projectId`, `authDomain`, `storageBucket` **đã điền sẵn rồi**, không cần sửa.

> Cách nhanh nhất: copy nguyên khối `firebaseConfig` dán vào chat, mình điền
> file cho bạn và build lại.

---

## 4. Chạy thử

```bash
cd "C:/Users/Lenovo/WorkBuddy AI/2026-12-02-20-05-04/taskflow"
flutter run -d chrome
```

Nhìn badge ở màn hình đăng nhập:

| Badge | Nghĩa là |
|---|---|
| 🟢 **Đã kết nối Firebase** | Thành công |
| ⚪ **Chế độ demo** | `firebase_options.dart` vẫn còn `PASTE_ME` |

Bấm **Tiếp tục với Google** → chọn tài khoản → vào Dashboard. Lần đầu đăng nhập
app tự tạo `users/{uid}` và seed sẵn 5 dự án / 23 công việc / 4 ghi chú để
dashboard có nội dung.

Kiểm tra đã ghi thật chưa: Console → Firestore Database → sẽ thấy
`users → <uid> → tasks, projects, ...`

## 5. Đưa lên iPhone

Windows không build được iOS. Cách nhanh nhất (đã có sẵn trong `firebase.json`):

```bash
cd "C:/Users/Lenovo/WorkBuddy AI/2026-12-02-20-05-04/taskflow"
flutter build web --release
firebase deploy --only hosting
```

Firebase in ra URL `https://fina-c0728.web.app`. Mở bằng **Safari trên iPhone**
→ Share → **Add to Home Screen**. Google Sign-In chạy được ngay vì domain
`*.web.app` đã tự nằm trong danh sách Authorized domains.

---

## Lỗi hay gặp

| Hiện tượng | Nguyên nhân | Sửa |
|---|---|---|
| Badge vẫn "Chế độ demo" | `firebase_options.dart` còn `PASTE_ME` | Làm bước 3 |
| Đăng nhập xong dashboard trống | Chưa tạo Firestore | Bước 1 |
| `permission-denied` | Chưa Publish rules | Bước 2 |
| `operation-not-allowed` | Google provider chưa bật | Đã bật rồi, yên tâm |
| `unauthorized-domain` (web) | Domain lạ | Authentication → Settings → Authorized domains |
| `auth/invalid-api-key` | apiKey copy thiếu ký tự | Copy lại từ Console |

Xem thêm: `docs/firebase_integration.md` (kiến trúc, 3 luồng đăng nhập, chi phí).
