import CShmorth
import CShmorthBridge
import Foundation

/// Errors reported by the shmorth VM.
public enum ShmorthError: Error, Equatable, Sendable, CustomStringConvertible {
    case stackOverflow
    case stackUnderflow
    case returnStackOverflow
    case returnStackUnderflow
    case heapOverflow
    case undefinedWord
    case divisionByZero
    case compileOnly
    case syntax
    case file
    case initializationFailed
    case unknown(Int32)

    public init?(code: Int32) {
        switch code {
        case Int32(OK):
            return nil
        case Int32(ERR_STACK_OVER):
            self = .stackOverflow
        case Int32(ERR_STACK_UNDER):
            self = .stackUnderflow
        case Int32(ERR_RSTACK_OVER):
            self = .returnStackOverflow
        case Int32(ERR_RSTACK_UNDER):
            self = .returnStackUnderflow
        case Int32(ERR_HEAP_OVER):
            self = .heapOverflow
        case Int32(ERR_UNDEF):
            self = .undefinedWord
        case Int32(ERR_DIV_ZERO):
            self = .divisionByZero
        case Int32(ERR_COMPILE_ONLY):
            self = .compileOnly
        case Int32(ERR_SYNTAX):
            self = .syntax
        case Int32(ERR_FILE):
            self = .file
        default:
            self = .unknown(code)
        }
    }

    public var code: Int32 {
        switch self {
        case .stackOverflow: return Int32(ERR_STACK_OVER)
        case .stackUnderflow: return Int32(ERR_STACK_UNDER)
        case .returnStackOverflow: return Int32(ERR_RSTACK_OVER)
        case .returnStackUnderflow: return Int32(ERR_RSTACK_UNDER)
        case .heapOverflow: return Int32(ERR_HEAP_OVER)
        case .undefinedWord: return Int32(ERR_UNDEF)
        case .divisionByZero: return Int32(ERR_DIV_ZERO)
        case .compileOnly: return Int32(ERR_COMPILE_ONLY)
        case .syntax: return Int32(ERR_SYNTAX)
        case .file: return Int32(ERR_FILE)
        case .initializationFailed: return Int32(ERR_SYNTAX)
        case .unknown(let code): return code
        }
    }

    public var description: String {
        switch self {
        case .stackOverflow: return "Stack overflow"
        case .stackUnderflow: return "Stack underflow"
        case .returnStackOverflow: return "Return stack overflow"
        case .returnStackUnderflow: return "Return stack underflow"
        case .heapOverflow: return "Heap overflow"
        case .undefinedWord: return "Undefined word"
        case .divisionByZero: return "Division by zero"
        case .compileOnly: return "Compile-only word"
        case .syntax: return "Syntax error"
        case .file: return "File error"
        case .initializationFailed: return "Failed to initialize shmorth VM"
        case .unknown(let code): return "Unknown shmorth error (\(code))"
        }
    }
}

/// Configuration for creating a `ShmorthVM` instance.
public struct ShmorthConfig: Sendable, Equatable {
    public var stackLength: Int
    public var returnStackLength: Int
    public var heapLength: Int
    public var stringLength: Int
    public var stringCount: Int

    public init(
        stackLength: Int = 1024,
        returnStackLength: Int = 1024,
        heapLength: Int = 65536,
        stringLength: Int = 256,
        stringCount: Int = 8
    ) {
        self.stackLength = stackLength
        self.returnStackLength = returnStackLength
        self.heapLength = heapLength
        self.stringLength = stringLength
        self.stringCount = stringCount
    }

    var cConfig: shm_cfg {
        shm_cfg(
            stk_len: stackLength,
            rstk_len: returnStackLength,
            heap_len: heapLength,
            str_len: stringLength,
            str_cnt: stringCount
        )
    }
}

/// Lightweight handle to a dictionary word owned by a `ShmorthVM`.
public struct ShmorthWord {
    public let raw: UnsafeMutablePointer<word>

    public var name: String? {
        raw.pointee.name.map { String(cString: $0) }
    }

    public var doc: String? {
        raw.pointee.doc.map { String(cString: $0) }
    }

    public var flags: UInt8 {
        raw.pointee.flags
    }

    public var isImmediate: Bool {
        (flags & UInt8(F_IMM)) != 0
    }

