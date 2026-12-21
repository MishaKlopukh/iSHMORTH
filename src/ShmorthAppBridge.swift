import Foundation
import Security
import Shmorth
import SQLite3

// MARK: - Shared App Vocabulary Helper

private func makeAppVocabulary(_ name: String, doc: String, on vm: ShmorthVM) -> ShmorthVocab? {
    let savedCurrent = vm.rawContext.pointee.current
    vm.rawContext.pointee.current = nil
    let vocabVoc = vm.vocab(named: "VOCABULARY")
    vm.rawContext.pointee.current = vocabVoc?.raw ?? savedCurrent
    let vocabOpt = vm.vocab(named: name)
    if let head = vocabVoc?.raw.pointee.head, head.pointee.doc == nil {
        head.pointee.doc = UnsafePointer(strdup(doc))
    }
    vm.rawContext.pointee.current = savedCurrent
    return vocabOpt
}

// MARK: - TIMER Manager

@MainActor
final class ShmorthTimerManager {
    private var timers: [Int64: Timer] = [:]
    private var nextID: Int64 = 1

    func schedule(seconds: TimeInterval, repeats: Bool, actionXT: Int64, runAction: @escaping @MainActor (Int64) -> Void) -> Int64 {
        let id = nextID
        nextID += 1
        let timer = Timer.scheduledTimer(withTimeInterval: max(0.01, seconds), repeats: repeats) { [weak self] _ in
            Task { @MainActor in
                if !repeats {
                    self?.timers.removeValue(forKey: id)
                }
                if actionXT != 0 {
                    runAction(actionXT)
                }
            }
        }
        timers[id] = timer
        return id
    }

    func cancel(id: Int64) {
        timers[id]?.invalidate()
        timers.removeValue(forKey: id)
    }

    func cancelAll() {
        for (_, timer) in timers {
            timer.invalidate()
        }
        timers.removeAll()
    }

    var count: Int { timers.count }
}

// MARK: - NET Manager (URLSession HTTPS)

@MainActor
final class ShmorthNetManager {
    var lastStatus: Int64 = 0
    var lastBody: String = ""
    var lastError: String = ""
    var headers: [String: String] = [:]

    func clear() {
        lastStatus = 0
        lastBody = ""
        lastError = ""
        headers.removeAll()
    }

    func request(
        method: String,
        urlString: String,
        body: String?,
        callbackXT: Int64,
        runAction: @escaping @MainActor (Int64) -> Void
    ) {
        guard let url = URL(string: urlString) else {
            lastStatus = 0
            lastBody = ""
            lastError = "Invalid URL: \(urlString)"
            if callbackXT != 0 { runAction(callbackXT) }
            return
        }

        var req = URLRequest(url: url)
        req.httpMethod = method
        for (k, v) in headers {
            req.setValue(v, forHTTPHeaderField: k)
        }
        if let body, !body.isEmpty {
            req.httpBody = body.data(using: .utf8)
            if req.value(forHTTPHeaderField: "Content-Type") == nil {
                req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            }
        }

        URLSession.shared.dataTask(with: req) { [weak self] data, response, error in
            let status = Int64((response as? HTTPURLResponse)?.statusCode ?? 0)
            let text = data.flatMap { String(data: $0, encoding: .utf8) } ?? ""
            let errText = error?.localizedDescription ?? ""
            Task { @MainActor in
                self?.lastStatus = status
                self?.lastBody = text
                self?.lastError = errText
                if callbackXT != 0 {
                    runAction(callbackXT)
                }
            }
        }.resume()
    }
}

// MARK: - SQLITE Manager

@MainActor
final class ShmorthSQLiteManager {
    private var db: OpaquePointer?
    var lastError: String = ""

    func open(path: String) -> Bool {
        close()
        let rc = sqlite3_open(path, &db)
        if rc != SQLITE_OK {
            lastError = db.map { String(cString: sqlite3_errmsg($0)) } ?? "sqlite3_open failed"
            close()
            return false
        }
        lastError = ""
        return true
    }

    func close() {
        if let db {
            sqlite3_close(db)
            self.db = nil
        }
    }

