// Core Unit Tests for TikLite (iOS 12.0+)

import XCTest
@testable import TikLite

final class TikLiteCoreTests: XCTestCase {
    func testCommonCryptoCacheKeyIsDeterministic() {
        let url = URL(string: "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4")!
        let a = VideoCacheManager.shared.cacheKey(for: url)
        let b = VideoCacheManager.shared.cacheKey(for: url)
        XCTAssertEqual(a, b)
        XCTAssertEqual(a.count, 64)
    }

    func testSampleFeedPaginationReturnsItems() {
        let page0 = LiteVideoItem.sampleFeed(page: 0)
        let page1 = LiteVideoItem.sampleFeed(page: 1)
        XCTAssertFalse(page0.isEmpty)
        XCTAssertNotEqual(page0.first?.id, page1.first?.id)
    }

    func testSQLiteLikePersistenceRoundTrip() {
        LocalSQLiteStore.shared.setLiked(true, for: "unit_test_video")
        XCTAssertTrue(LocalSQLiteStore.shared.isVideoLiked("unit_test_video"))
    }
}