    public var isHidden: Bool {
        (flags & UInt8(F_HIDDEN)) != 0
    }
}

/// Lightweight handle to a vocabulary owned by a `ShmorthVM`.
public struct ShmorthVocab {
    public let raw: UnsafeMutablePointer<vocab>

    public var name: String? {
        raw.pointee.name.map { String(cString: $0) }
    }

    /// Returns all words registered in this vocabulary (excluding hidden words by default).
    public func words(includeHidden: Bool = false) -> [ShmorthWord] {
        var result: [ShmorthWord] = []
        var cursor = raw.pointee.head
        while let current = cursor {
            let word = ShmorthWord(raw: current)
            if includeHidden || !word.isHidden {
                result.append(word)
            }
            cursor = current.pointee.next
        }
        return result
    }
}

/// Swift wrapper around a `shm_ctx` shmorth virtual machine instance.
///
/// A `ShmorthVM` owns its underlying C context and is not thread-safe;
/// confine access to a single actor, queue, or thread.
public final class ShmorthVM {
    /// Underlying C context pointer for advanced interop.
    public let rawContext: UnsafeMutablePointer<shm_ctx>

    /// Retains Swift closures registered as primitives for the lifetime of this VM.
    private var swiftPrimitives: [SwiftPrimitiveBox] = []

    public init(config: ShmorthConfig? = nil, registerBuiltins: Bool = true) throws {
        let ptr: UnsafeMutablePointer<shm_ctx>?
        if var cfg = config?.cConfig {
            ptr = shm_new(&cfg)
        } else {
            ptr = shm_new(nil)
        }
        guard let ptr else {
            throw ShmorthError.initializationFailed
        }
        self.rawContext = ptr

        if registerBuiltins {
            shm_register_builtins(ptr)
        }
    }

    deinit {
        shm_free(rawContext)
    }

    // MARK: - Evaluation & Loading

    /// Evaluates shmorth source code.
    public func eval(_ source: String) throws {
        let rc = source.withCString { cStr in
            shm_eval(rawContext, cStr)
        }
        if let error = ShmorthError(code: rc) {
            throw error
        }
    }

    /// Evaluates shmorth source code and returns everything written to the VM's output stream.
    public func evalCapturingOutput(_ source: String) throws -> String {
        var outBuf: UnsafeMutablePointer<CChar>?
        var outLen: Int = 0
        let rc = source.withCString { cStr in
            shm_eval_capture(rawContext, cStr, &outBuf, &outLen)
        }
        defer {
            if let outBuf {
                free(outBuf)
            }
        }
        if let error = ShmorthError(code: rc) {
            throw error
        }
        guard let outBuf, outLen > 0 else {
            return ""
        }
        let bytes = UnsafeRawBufferPointer(start: outBuf, count: outLen)
        return String(decoding: bytes, as: UTF8.self)
    }

    /// Loads and evaluates a shmorth source file from disk.
    public func load(path: String) throws {
        let rc = path.withCString { cStr in
            shm_load(rawContext, cStr)
        }
        if let error = ShmorthError(code: rc) {
            throw error
        }
    }

    /// Loads and evaluates a shmorth source file at the given file URL.
    public func load(url: URL) throws {
        try load(path: url.path)
    }

    // MARK: - Data Stack

    /// Number of items currently on the data stack.
    public var stackDepth: Int {
        guard let base = rawContext.pointee.stk_base, let top = rawContext.pointee.stk else {
            return 0
        }
        return base.distance(to: top)
    }

    /// Most recently lexed token in the VM (useful for diagnosing `.undefinedWord`).
    public var currentToken: String {
        withUnsafePointer(to: rawContext.pointee.tok) { ptr in
            let capacity = MemoryLayout.size(ofValue: rawContext.pointee.tok)
            return ptr.withMemoryRebound(to: CChar.self, capacity: capacity) { cStr in
                String(cString: cStr)
            }
        }
    }

    /// Number of items currently on the return stack.
    public var returnStackDepth: Int {
        guard let base = rawContext.pointee.rstk_base, let top = rawContext.pointee.rstk else {
            return 0
        }
        return base.distance(to: top)
    }

