import Foundation
import SQLite3

/// A value that can be stored in a database.
enum SQLiteValue {
    case null, integer(Int64), real(Double), text(String), blob(Data)
}

protocol SQLiteBindable { var sqlite: SQLiteValue { get } }
extension Int: SQLiteBindable { var sqlite: SQLiteValue { .integer(Int64(self)) } }
extension Int64: SQLiteBindable { var sqlite: SQLiteValue { .integer(self) } }
extension Bool: SQLiteBindable { var sqlite: SQLiteValue { .integer(self ? 1 : 0) } }
extension Double: SQLiteBindable { var sqlite: SQLiteValue { .real(self) } }
extension String: SQLiteBindable { var sqlite: SQLiteValue { .text(self) } }
extension Data: SQLiteBindable { var sqlite: SQLiteValue { .blob(self) } }
extension Date: SQLiteBindable { var sqlite: SQLiteValue { .real(timeIntervalSince1970) } }
extension Optional: SQLiteBindable where Wrapped: SQLiteBindable { var sqlite: SQLiteValue { self?.sqlite ?? .null } }

struct SQLiteError: Error, LocalizedError {
    let code: Int32
    let message: String

    var isFull: Bool { code & 0xFF == SQLITE_FULL }
    var errorDescription: String? { "The library\u{2019}s database reported a problem: \(message)." }
}

/// One connection to a database file. Use it from one place at a time.
final class SQLiteDatabase {
    private var handle: OpaquePointer?
    private var statements: [String: OpaquePointer] = [:]

    init(_ url: URL, create: Bool) throws {
        let flags = SQLITE_OPEN_READWRITE | (create ? SQLITE_OPEN_CREATE : 0)
        let code = sqlite3_open_v2(url.path(percentEncoded: false), &handle, flags, nil)
        guard code == SQLITE_OK else {
            let error = problem(code)
            sqlite3_close(handle)
            throw error
        }
        sqlite3_extended_result_codes(handle, 1)
        sqlite3_busy_timeout(handle, 5000)
        // The default journal leaves one file when the app isn't writing, which suits a package that gets copied.
        try run("PRAGMA foreign_keys = ON")
    }

    deinit {
        statements.values.forEach { sqlite3_finalize($0) }
        sqlite3_close(handle)
    }

    var lastInsertedID: Int64 { sqlite3_last_insert_rowid(handle) }

    /// Runs several statements that have no values.
    func script(_ sql: String) throws {
        let code = sqlite3_exec(handle, sql, nil, nil, nil)
        if code != SQLITE_OK { throw problem(code) }
    }

    func run(_ sql: String, _ values: (any SQLiteBindable)...) throws { try run(sql, values: values) }

    func run(_ sql: String, values: [any SQLiteBindable]) throws { _ = try rows(sql, values: values) { _ in } }

    func rows<Result>(_ sql: String, _ values: (any SQLiteBindable)..., read: (Row) throws -> Result) throws -> [Result] {
        try rows(sql, values: values, read: read)
    }

    func rows<Result>(_ sql: String, values: [any SQLiteBindable], read: (Row) throws -> Result) throws -> [Result] {
        let statement = try prepare(sql)
        defer {
            sqlite3_reset(statement)
            sqlite3_clear_bindings(statement)
        }
        for (index, value) in values.enumerated() {
            let code = bind(value.sqlite, to: statement, at: Int32(index + 1))
            if code != SQLITE_OK { throw problem(code) }
        }
        var results: [Result] = []
        while true {
            let code = sqlite3_step(statement)
            if code == SQLITE_DONE { return results }
            guard code == SQLITE_ROW else { throw problem(code) }
            results.append(try read(Row(statement: statement)))
        }
    }

    /// Does everything or, if there is an error, nothing.
    func transaction<Result>(_ body: () throws -> Result) throws -> Result {
        try run("BEGIN IMMEDIATE")
        do {
            let result = try body()
            try run("COMMIT")
            return result
        } catch {
            // SQLite may already have rolled back, for example if the disk is full.
            if sqlite3_get_autocommit(handle) == 0 { try? run("ROLLBACK") }
            throw error
        }
    }

    private func prepare(_ sql: String) throws -> OpaquePointer {
        if let statement = statements[sql] { return statement }
        var statement: OpaquePointer?
        let code = sqlite3_prepare_v2(handle, sql, -1, &statement, nil)
        guard code == SQLITE_OK, let statement else { throw problem(code) }
        statements[sql] = statement
        return statement
    }

    private func bind(_ value: SQLiteValue, to statement: OpaquePointer, at index: Int32) -> Int32 {
        // Tells SQLite to make its own copy.
        let transient = unsafeBitCast(-1, to: sqlite3_destructor_type.self)
        switch value {
        case .null: return sqlite3_bind_null(statement, index)
        case .integer(let value): return sqlite3_bind_int64(statement, index, value)
        case .real(let value): return sqlite3_bind_double(statement, index, value)
        case .text(let value):
            // Text from MIDI files can have zero bytes in it, so give the length.
            return sqlite3_bind_text(statement, index, value, Int32(value.utf8.count), transient)
        case .blob(let value):
            if value.isEmpty { return sqlite3_bind_zeroblob(statement, index, 0) }
            return value.withUnsafeBytes { sqlite3_bind_blob(statement, index, $0.baseAddress, Int32(value.count), transient) }
        }
    }

    private func problem(_ code: Int32) -> SQLiteError {
        SQLiteError(code: code, message: handle.map { String(cString: sqlite3_errmsg($0)) } ?? "it could not be opened")
    }

    /// The columns of one result, by position.
    struct Row {
        fileprivate let statement: OpaquePointer

        func isNull(_ column: Int) -> Bool { sqlite3_column_type(statement, Int32(column)) == SQLITE_NULL }
        func int64(_ column: Int) -> Int64 { sqlite3_column_int64(statement, Int32(column)) }
        func int(_ column: Int) -> Int { Int(int64(column)) }
        func bool(_ column: Int) -> Bool { int64(column) != 0 }
        func double(_ column: Int) -> Double { sqlite3_column_double(statement, Int32(column)) }
        func date(_ column: Int) -> Date { Date(timeIntervalSince1970: double(column)) }

        func string(_ column: Int) -> String {
            guard let text = sqlite3_column_text(statement, Int32(column)) else { return "" }
            let bytes = UnsafeBufferPointer(start: text, count: Int(sqlite3_column_bytes(statement, Int32(column))))
            return String(decoding: bytes, as: UTF8.self)
        }

        func data(_ column: Int) -> Data {
            guard let bytes = sqlite3_column_blob(statement, Int32(column)) else { return Data() }
            return Data(bytes: bytes, count: Int(sqlite3_column_bytes(statement, Int32(column))))
        }

        func optional<Value>(_ column: Int, _ read: (Row) -> (Int) -> Value) -> Value? {
            isNull(column) ? nil : read(self)(column)
        }
    }
}
