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
    var thumbnailURL: URL?
    var thumbnailAssetName: String?
    var authorAvatarURL: URL?
    var authorAvatarAssetName: String?

    static func sampleFeed(page: Int = 1) -> [LiteVideoItem] {
        let suffix = page > 1 ? " · Trang \(page)" : ""
        let videoURLs = [
            URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4")!,
            URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerEscapes.mp4")!,
            URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerFun.mp4")!
        ]
        let rows: [(String, String, String, String, Int, Int)] = [
            ("@saigon.chill", "Một chiều ngắm thành phố bên sông 🌇 #saigon", "Original audio · saigon.chill", "CoverSaigon", 18420, 218),
            ("@streetfood.vn", "Bánh mì nóng giòn và một buổi sáng Sài Gòn 🥖", "Street Food · Original", "CoverFood", 9540, 126),
            ("@coffeediary", "Một ly cà phê sữa đá cho ngày chậm lại ☕", "Sunday Morning · Lofi", "CoverCoffee", 12800, 94),
            ("@go.with.me", "Bình minh trên biển, không cần lịch trình 🌴", "Ocean Eyes · Remix", "CoverBeach", 23100, 340),
            ("@hanoi.nights", "Hà Nội sau cơn mưa, phố lên đèn ✨", "City Lights · Original", "CoverLanterns", 17200, 188),
            ("@meowdaily", "Bạn ấy nghe thấy tiếng mở hộp thức ăn 🐈", "Cute Cat · Original", "CoverCat", 42100, 602),
            ("@streetmotion", "Một cú ollie cuối buổi chiều 🛹", "Skate Session · Beat", "CoverSkate", 8200, 73),
            ("@wander.vn", "Sáng sớm ở hồ trên núi, yên tĩnh đến lạ 🏔️", "Mountain Air · Ambient", "CoverMountain", 19600, 151),
            ("@slowcraft", "Từ một cục đất sét thành chiếc bát nhỏ 🏺", "Workshop · Original", "CoverPottery", 11300, 87)
        ]

        return rows.enumerated().map { index, row in
            let comment = LiteComment(
                id: "sample_\(index)_\(page)",
                author: ["@minhanh", "@tuan.ios", "@foodie.vn"][index % 3],
                text: ["Khung hình đẹp quá!", "Lưu lại để xem sau ❤️", "Nội dung dễ chịu thật."][index % 3],
                timestampLabel: "vừa xong"
            )
            return LiteVideoItem(
                id: "sample_\(index)_page_\(page)",
                authorHandle: row.0,
                caption: row.1 + suffix,
                audioTitle: row.2,
                streamURL: videoURLs[index % videoURLs.count],
                isHLS: false,
                likeCount: row.4,
                commentCount: row.5,
                isLiked: false,
                comments: [comment],
                thumbnailURL: nil,
                thumbnailAssetName: row.3,
                authorAvatarURL: nil,
                authorAvatarAssetName: "AvatarDefault"
            )
        }
    }
}