    /// Non-destructive snapshot of the data stack from bottom to top.
    public var stack: [Int64] {
        guard let base = rawContext.pointee.stk_base else {
            return []
        }
        let count = stackDepth
        guard count > 0 else { return [] }
        return Array(UnsafeBufferPointer(start: base, count: count))
    }

    /// Pushes a 64-bit integer cell onto the data stack.
    public func push(_ value: Int64) throws {
        rawContext.pointee.err = Int32(OK)
        shm_push(rawContext, value)
        if let error = ShmorthError(code: rawContext.pointee.err) {
            throw error
        }
    }

    /// Pops a 64-bit integer cell from the data stack.
    @discardableResult
    public func pop() throws -> Int64 {
        guard stackDepth >= 1 else {
            throw ShmorthError.stackUnderflow
        }
        return shm_pop(rawContext)
    }

    /// Pushes a floating-point `Double` onto the data stack.
    public func push(real value: Double) throws {
        rawContext.pointee.err = Int32(OK)
        shm_push_real(rawContext, value)
        if let error = ShmorthError(code: rawContext.pointee.err) {
            throw error
        }
    }

    /// Pops a floating-point `Double` from the data stack.
    @discardableResult
    public func popReal() throws -> Double {
        guard stackDepth >= 1 else {
            throw ShmorthError.stackUnderflow
        }
        return shm_pop_real(rawContext)
    }

    /// Pops a NUL-terminated C string pointer from the data stack and converts it to a Swift `String`.
    public func popString() throws -> String {
        let cellValue = try pop()
        guard cellValue != 0,
              let ptr = UnsafePointer<CChar>(bitPattern: Int(truncatingIfNeeded: cellValue)) else {
            return ""
        }
        return String(cString: ptr)
    }

    /// Copies a Swift `String` into the VM's temporary string ring buffer and pushes its pointer.
    public func push(string value: String) throws {
        guard let buffers = rawContext.pointee.strbuf else {
            throw ShmorthError.heapOverflow
        }
        let count = max(1, rawContext.pointee.cfg.str_cnt)
        let maxLen = rawContext.pointee.cfg.str_len
        guard maxLen > 0 else {
            throw ShmorthError.heapOverflow
        }

        let idx = Int(rawContext.pointee.str_idx) % count
        rawContext.pointee.str_idx = Int32((idx + 1) % count)

        guard let dst = buffers[idx] else {
            throw ShmorthError.heapOverflow
        }

        let utf8 = Array(value.utf8.prefix(maxLen - 1))
        for (i, byte) in utf8.enumerated() {
            dst[i] = CChar(bitPattern: byte)
        }
        dst[utf8.count] = 0

        try push(Int64(Int(bitPattern: dst)))
    }

    /// Returns the top item on the data stack without removing it, or `nil` if empty.
    public func peek() -> Int64? {
        guard stackDepth >= 1, let top = rawContext.pointee.stk else {
            return nil
        }
        return top.advanced(by: -1).pointee
    }

    // MARK: - VM State

    /// Whether the VM is currently in compile mode (`state != 0`).
    public var isCompiling: Bool {
        rawContext.pointee.state != 0
    }

    /// Current numeric base used by the lexer (default 10).
    public var base: Int64 {
        get { rawContext.pointee.base }
        set { rawContext.pointee.base = newValue }
    }

    /// Whether execution tracing is enabled.
    public var trace: Bool {
        get { rawContext.pointee.trace != 0 }
        set { rawContext.pointee.trace = newValue ? 1 : 0 }
    }

    /// Whether error walkback printing is enabled.
    public var walkback: Bool {
        get { rawContext.pointee.walkback != 0 }
        set { rawContext.pointee.walkback = newValue ? 1 : 0 }
    }

    /// The last error code recorded on the context, if any.
    public var lastError: ShmorthError? {
        ShmorthError(code: rawContext.pointee.err)
    }

    /// Clears the context's error flag.
    public func clearError() {
        rawContext.pointee.err = Int32(OK)
    }

    /// Resets compile state back to interpret mode and clears any pending error.
    public func resetState() {
        rawContext.pointee.state = 0
        rawContext.pointee.err = Int32(OK)
    }

    // MARK: - Dictionary & Execution

