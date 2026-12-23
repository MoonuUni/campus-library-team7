# Campus Library: tra cứu và mượn trả sách

Ứng dụng tra cứu, giữ và mượn trả sách cho thư viện trường. Bài tập lớn Lập trình ứng dụng cho mobile, đề tài 8.

Cần Flutter 3.44 trở lên. Trước khi gửi code, đọc [CONTRIBUTING.md](CONTRIBUTING.md).

## Cài đặt

### Trưởng nhóm, làm một lần

1. Clone repo ra ngoài OneDrive, rồi chạy:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\setup.ps1
   ```
   `flutter analyze` và `flutter test` phải không có lỗi trước khi đi tiếp.
2. Tạo project mới trên [Firebase Console](https://console.firebase.google.com). Bật **Authentication > Email/Password**, rồi tạo **Realtime Database** ở chế độ **Locked mode**.
3. Dán nội dung `database.rules.json` vào **Realtime Database > Rules**, bấm **Publish**.
4. Chạy `flutterfire configure`, chọn project vừa tạo và đồng ý ghi đè `lib/firebase_options.dart`. Phải tạo database trước bước này, nếu không file sẽ thiếu `databaseURL`.
5. Chạy app, đăng ký một tài khoản. Vào Console, sửa `users/<uid>/role` thành `Admin` để có thủ thư đầu tiên.
6. Commit tất cả, gồm `android/`, `ios/`, `pubspec.lock`, `lib/firebase_options.dart` và `google-services.json`. Push, rồi mời thành viên vào repo và vào project Firebase.

Cấu hình Firebase trong app không phải mật khẩu, dữ liệu được bảo vệ bằng rules. Không commit file **service account** (`*-adminsdk-*.json`) hay GitHub token.

### Thành viên

```powershell
git clone https://github.com/MoonuUni/campus-library-team7.git
cd campus-library-team7
git config core.hooksPath .githooks
flutter pub get
flutter run
```

Không chạy lại `setup.ps1` hay `flutterfire configure`.

## Kiến trúc

```
lib/
├── main.dart, app.dart     khởi tạo Firebase, theme, routes
├── core/                   lỗi chung, theme, định dạng ngày, clock()
├── models/                 Book, StockedBook, Reservation, Loan, UserModel
├── services/               nơi duy nhất gọi API, Firebase, SQLite
├── screens/                giao diện, chia theo chức năng
└── widgets/                thành phần dùng chung
```

Màn hình chỉ gọi `services/`. Service báo lỗi bằng `AppException`. Nút bấm dùng `runAction(...)` để tự hiện SnackBar.

| Dữ liệu | Nơi lưu | Lý do |
|---|---|---|
| Tên sách, tác giả, bìa | Open Library (REST GET) | Miễn phí, không cần API key |
| Số lượng còn lại | Firebase `/books/{bookId}` | Phải đúng theo thời gian thực |
| Phiếu giữ | Firebase `/reservations/{uid}/{bookId}` | Mỗi người giữ một đầu sách tối đa một lần |
| Phiếu mượn | Firebase `/loans/{uid}/{loanId}` | Chỉ thủ thư được ghi |
| Đề nghị mua sách | Firebase REST `/suggestions.json` (POST, GET) | Đủ yêu cầu GET/POST của đề |
| Bản sao phiếu mượn, ghi chú riêng | SQLite: `books`, `loans`, `settings` | Xem được khi mất mạng |

`Admin` là thủ thư, `User` là độc giả.

### Vòng đời một cuốn sách

| Bước | Ai làm | Số còn lại | Phiếu giữ | Phiếu mượn |
|---|---|---|---|---|
| Giữ sách | Độc giả | -1 | Tạo | |
| Hủy giữ hoặc hết hạn | Độc giả, thủ thư | +1 | Xóa | |
| Giao sách | Thủ thư | Giữ nguyên | Xóa | Tạo |
| Nhận trả | Thủ thư | +1 | | Ghi `returnedAt` |

Mỗi bước ghi mọi thay đổi trong **một** lệnh `update()`. Rules từ chối nếu độc giả chỉ ghi một nửa, hoặc nếu số còn lại xuống dưới 0. Nhờ vậy hai người không thể cùng giữ cuốn cuối.

## Việc còn lại

Tìm trong code theo nhãn:

| Nhãn | Phần |
|---|---|
| `TODO(borrowing)` | Giữ sách, quầy thủ thư, giao và nhận trả |
| `TODO(offline)` | SQLite, quá hạn, responsive, nhớ giao diện tối |
| `TODO(catalog)` | Tra cứu, bộ lọc, đề nghị mua sách |

Hàm chưa làm ném `UnimplementedError`. Bấm vào nút đó, app hiện "Chưa làm: ..." chứ không văng.

## Dữ liệu thử: phiếu mượn quá hạn

Trong Firebase Console, tạo `loans/<uid>/test1` với nội dung sau (mượn 01/12/2026, hạn trả 15/12/2026):

```json
{
  "bookId": "OL45804W",
  "book": { "title": "Fantastic Mr Fox", "author": "Roald Dahl" },
  "readerName": "Test",
  "borrowedAt": 1796058000000,
  "dueAt": 1797267600000
}
```

Đổi `database.rules.json` xong phải Publish lại trên Console.
