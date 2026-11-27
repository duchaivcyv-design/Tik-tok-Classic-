// Persistent Local SQLite3 Store for iOS 12.0+
// Zero-dependency persistence for likes, bookmarks, follow graph, drafts & comment counts.

import Foundation
import SQLite3

struct LocalVideoDraft {
    let id: String
    let filePath: String
    let caption: String
    let soundTitle: String
    let createdAt: Date
}

final class LocalSQLiteStore {
    static let shared = LocalSQLiteStore()

    private var db: OpaquePointer?
    private let queue = DispatchQueue(label: "com.tiklite.sqlite.serial")
    private let sqliteTransient = unsafeBitCast(-1, to: sqlite3_destructor_type.self)

    private init() {
        openDatabase()
        createTablesIfNeeded()
    }

    deinit {
        if let db = db {
            sqlite3_close(db)
        }
    }

    private func openDatabase() {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        let dbURL = base.appendingPathComponent("tiklite_lite.sqlite")
        if sqlite3_open(dbURL.path, &db) != SQLITE_OK {
            db = nil
        }
    }

    private func createTablesIfNeeded() {
        let sql = """
        CREATE TABLE IF NOT EXISTS video_interactions (
            video_id TEXT PRIMARY KEY,
            liked INTEGER NOT NULL DEFAULT 0,
            bookmarked INTEGER NOT NULL DEFAULT 0,
            liked_override INTEGER NOT NULL DEFAULT 0,
            updated_at REAL NOT NULL
        );
        CREATE TABLE IF NOT EXISTS follow_graph (
            author_handle TEXT PRIMARY KEY,
            is_following INTEGER NOT NULL DEFAULT 1,
            updated_at REAL NOT NULL
        );
        CREATE TABLE IF NOT EXISTS local_drafts (
            draft_id TEXT PRIMARY KEY,
            file_path TEXT NOT NULL,
            caption TEXT NOT NULL,
            sound_title TEXT NOT NULL,
            created_at REAL NOT NULL
        );
        """
        queue.sync {
            _ = sqlite3_exec(db, sql, nil, nil, nil)
            // Add the explicit-override flag to databases created by earlier builds.
            _ = sqlite3_exec(db, "ALTER TABLE video_interactions ADD COLUMN liked_override INTEGER NOT NULL DEFAULT 0;", nil, nil, nil)
        }
    }

    func setLiked(_ liked: Bool, for videoId: String) {
        queue.async {
            let query = """
            INSERT INTO video_interactions (video_id, liked, bookmarked, liked_override, updated_at)
            VALUES (?, ?, COALESCE((SELECT bookmarked FROM video_interactions WHERE video_id = ?), 0), 1, ?)
            ON CONFLICT(video_id) DO UPDATE SET liked = excluded.liked, liked_override = 1, updated_at = excluded.updated_at;
            """
            var stmt: OpaquePointer?
            guard sqlite3_prepare_v2(self.db, query, -1, &stmt, nil) == SQLITE_OK else { return }
            defer { sqlite3_finalize(stmt) }
            sqlite3_bind_text(stmt, 1, (videoId as NSString).utf8String, -1, self.sqliteTransient)
            sqlite3_bind_int(stmt, 2, liked ? 1 : 0)
            sqlite3_bind_text(stmt, 3, (videoId as NSString).utf8String, -1, self.sqliteTransient)
            sqlite3_bind_double(stmt, 4, Date().timeIntervalSince1970)
            sqlite3_step(stmt)
        }
    }

    func likeState(for videoId: String) -> Bool? {
        queue.sync {
            let query = "SELECT liked, liked_override FROM video_interactions WHERE video_id = ? LIMIT 1;"
            var stmt: OpaquePointer?
            guard sqlite3_prepare_v2(db, query, -1, &stmt, nil) == SQLITE_OK else { return nil }
            defer { sqlite3_finalize(stmt) }
            sqlite3_bind_text(stmt, 1, (videoId as NSString).utf8String, -1, sqliteTransient)
            guard sqlite3_step(stmt) == SQLITE_ROW, sqlite3_column_int(stmt, 1) == 1 else { return nil }
            return sqlite3_column_int(stmt, 0) == 1
        }
    }