    func exec(_ sql: String) -> Bool {
        guard let db else {
            lastError = "Database is not open"
            return false
        }
        var errMsg: UnsafeMutablePointer<CChar>?
        let rc = sqlite3_exec(db, sql, nil, nil, &errMsg)
        if rc != SQLITE_OK {
            if let errMsg {
                lastError = String(cString: errMsg)
                sqlite3_free(errMsg)
            } else {
                lastError = String(cString: sqlite3_errmsg(db))
            }
            return false
        }
        lastError = ""
        return true
    }

    /// Executes a query and returns rows as newline-separated lines with tab-separated columns.
    func queryString(_ sql: String) -> String {
        guard let db else {
            lastError = "Database is not open"
            return ""
        }
        var stmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK, let stmt else {
            lastError = String(cString: sqlite3_errmsg(db))
            return ""
        }
        defer { sqlite3_finalize(stmt) }

        let colCount = sqlite3_column_count(stmt)
        var rows: [String] = []
        while sqlite3_step(stmt) == SQLITE_ROW {
            var cols: [String] = []
            for i in 0..<colCount {
                if let cstr = sqlite3_column_text(stmt, i) {
                    cols.append(String(cString: cstr))
                } else {
                    cols.append("")
                }
            }
            rows.append(cols.joined(separator: "\t"))
        }
        lastError = ""
        return rows.joined(separator: "\n")
    }

    var changes: Int64 {
        guard let db else { return 0 }
        return Int64(sqlite3_changes(db))
    }
}

// MARK: - LIFECYCLE Manager

@MainActor
final class ShmorthLifecycleManager {
    static let shared = ShmorthLifecycleManager()

    var onForegroundXT: Int64 = 0
    var onBackgroundXT: Int64 = 0
    var onOpenURLXT: Int64 = 0
    var lastOpenedURL: String = ""
    private var runner: (@MainActor (Int64) -> Void)?

    func bind(runner: @escaping @MainActor (Int64) -> Void) {
        self.runner = runner
    }

    func clear() {
        onForegroundXT = 0
        onBackgroundXT = 0
        onOpenURLXT = 0
        lastOpenedURL = ""
    }

    func handleForeground() {
        if onForegroundXT != 0 {
            runner?(onForegroundXT)
        }
    }

    func handleBackground() {
        if onBackgroundXT != 0 {
            runner?(onBackgroundXT)
        }
    }

    func handleOpenURL(_ url: URL) {
        lastOpenedURL = url.absoluteString
        if onOpenURLXT != 0 {
            runner?(onOpenURLXT)
        }
    }
}

// MARK: - Registration

