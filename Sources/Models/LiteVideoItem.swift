// Lightweight Video & Comment models adapted from cloudinary/video_feed_ios & Farhad1618/TikTok

import Foundation

struct LiteComment: Codable, Equatable {
    let id: String
    let author: String
    let text: String
    let timestampLabel: String
}

struct LiteVideoItem: Codable, Equatable {
    let id: String
    let authorHandle: String
    let caption: String
    let audioTitle: String
    let streamURL: URL
    let isHLS: Bool
    var likeCount: Int
    var commentCount: Int
    var isLiked: Bool
    var comments: [LiteComment]

    static func sampleFeed(page: Int = 1) -> [LiteVideoItem] {
        let suffix = page > 1 ? " · Trang \(page)" : ""
        return [
            LiteVideoItem(
                id: "v1_p\(page)",
                authorHandle: "@saigon.chill",
                caption: "Hoàng hôn cầu Thủ Thiêm · quay 60fps siêu mượt\(suffix)",
                audioTitle: "Nhạc nền Chill Acoustic - Original",
                streamURL: URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4")!,
                isHLS: false,
                likeCount: 18420,
                commentCount: 2,
                isLiked: false,
                comments: [
                    LiteComment(id: "c1", author: "@minhanh", text: "Màu đẹp quá ❤️✨", timestampLabel: "2 phút trước"),
                    LiteComment(id: "c2", author: "@tuan.ios", text: "Máy iPhone 7 iOS 12 lướt cực mượt 🔥", timestampLabel: "1 phút trước"),
                ]
            ),
            LiteVideoItem(
                id: "v2_p\(page)",
                authorHandle: "@streetfood.vn",
                caption: "Bánh mì chảo nóng hổi buổi sáng — chạm 2 lần thả chuỗi nhãn dán!\(suffix)",
                audioTitle: "Lofi Beat Cafe - Mix",
                streamURL: URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4")!,
                isHLS: false,
                likeCount: 9540,
                commentCount: 1,
                isLiked: false,
                comments: [
                    LiteComment(id: "c3", author: "@foodie", text: "Nhìn thèm xỉu 🔥⚡", timestampLabel: "5 phút trước"),
                ]
            ),
            LiteVideoItem(
                id: "v3_p\(page)",
                authorHandle: "@tech.ios12",
                caption: "Test Adaptive Bitrate + LRU Cache trên iPhone chạy iOS 12.0\(suffix)",
                audioTitle: "Synthwave Pulse 2026",
                streamURL: URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerFun.mp4")!,
                isHLS: false,
                likeCount: 24100,
                commentCount: 1,
                isLiked: true,
                comments: [
                    LiteComment(id: "c4", author: "@dev.vn", text: "Bản Lite ăn ít RAM hẳn ⭐", timestampLabel: "Vừa xong"),
                ]
            ),
        ]
    }
}