    /// All registered vocabularies in registration order.
    public var vocabularies: [ShmorthVocab] {
        var result: [ShmorthVocab] = []
        var cursor = rawContext.pointee.vocabs
        while let current = cursor {
            result.append(ShmorthVocab(raw: current))
            cursor = current.pointee.next
        }
        return result
    }

    /// Active vocabulary search order (from highest priority `order[0]` to lowest).
    public var searchOrder: [ShmorthVocab] {
        let count = min(max(0, Int(rawContext.pointee.order_len)), 16)
        guard count > 0 else { return [] }
        return withUnsafePointer(to: rawContext.pointee.order) { ptr in
            ptr.withMemoryRebound(to: UnsafeMutablePointer<vocab>?.self, capacity: 16) { buf in
                (0..<count).compactMap { idx in
                    buf[idx].map(ShmorthVocab.init)
                }
            }
        }
    }

    /// Looks up or creates a vocabulary by name.
    @discardableResult
    public func vocab(named name: String) -> ShmorthVocab? {
        name.withCString { cStr in
            shm_vocab(rawContext, cStr).map(ShmorthVocab.init)
        }
    }

    /// Searches the current search order for a word by name.
    public func find(_ name: String) -> ShmorthWord? {
        name.withCString { cStr in
            shm_find(rawContext, cStr).map(ShmorthWord.init)
        }
    }

    /// Registers a table of C word entries in the given vocabulary (or the current one if `nil`).
    public func register(words: [word], in vocab: ShmorthVocab? = nil) {
        words.withUnsafeBufferPointer { buf in
            guard let base = buf.baseAddress else { return }
            shm_reg(rawContext, vocab?.raw, base)
        }
    }

    /// Defines a new primitive word implemented by a Swift closure.
    ///
    /// The closure is retained for the lifetime of this `ShmorthVM` and may capture
    /// Swift state. Any `ShmorthError` thrown inside the closure is propagated back
    /// to the VM as the corresponding error code.
    ///
    /// ```swift
    /// vm.define("DOUBLE", doc: "( n -- 2n ) Double top of stack") { vm in
    ///     try vm.push(try vm.pop() * 2)
    /// }
    /// ```
    @discardableResult
    public func define(
        _ name: String,
        doc: String? = nil,
        immediate: Bool = false,
        in vocab: ShmorthVocab? = nil,
        body: @escaping (ShmorthVM) throws -> Void
    ) -> ShmorthWord? {
        let box = SwiftPrimitiveBox(vm: self, body: body)
        swiftPrimitives.append(box)
        let boxPtr = Unmanaged.passUnretained(box).toOpaque()
            .assumingMemoryBound(to: cell.self)

        let targetVocab = vocab?.raw ?? rawContext.pointee.current
        let flags: UInt8 = immediate ? UInt8(F_IMM) : 0

        name.withCString { cName in
            let registerEntry: (UnsafePointer<CChar>?) -> Void = { cDoc in
                let entries = [
                    word(
                        next: nil,
                        name: cName,
                        doc: cDoc,
                        code: swiftPrimitiveTrampoline,
                        body: boxPtr,
                        flags: flags
                    ),
                    word(next: nil, name: nil, doc: nil, code: nil, body: nil, flags: 0)
                ]
                entries.withUnsafeBufferPointer { buf in
                    guard let base = buf.baseAddress else { return }
                    shm_reg(self.rawContext, targetVocab, base)
                }
            }

            if let doc {
                doc.withCString { cDoc in registerEntry(cDoc) }
            } else {
                registerEntry(nil)
            }
        }

        return targetVocab?.pointee.head.map(ShmorthWord.init)
    }

    /// Executes a word directly.
    public func execute(_ word: ShmorthWord) throws {
        rawContext.pointee.err = Int32(OK)
        shm_exec(rawContext, word.raw)
        if let error = ShmorthError(code: rawContext.pointee.err) {
            throw error
        }
    }

    /// Validates and executes a 64-bit execution token (`xt`; `0` is a safe no-op).
    public func execute(xt: Int64) throws {
        _ = try executeCapturingOutput(xt: xt)
    }

