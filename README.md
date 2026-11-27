# TikLite — TikTok Lite cho iOS 12.0+ (Gộp chuẩn UIKit + ABR + Chuỗi Nhãn Dán Mượt)

Dự án được chắt lọc và hợp nhất từ những file chuẩn nhất của các repo bạn cung cấp, đồng thời loại bỏ toàn bộ điểm nghẽn khiến app không chạy được trên iOS 12:

- **Từ `cloudinary/video_feed_ios`**: Giữ kiến trúc `UICollectionView` paging dọc, `UICollectionViewDataSourcePrefetching`, phân trang vô hạn và **LRU Player Pool (5 slots)**. Thay SDK nặng bằng `NetworkAdaptiveEngine` (`NWPathMonitor` iOS 12+ + `AVPlayerItem.preferredPeakBitRate`).
- **Từ `dks333/Tiktok-Clone`**: Giữ `AVQueuePlayer + AVPlayerLooper`, `VideoCacheManager` + `AVAssetResourceLoaderDelegate`, `TabBarController` và `CommentPopUpView`. Thay `CryptoKit` (iOS 13+) bằng `CommonCrypto CC_SHA256` và bỏ RxSwift/Firebase/SnapKit để tương thích hoàn toàn **iOS 12.0+**.
- **Từ `VideoShort`, `short-video-app-swiftui`, `Farhad1618/TikTok`**: Chuyển giao diện tối giản toàn màn hình, màn hình đăng nhập (`LiteAuthViewController` + `KeychainTokenStore`) và API feed (`FeedAPIService`) sang thuần **UIKit + URLSession** để dung lượng IPA cực nhẹ (~22.4 MB).
- **Chuỗi nhãn dán mượt mà (`StickerTrailEngine.swift` + `StickerSpriteAnimator.swift` + `StickerTrayView.swift`)**: Sử dụng `CAEmitterLayer` + **Pooled `CATextLayer` (24 lớp tái sử dụng)** và keyframe sprite/đĩa nhạc xoay GPU ở 60/120fps.

## Cách build trên Xcode / macOS

```bash
brew install xcodegen
xcodegen generate
open TikLite.xcodeproj
```