    func isVideoLiked(_ videoId: String) -> Bool {
        queue.sync {
            let query = "SELECT liked FROM video_interactions WHERE video_id = ? LIMIT 1;"
            var stmt: OpaquePointer?
            guard sqlite3_prepare_v2(db, query, -1, &stmt, nil) == SQLITE_OK else { return false }
            defer { sqlite3_finalize(stmt) }
            sqlite3_bind_text(stmt, 1, (videoId as NSString).utf8String, -1, sqliteTransient)
            if sqlite3_step(stmt) == SQLITE_ROW {
                return sqlite3_column_int(stmt, 0) == 1
            }
            return false
        }
    }

    func setBookmarked(_ bookmarked: Bool, for videoId: String) {
        queue.async {
            let query = """
            INSERT INTO video_interactions (video_id, liked, bookmarked, updated_at)
            VALUES (?, COALESCE((SELECT liked FROM video_interactions WHERE video_id = ?), 0), ?, ?)
            ON CONFLICT(video_id) DO UPDATE SET bookmarked = excluded.bookmarked, updated_at = excluded.updated_at;
            """
            var stmt: OpaquePointer?
            guard sqlite3_prepare_v2(self.db, query, -1, &stmt, nil) == SQLITE_OK else { return }
            defer { sqlite3_finalize(stmt) }
            sqlite3_bind_text(stmt, 1, (videoId as NSString).utf8String, -1, self.sqliteTransient)
            sqlite3_bind_text(stmt, 2, (videoId as NSString).utf8String, -1, self.sqliteTransient)
            sqlite3_bind_int(stmt, 3, bookmarked ? 1 : 0)
            sqlite3_bind_double(stmt, 4, Date().timeIntervalSince1970)
            sqlite3_step(stmt)
        }
    }

    func isVideoBookmarked(_ videoId: String) -> Bool {
        queue.sync {
            let query = "SELECT bookmarked FROM video_interactions WHERE video_id = ? LIMIT 1;"
            var stmt: OpaquePointer?
            guard sqlite3_prepare_v2(db, query, -1, &stmt, nil) == SQLITE_OK else { return false }
            defer { sqlite3_finalize(stmt) }
            sqlite3_bind_text(stmt, 1, (videoId as NSString).utf8String, -1, sqliteTransient)
            return sqlite3_step(stmt) == SQLITE_ROW && sqlite3_column_int(stmt, 0) == 1
        }
    }

    func setFollowing(_ following: Bool, handle: String) {
        queue.async {
            let query = """
            INSERT INTO follow_graph (author_handle, is_following, updated_at)
            VALUES (?, ?, ?)
            ON CONFLICT(author_handle) DO UPDATE SET is_following = excluded.is_following, updated_at = excluded.updated_at;
            """
            var stmt: OpaquePointer?
            guard sqlite3_prepare_v2(self.db, query, -1, &stmt, nil) == SQLITE_OK else { return }
            defer { sqlite3_finalize(stmt) }
            sqlite3_bind_text(stmt, 1, (handle as NSString).utf8String, -1, self.sqliteTransient)
            sqlite3_bind_int(stmt, 2, following ? 1 : 0)
            sqlite3_bind_double(stmt, 3, Date().timeIntervalSince1970)
            sqlite3_step(stmt)
        }
    }

    func isFollowing(_ handle: String) -> Bool {
        queue.sync {
            let query = "SELECT is_following FROM follow_graph WHERE author_handle = ? LIMIT 1;"
            var stmt: OpaquePointer?
            guard sqlite3_prepare_v2(db, query, -1, &stmt, nil) == SQLITE_OK else { return false }
            defer { sqlite3_finalize(stmt) }
            sqlite3_bind_text(stmt, 1, (handle as NSString).utf8String, -1, sqliteTransient)
            return sqlite3_step(stmt) == SQLITE_ROW && sqlite3_column_int(stmt, 0) == 1
        }
    }