    /// Validates and executes a 64-bit execution token (`xt`; `0` is a safe no-op),
    /// returning everything written to the VM's output stream.
    public func executeCapturingOutput(xt: Int64) throws -> String {
        guard xt != 0 else { return "" }
        var outBuf: UnsafeMutablePointer<CChar>?
        var outLen: Int = 0
        let rc = shm_exec_capture(rawContext, xt, &outBuf, &outLen)
        defer {
            if let outBuf {
                free(outBuf)
            }
        }
        if let error = ShmorthError(code: rc) {
            throw error
        }
        guard let outBuf, outLen > 0 else {
            return ""
        }
        let bytes = UnsafeRawBufferPointer(start: outBuf, count: outLen)
        return String(decoding: bytes, as: UTF8.self)
    }

    /// Returns the human-readable word name for a valid execution token (`xt`), or `nil`.
    public func wordName(forXT xt: Int64) -> String? {
        guard xt != 0 else { return nil }
        let uval = UInt(truncatingIfNeeded: UInt64(bitPattern: xt))
        guard uval % UInt(MemoryLayout<cell>.size) == 0,
              let rawPtr = UnsafeMutableRawPointer(bitPattern: uval) else {
            return nil
        }
        let ctx = rawContext.pointee
        guard let heapBase = ctx.heap_base, let hp = ctx.hp else { return nil }
        let cellPtr = rawPtr.assumingMemoryBound(to: cell.self)
        let endPtr = rawPtr.advanced(by: MemoryLayout<word>.size).assumingMemoryBound(to: cell.self)
        guard cellPtr >= heapBase && endPtr <= hp else { return nil }
        let wordPtr = rawPtr.assumingMemoryBound(to: word.self)
        if let namePtr = wordPtr.pointee.name {
            return String(cString: namePtr)
        }
        return "(anon)"
    }

    /// Appends a cell directly to the dictionary heap.
    public func comma(_ value: Int64) throws {
        rawContext.pointee.err = Int32(OK)
        shm_comma(rawContext, value)
        if let error = ShmorthError(code: rawContext.pointee.err) {
            throw error
        }
    }

    /// Reads the next whitespace-delimited token from the active input buffer.
    public func nextToken() -> String? {
        guard shm_next_tok(rawContext) != 0 else { return nil }
        return withUnsafePointer(to: &rawContext.pointee.tok) { ptr in
            ptr.withMemoryRebound(to: CChar.self, capacity: MemoryLayout.size(ofValue: rawContext.pointee.tok)) {
                String(cString: $0)
            }
        }
    }

    /// Scans the active input buffer until the given ASCII delimiter character.
    public func scan(until delimiter: Character) -> String {
        guard let ascii = delimiter.asciiValue else { return "" }
        guard let cStr = shm_scan(rawContext, CChar(ascii)) else { return "" }
        return String(cString: cStr)
    }

    /// Returns the active walkback call-stack word names, innermost first.
    public func walkbackNames() -> [String] {
        var ctx = rawContext.pointee
        let wbCount = max(0, min(64, Int(ctx.wb_len)))
        guard wbCount > 0 else { return [] }
        var frames: [String] = []
        withUnsafePointer(to: &ctx.wb) { tuplePtr in
            let base = UnsafeRawPointer(tuplePtr).assumingMemoryBound(to: UnsafeMutablePointer<word>?.self)
            for idx in stride(from: wbCount - 1, through: 0, by: -1) {
                if let wPtr = base[idx], let namePtr = wPtr.pointee.name {
                    frames.append(String(cString: namePtr))
                }
            }
        }
        return frames
    }
}

private final class SwiftPrimitiveBox {
    unowned let vm: ShmorthVM
    let body: (ShmorthVM) throws -> Void

    init(vm: ShmorthVM, body: @escaping (ShmorthVM) throws -> Void) {
        self.vm = vm
        self.body = body
    }
}

private func swiftPrimitiveTrampoline(_ ctx: UnsafeMutablePointer<shm_ctx>?) {
    guard let ctx,
          let currentWord = ctx.pointee.cur,
          let bodyPtr = currentWord.pointee.body else {
        return
    }
    let box = Unmanaged<SwiftPrimitiveBox>
        .fromOpaque(UnsafeRawPointer(bodyPtr))
        .takeUnretainedValue()
    do {
        try box.body(box.vm)
    } catch let error as ShmorthError {
        ctx.pointee.err = error.code
    } catch {
        ctx.pointee.err = Int32(ERR_SYNTAX)
    }
}