@MainActor
func registerShmorthAppPrimitives(
    on vm: ShmorthVM,
    timerManager: ShmorthTimerManager,
    netManager: ShmorthNetManager,
    sqliteManager: ShmorthSQLiteManager,
    runAction: @escaping @MainActor (Int64) -> Void
) {
    // MARK: TIMER
    if let timer = makeAppVocabulary("TIMER", doc: "( -- ) Non-blocking main-thread timers", on: vm) {
        vm.define("AFTER", doc: "( fsec xt -- id ) Execute xt once after fsec seconds", in: timer) { vm in
            let xt = try vm.pop()
            let sec = try vm.popReal()
            let id = MainActor.assumeIsolated {
                timerManager.schedule(seconds: sec, repeats: false, actionXT: xt, runAction: runAction)
            }
            try vm.push(id)
        }

        vm.define("EVERY", doc: "( fsec xt -- id ) Execute xt repeatedly every fsec seconds", in: timer) { vm in
            let xt = try vm.pop()
            let sec = try vm.popReal()
            let id = MainActor.assumeIsolated {
                timerManager.schedule(seconds: sec, repeats: true, actionXT: xt, runAction: runAction)
            }
            try vm.push(id)
        }

        vm.define("CANCEL", doc: "( id -- ) Cancel a scheduled timer", in: timer) { vm in
            let id = try vm.pop()
            MainActor.assumeIsolated { timerManager.cancel(id: id) }
        }

        vm.define("CANCEL-ALL", doc: "( -- ) Cancel all active timers", in: timer) { _ in
            MainActor.assumeIsolated { timerManager.cancelAll() }
        }

        vm.define("COUNT", doc: "( -- n ) Return active timer count", in: timer) { vm in
            let n = MainActor.assumeIsolated { Int64(timerManager.count) }
            try vm.push(n)
        }
    }

    // MARK: NET
    if let net = makeAppVocabulary("NET", doc: "( -- ) Async HTTPS client via URLSession", on: vm) {
        vm.define("SET-HEADER", doc: "( key val -- ) Set a default HTTP request header", in: net) { vm in
            let val = try vm.popString()
            let key = try vm.popString()
            MainActor.assumeIsolated { netManager.headers[key] = val }
        }

        vm.define("CLEAR-HEADERS", doc: "( -- ) Clear all default HTTP headers", in: net) { _ in
            MainActor.assumeIsolated { netManager.headers.removeAll() }
        }

        vm.define("GET", doc: "( url xt -- ) Perform async HTTPS GET and invoke xt (or 0)", in: net) { vm in
            let xt = try vm.pop()
            let url = try vm.popString()
            MainActor.assumeIsolated {
                netManager.request(method: "GET", urlString: url, body: nil, callbackXT: xt, runAction: runAction)
            }
        }

        vm.define("POST", doc: "( url body xt -- ) Perform async HTTPS POST and invoke xt (or 0)", in: net) { vm in
            let xt = try vm.pop()
            let body = try vm.popString()
            let url = try vm.popString()
            MainActor.assumeIsolated {
                netManager.request(method: "POST", urlString: url, body: body, callbackXT: xt, runAction: runAction)
            }
        }

        vm.define("PUT", doc: "( url body xt -- ) Perform async HTTPS PUT and invoke xt (or 0)", in: net) { vm in
            let xt = try vm.pop()
            let body = try vm.popString()
            let url = try vm.popString()
            MainActor.assumeIsolated {
                netManager.request(method: "PUT", urlString: url, body: body, callbackXT: xt, runAction: runAction)
            }
        }

        vm.define("DELETE", doc: "( url xt -- ) Perform async HTTPS DELETE and invoke xt (or 0)", in: net) { vm in
            let xt = try vm.pop()
            let url = try vm.popString()
            MainActor.assumeIsolated {
                netManager.request(method: "DELETE", urlString: url, body: nil, callbackXT: xt, runAction: runAction)
            }
        }

        vm.define("STATUS", doc: "( -- n ) HTTP status code from last response", in: net) { vm in
            let s = MainActor.assumeIsolated { netManager.lastStatus }
            try vm.push(s)
        }

        vm.define("BODY", doc: "( -- cstr ) Response body from last request", in: net) { vm in
            let b = MainActor.assumeIsolated { netManager.lastBody }
            try vm.push(string: b)
        }

        vm.define("ERROR", doc: "( -- cstr ) Error message from last request", in: net) { vm in
            let e = MainActor.assumeIsolated { netManager.lastError }
            try vm.push(string: e)
        }
    }

    // MARK: KEYCHAIN
    if let kc = makeAppVocabulary("KEYCHAIN", doc: "( -- ) Secure key-value storage via iOS Keychain", on: vm) {
        let service = Bundle.main.bundleIdentifier ?? "com.justmisha.iSHMORTH"

        vm.define("SET", doc: "( key val -- flag ) Store secret string in Keychain (-1 on success)", in: kc) { vm in
            let val = try vm.popString()
            let key = try vm.popString()
            let data = Data(val.utf8)
            let query: [String: Any] = [
                kSecClass as String: kSecClassGenericPassword,
                kSecAttrService as String: service,
                kSecAttrAccount as String: key
            ]
            SecItemDelete(query as CFDictionary)
            var attrs = query
            attrs[kSecValueData as String] = data
            let status = SecItemAdd(attrs as CFDictionary, nil)
            try vm.push(status == errSecSuccess ? -1 : 0)
        }

        vm.define("GET", doc: "( key -- cstr ) Read secret string from Keychain", in: kc) { vm in
            let key = try vm.popString()
            let query: [String: Any] = [
                kSecClass as String: kSecClassGenericPassword,
                kSecAttrService as String: service,
                kSecAttrAccount as String: key,
                kSecReturnData as String: true,
                kSecMatchLimit as String: kSecMatchLimitOne
            ]
            var item: CFTypeRef?
            let status = SecItemCopyMatching(query as CFDictionary, &item)
            if status == errSecSuccess, let data = item as? Data, let str = String(data: data, encoding: .utf8) {
                try vm.push(string: str)
            } else {
                try vm.push(string: "")
            }
        }

        vm.define("DELETE", doc: "( key -- flag ) Delete secret from Keychain (-1 if removed)", in: kc) { vm in
            let key = try vm.popString()
            let query: [String: Any] = [
                kSecClass as String: kSecClassGenericPassword,
                kSecAttrService as String: service,
                kSecAttrAccount as String: key
            ]
            let status = SecItemDelete(query as CFDictionary)
            try vm.push(status == errSecSuccess ? -1 : 0)
        }

        vm.define("EXISTS?", doc: "( key -- flag ) Return -1 if key exists in Keychain", in: kc) { vm in
            let key = try vm.popString()
            let query: [String: Any] = [
                kSecClass as String: kSecClassGenericPassword,
                kSecAttrService as String: service,
                kSecAttrAccount as String: key,
                kSecMatchLimit as String: kSecMatchLimitOne
            ]
            let status = SecItemCopyMatching(query as CFDictionary, nil)
            try vm.push(status == errSecSuccess ? -1 : 0)
        }
    }

    // MARK: SQLITE
    if let sql = makeAppVocabulary("SQLITE", doc: "( -- ) Embedded SQLite3 database", on: vm) {
        vm.define("OPEN", doc: "( path -- flag ) Open SQLite database (-1 on success)", in: sql) { vm in
            let path = try vm.popString()
            let ok = MainActor.assumeIsolated { sqliteManager.open(path: path) }
            try vm.push(ok ? -1 : 0)
        }

        vm.define("CLOSE", doc: "( -- ) Close current SQLite database", in: sql) { _ in
            MainActor.assumeIsolated { sqliteManager.close() }
        }

        vm.define("EXEC", doc: "( sql -- flag ) Execute SQL statement (-1 on success)", in: sql) { vm in
            let stmt = try vm.popString()
            let ok = MainActor.assumeIsolated { sqliteManager.exec(stmt) }
            try vm.push(ok ? -1 : 0)
        }

        vm.define("QUERY", doc: "( sql -- cstr ) Execute query; returns tab-separated rows", in: sql) { vm in
            let stmt = try vm.popString()
            let out = MainActor.assumeIsolated { sqliteManager.queryString(stmt) }
            try vm.push(string: out)
        }

        vm.define("CHANGES", doc: "( -- n ) Rows modified by last SQL statement", in: sql) { vm in
            let n = MainActor.assumeIsolated { sqliteManager.changes }
            try vm.push(n)
        }

        vm.define("LAST-ERROR", doc: "( -- cstr ) Last SQLite error message", in: sql) { vm in
            let err = MainActor.assumeIsolated { sqliteManager.lastError }
            try vm.push(string: err)
        }
    }

    // MARK: LIFECYCLE
    if let lc = makeAppVocabulary("LIFECYCLE", doc: "( -- ) App foreground, background, and deep-link hooks", on: vm) {
        let manager = ShmorthLifecycleManager.shared
        manager.bind(runner: runAction)

        vm.define("ON-FOREGROUND", doc: "( xt -- ) Execute xt when app enters foreground (0 to clear)", in: lc) { vm in
            let xt = try vm.pop()
            MainActor.assumeIsolated { manager.onForegroundXT = xt }
        }

        vm.define("ON-BACKGROUND", doc: "( xt -- ) Execute xt when app enters background (0 to clear)", in: lc) { vm in
            let xt = try vm.pop()
            MainActor.assumeIsolated { manager.onBackgroundXT = xt }
        }

        vm.define("ON-OPEN-URL", doc: "( xt -- ) Execute xt when app opens a deep link URL (0 to clear)", in: lc) { vm in
            let xt = try vm.pop()
            MainActor.assumeIsolated { manager.onOpenURLXT = xt }
        }

        vm.define("LAST-URL", doc: "( -- cstr ) Last deep link URL opened by the app", in: lc) { vm in
            let url = MainActor.assumeIsolated { manager.lastOpenedURL }
            try vm.push(string: url)
        }

        vm.define("CLEAR", doc: "( -- ) Clear all registered lifecycle hooks", in: lc) { _ in
            MainActor.assumeIsolated { manager.clear() }
        }
    }
}