    func saveDraft(id: String, filePath: String, caption: String, soundTitle: String) {
        queue.async {
            let query = "INSERT OR REPLACE INTO local_drafts (draft_id, file_path, caption, sound_title, created_at) VALUES (?, ?, ?, ?, ?);"
            var stmt: OpaquePointer?
            guard sqlite3_prepare_v2(self.db, query, -1, &stmt, nil) == SQLITE_OK else { return }
            defer { sqlite3_finalize(stmt) }
            sqlite3_bind_text(stmt, 1, (id as NSString).utf8String, -1, self.sqliteTransient)
            sqlite3_bind_text(stmt, 2, (filePath as NSString).utf8String, -1, self.sqliteTransient)
            sqlite3_bind_text(stmt, 3, (caption as NSString).utf8String, -1, self.sqliteTransient)
            sqlite3_bind_text(stmt, 4, (soundTitle as NSString).utf8String, -1, self.sqliteTransient)
            sqlite3_bind_double(stmt, 5, Date().timeIntervalSince1970)
            sqlite3_step(stmt)
        }
    }

    func drafts() -> [LocalVideoDraft] {
        queue.sync {
            let query = "SELECT draft_id, file_path, caption, sound_title, created_at FROM local_drafts ORDER BY created_at DESC;"
            var stmt: OpaquePointer?
            guard sqlite3_prepare_v2(db, query, -1, &stmt, nil) == SQLITE_OK else { return [] }
            defer { sqlite3_finalize(stmt) }
            var result: [LocalVideoDraft] = []
            while sqlite3_step(stmt) == SQLITE_ROW {
                let id = sqlite3_column_text(stmt, 0).map { String(cString: $0) } ?? ""
                let path = sqlite3_column_text(stmt, 1).map { String(cString: $0) } ?? ""
                let caption = sqlite3_column_text(stmt, 2).map { String(cString: $0) } ?? ""
                let sound = sqlite3_column_text(stmt, 3).map { String(cString: $0) } ?? ""
                let created = Date(timeIntervalSince1970: sqlite3_column_double(stmt, 4))
                result.append(LocalVideoDraft(id: id, filePath: path, caption: caption, soundTitle: sound, createdAt: created))
            }
            return result
        }
    }

    func deleteDraft(id: String) {
        queue.async {
            let query = "DELETE FROM local_drafts WHERE draft_id = ?;"
            var stmt: OpaquePointer?
            guard sqlite3_prepare_v2(self.db, query, -1, &stmt, nil) == SQLITE_OK else { return }
            defer { sqlite3_finalize(stmt) }
            sqlite3_bind_text(stmt, 1, (id as NSString).utf8String, -1, self.sqliteTransient)
            sqlite3_step(stmt)
        }
    }

    func followingCount() -> Int {
        queue.sync {
            let query = "SELECT COUNT(*) FROM follow_graph WHERE is_following = 1;"
            var stmt: OpaquePointer?
            guard sqlite3_prepare_v2(db, query, -1, &stmt, nil) == SQLITE_OK else { return 0 }
            defer { sqlite3_finalize(stmt) }
            return sqlite3_step(stmt) == SQLITE_ROW ? Int(sqlite3_column_int(stmt, 0)) : 0
        }
    }

    func draftCount() -> Int {
        queue.sync {
            let query = "SELECT COUNT(*) FROM local_drafts;"
            var stmt: OpaquePointer?
            guard sqlite3_prepare_v2(db, query, -1, &stmt, nil) == SQLITE_OK else { return 0 }
            defer { sqlite3_finalize(stmt) }
            if sqlite3_step(stmt) == SQLITE_ROW {
                return Int(sqlite3_column_int(stmt, 0))
            }
            return 0
        }
    }
}
