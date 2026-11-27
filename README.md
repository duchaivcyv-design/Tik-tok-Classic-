# TikLite — ứng dụng video ngắn UIKit (iOS 12.0+)

Bản này mở rộng bộ khung ban đầu thành một ứng dụng demo có giao diện hoàn chỉnh hơn, có ảnh minh họa local, hồ sơ, cài đặt, tương tác lưu cục bộ, trò chuyện demo và các luồng đăng nhập có xác thực thật.

> **Lưu ý:** TikLite là dự án độc lập dùng dữ liệu video mẫu. Đây không phải ứng dụng TikTok chính thức, không truy cập tài khoản TikTok và không lấy nội dung từ máy chủ TikTok.

## Thành phần đã bổ sung

- **Đăng nhập:** Sign in with Apple (iOS 13+), Google OAuth 2.0 Authorization Code + PKCE (iOS 12+), số điện thoại qua API OTP; tiếp tục dưới dạng Khách.
- **Hồ sơ:** ảnh đại diện, tên hiển thị, username, tiểu sử, trang chỉnh sửa và các tab video mẫu / đã thích / đã lưu.
- **Feed:** ảnh poster local khi video chưa tải xong, avatar tác giả, follow, like, bookmark, comment, share, phát video dọc và tự động phát có thể tắt.
- **Khám phá:** tìm theo username, caption, âm thanh và hashtag; lưới video dùng 9 ảnh thumbnail local.
- **Tạo video:** quay nhiều đoạn bằng camera hoặc nhập video từ thư viện Ảnh, chọn âm thanh và đi tới trình biên tập hiện có.
- **Hộp thư:** tab hoạt động / tin nhắn; tin nhắn demo được lưu cục bộ trên thiết bị.
- **Cài đặt:** tự phát, tiết kiệm dữ liệu, chất lượng ưu tiên, quyền riêng tư local, bình luận, tin nhắn, tải xuống, giảm chuyển động, thông báo, xóa cache và đăng xuất.
- **Tài nguyên:** app icon TikLite mới, avatar mặc định và 9 ảnh cover sample được đóng gói trong `Assets.xcassets`.

## Tạo project và build

```bash
brew install xcodegen
xcodegen generate
open TikLite.xcodeproj
```

Trong Xcode chọn Team / Bundle Identifier của bạn. Để dùng Sign in with Apple, bật capability **Sign in with Apple** cho App ID và profile ký tương ứng. `Resources/TikLite.entitlements` đã khai báo entitlement, nhưng entitlement chỉ hoạt động khi App ID và provisioning profile cho phép.

Build IPA unsigned có thể thực hiện bằng workflow GitHub Actions trong `.github/workflows/build.yml`.

## Cấu hình đăng nhập

### Google

1. Tạo OAuth Client ID loại iOS trong Google Cloud Console.
2. Đặt `TikLiteGoogleClientID` trong `Resources/Info.plist` thành iOS Client ID.
3. Dùng `REVERSED_CLIENT_ID` do Google cung cấp cho iOS client; `TikLiteGoogleRedirectURI` có thể để trống để ứng dụng tự tạo `com.googleusercontent.apps.<client-id-prefix>:/oauth2redirect`, hoặc đặt chính xác URI do Google yêu cầu.
4. Thay placeholder trong `CFBundleURLTypes > CFBundleURLSchemes` bằng đúng scheme `com.googleusercontent.apps.<client-id-prefix>` (không gồm `:/oauth2redirect`). Redirect URI phải khớp chính xác với OAuth client đã tạo.
5. Không nhúng client secret vào ứng dụng iOS. Luồng hiện tại sử dụng PKCE.

### Apple

- Nút Apple dùng `AuthenticationServices`, chỉ xuất hiện hoạt động từ iOS 13 trở lên.
- Bật Sign in with Apple trong Apple Developer portal và dùng đúng Bundle ID / provisioning profile.
- Khi `TikLiteAuthAPIBaseURL` đã cấu hình, ứng dụng gửi `identity_token`, `subject` và raw `nonce` tới backend `/v1/auth/apple`. Backend phải xác minh chữ ký JWT, issuer, audience, thời hạn và nonce trước khi tạo phiên ứng dụng.
- Khi không có backend, Apple ID được lưu như danh tính xác thực cục bộ; chưa phải phiên TikLite được xác minh phía máy chủ.

### Số điện thoại

Đăng nhập OTP yêu cầu HTTPS backend. Cấu hình `TikLiteAuthAPIBaseURL` thành địa chỉ gốc của API. Hai endpoint cần triển khai:

- `POST /v1/auth/phone/send-code` — body: `{"phone":"+84901234567"}`.
- `POST /v1/auth/phone/verify` — body: `{"phone":"+84901234567","code":"123456"}`; response thành công phải có `session_token` và `handle`.

Ứng dụng không tự sinh OTP, không hiển thị mã cố định và không giả lập xác thực khi thiếu máy chủ. Backend cần giới hạn tần suất, thời hạn OTP, số lần thử và chống dò mã.

### Đồng bộ Apple / Google

Khi `TikLiteAuthAPIBaseURL` được cấu hình, ứng dụng gọi:

- `POST /v1/auth/apple` với `identity_token`, `subject`, `nonce`.
- `POST /v1/auth/google` với `identity_token`, `subject`.

Backend xác minh token từ nhà cung cấp rồi trả `{"session_token":"...","handle":"@user"}`. Token phiên ứng dụng mới được lưu như phiên TikLite. Xem `Docs/AUTH_BACKEND_CONTRACT.md`.

## Cấu hình feed

Đặt `TikLiteFeedAPIURL` thành HTTPS endpoint trả JSON array theo model `LiteVideoItem`. Khi bỏ trống hoặc có lỗi mạng, ứng dụng dùng dữ liệu metadata và video demo mẫu. Video sample bên thứ ba chỉ dùng để test AVPlayer; hãy thay bằng nội dung bạn sở hữu trước khi phát hành.

## Giới hạn cần biết

- Không thể tạo một mạng xã hội hoạt động đầy đủ chỉ bằng client. Follow, like, bookmark và chat trong bản này được lưu local; đồng bộ người dùng, feed thực, bình luận, thông báo đẩy, upload và nhắn tin realtime cần backend.
- Tùy chọn quyền riêng tư / thông báo hiện lưu trên thiết bị và chưa thay đổi chính sách phía server.
- Sign in with Apple không có API native trên iOS 12; nút Apple bị vô hiệu hóa ở iOS 12, Google và Khách vẫn dùng được.
- Chưa thể xác nhận build IPA trong môi trường hiện tại vì không có Xcode/iOS SDK trên Linux runner. Mã Swift đã được kiểm tra cú pháp; cần chạy `xcodebuild` trên macOS để xác nhận type-check, link và ký ứng dụng.
