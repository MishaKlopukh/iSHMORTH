import Foundation
import ObjectiveC
import Shmorth
import UIKit

/// Manages retained Objective-C object handles exposed to the Shmorth VM as Int64 IDs.
@MainActor
final class ShmorthObjCStore {
    private var objects: [Int64: AnyObject] = [:]
    private var nextHandle: Int64 = 1
    var lastBlockString: String = ""
    var lastBlockInt: Int64 = 0

    func clear() {
        objects.removeAll()
        nextHandle = 1
        lastBlockString = ""
        lastBlockInt = 0
    }

    func retain(_ object: AnyObject?) -> Int64 {
        guard let object else { return 0 }
        let handle = nextHandle
        nextHandle += 1
        objects[handle] = object
        return handle
    }

    func resolve(_ handle: Int64) -> AnyObject? {
        guard handle != 0 else { return nil }
        return objects[handle]
    }

    func release(_ handle: Int64) {
        objects.removeValue(forKey: handle)
    }

    var count: Int {
        objects.count
    }

    var handleEntries: [(handle: Int64, className: String, desc: String)] {
        objects.keys.sorted().compactMap { key in
            guard let obj = objects[key] else { return nil }
            let cls = NSStringFromClass(object_getClass(obj) ?? NSObject.self)
            return (handle: key, className: cls, desc: String(describing: obj))
        }
    }
}

private func makeVocabulary(_ name: String, doc: String, on vm: ShmorthVM) -> ShmorthVocab? {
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

private func resolveMethod(on target: AnyObject, selector: Selector) -> Method? {
    if let cls = target as? AnyClass {
        return class_getClassMethod(cls, selector)
    }
    return class_getInstanceMethod(object_getClass(target), selector)
}

@MainActor
func registerShmorthObjCPrimitives(
    on vm: ShmorthVM,
    store: ShmorthObjCStore,
    runAction: @escaping @MainActor (String) -> Void
) {
    guard let objc = makeVocabulary(
        "OBJC",
        doc: "( -- ) Dynamic Objective-C runtime bridge for calling any iOS/UIKit/Foundation API",
        on: vm
    ) else { return }

    // MARK: - Class & Selector Lookup

    vm.define("CLASS", doc: "( name -- handle ) Look up an Objective-C class by name (0 if missing)", in: objc) { vm in
        let name = try vm.popString()
        let handle = MainActor.assumeIsolated { () -> Int64 in
            guard let cls = NSClassFromString(name) else { return 0 }
            return store.retain(cls)
        }
        try vm.push(handle)
    }

    vm.define("SEL", doc: "( name -- sel ) Register an Objective-C selector and return its pointer", in: objc) { vm in
        let name = try vm.popString()
        let sel = sel_registerName(name)
        let bits = Int64(bitPattern: UInt64(UInt(bitPattern: unsafeBitCast(sel, to: UnsafeRawPointer.self))))
        try vm.push(bits)
    }

    vm.define("RESPONDS?", doc: "( handle selName -- flag ) Return -1 if object/class responds to selector", in: objc) { vm in
        let selName = try vm.popString()
        let handle = try vm.pop()
        let ok = MainActor.assumeIsolated { () -> Bool in
            guard let target = store.resolve(handle) else { return false }
            let sel = sel_registerName(selName)
            if let cls = target as? AnyClass {
                return class_respondsToSelector(cls, sel)
            }
            return target.responds(to: sel)
        }
        try vm.push(ok ? -1 : 0)
    }

    vm.define("CLASS-OF", doc: "( handle -- cstr ) Push the Objective-C class name of a handle", in: objc) { vm in
        let handle = try vm.pop()
        let name = MainActor.assumeIsolated { () -> String in
            guard let target = store.resolve(handle) else { return "nil" }
            return NSStringFromClass(object_getClass(target) ?? NSObject.self)
        }
        try vm.push(string: name)
    }

    vm.define("IS-KIND?", doc: "( handle className -- flag ) Return -1 if handle isKindOfClass:", in: objc) { vm in
        let className = try vm.popString()
        let handle = try vm.pop()
        let ok = MainActor.assumeIsolated { () -> Bool in
            guard let obj = store.resolve(handle) as? NSObject,
                  let cls = NSClassFromString(className) else { return false }
            return obj.isKind(of: cls)
        }
        try vm.push(ok ? -1 : 0)
    }

    // MARK: - Handle Lifecycle

    vm.define("RELEASE", doc: "( handle -- ) Release a retained Objective-C handle", in: objc) { vm in
        let handle = try vm.pop()
        MainActor.assumeIsolated { store.release(handle) }
    }

    vm.define("CLEAR", doc: "( -- ) Release all retained Objective-C handles", in: objc) { _ in
        MainActor.assumeIsolated { store.clear() }
    }

    vm.define("COUNT", doc: "( -- n ) Return the number of retained Objective-C handles", in: objc) { vm in
        let n = MainActor.assumeIsolated { Int64(store.count) }
        try vm.push(n)
    }

    vm.define("NIL?", doc: "( handle -- flag ) Return -1 if handle is nil/invalid", in: objc) { vm in
        let handle = try vm.pop()
        let isNil = MainActor.assumeIsolated { store.resolve(handle) == nil }
        try vm.push(isNil ? -1 : 0)
    }

    vm.define("DESC", doc: "( handle -- cstr ) Return description string of handle", in: objc) { vm in
        let handle = try vm.pop()
        let desc = MainActor.assumeIsolated { () -> String in
            guard let obj = store.resolve(handle) else { return "nil" }
            return String(describing: obj)
        }
        try vm.push(string: desc)
    }

    // MARK: - Boxing & Unboxing

    vm.define("STR->NS", doc: "( cstr -- handle ) Box a Shmorth string as NSString", in: objc) { vm in
        let str = try vm.popString()
        let handle = MainActor.assumeIsolated { store.retain(str as NSString) }
        try vm.push(handle)
    }

    vm.define("NS->STR", doc: "( handle -- cstr ) Unbox NSString/object to Shmorth string", in: objc) { vm in
        let handle = try vm.pop()
        let str = MainActor.assumeIsolated { () -> String in
            guard let obj = store.resolve(handle) else { return "" }
            if let s = obj as? String { return s }
            if let ns = obj as? NSString { return ns as String }
            return String(describing: obj)
        }
        try vm.push(string: str)
    }

    vm.define("INT->NS", doc: "( n -- handle ) Box an integer as NSNumber", in: objc) { vm in
        let n = try vm.pop()
        let handle = MainActor.assumeIsolated { store.retain(NSNumber(value: n)) }
        try vm.push(handle)
    }

    vm.define("REAL->NS", doc: "( f -- handle ) Box a float as NSNumber", in: objc) { vm in
        let f = try vm.popReal()
        let handle = MainActor.assumeIsolated { store.retain(NSNumber(value: f)) }
        try vm.push(handle)
    }

    vm.define("NS->INT", doc: "( handle -- n ) Unbox NSNumber to integer", in: objc) { vm in
        let handle = try vm.pop()
        let val = MainActor.assumeIsolated { () -> Int64 in
            guard let num = store.resolve(handle) as? NSNumber else { return 0 }
            return num.int64Value
        }
        try vm.push(val)
    }

    vm.define("NS->REAL", doc: "( handle -- f ) Unbox NSNumber to floating-point", in: objc) { vm in
        let handle = try vm.pop()
        let val = MainActor.assumeIsolated { () -> Double in
            guard let num = store.resolve(handle) as? NSNumber else { return 0 }
            return num.doubleValue
        }
        try vm.push(real: val)
    }

    // MARK: - Message Sending (Dynamic Dispatch)

    vm.define("SEND0", doc: "( handle selName -- resultHandle ) Call 0-arg Objective-C method returning id", in: objc) { vm in
        let selName = try vm.popString()
        let handle = try vm.pop()
        let resultHandle = MainActor.assumeIsolated { () -> Int64 in
            guard let target = store.resolve(handle) else { return 0 }
            let sel = sel_registerName(selName)
            guard let method = resolveMethod(on: target, selector: sel) else { return 0 }
            typealias Fn = @convention(c) (AnyObject, Selector) -> Unmanaged<AnyObject>?
            let imp = unsafeBitCast(method_getImplementation(method), to: Fn.self)
            let ret = imp(target, sel)?.takeUnretainedValue()
            return store.retain(ret)
        }
        try vm.push(resultHandle)
    }

    vm.define("SEND1", doc: "( handle arg1 selName -- resultHandle ) Call 1-arg (id) method returning id", in: objc) { vm in
        let selName = try vm.popString()
        let arg1Handle = try vm.pop()
        let handle = try vm.pop()
        let resultHandle = MainActor.assumeIsolated { () -> Int64 in
            guard let target = store.resolve(handle),
                  let arg1 = store.resolve(arg1Handle) else { return 0 }
            let sel = sel_registerName(selName)
            guard let method = resolveMethod(on: target, selector: sel) else { return 0 }
            typealias Fn = @convention(c) (AnyObject, Selector, AnyObject) -> Unmanaged<AnyObject>?
            let imp = unsafeBitCast(method_getImplementation(method), to: Fn.self)
            let ret = imp(target, sel, arg1)?.takeUnretainedValue()
            return store.retain(ret)
        }
        try vm.push(resultHandle)
    }

    vm.define("SEND2", doc: "( handle arg1 arg2 selName -- resultHandle ) Call 2-arg (id,id) method returning id", in: objc) { vm in
        let selName = try vm.popString()
        let arg2Handle = try vm.pop()
        let arg1Handle = try vm.pop()
        let handle = try vm.pop()
        let resultHandle = MainActor.assumeIsolated { () -> Int64 in
            guard let target = store.resolve(handle),
                  let arg1 = store.resolve(arg1Handle),
                  let arg2 = store.resolve(arg2Handle) else { return 0 }
            let sel = sel_registerName(selName)
            guard let method = resolveMethod(on: target, selector: sel) else { return 0 }
            typealias Fn = @convention(c) (AnyObject, Selector, AnyObject, AnyObject) -> Unmanaged<AnyObject>?
            let imp = unsafeBitCast(method_getImplementation(method), to: Fn.self)
            let ret = imp(target, sel, arg1, arg2)?.takeUnretainedValue()
            return store.retain(ret)
        }
        try vm.push(resultHandle)
    }

    vm.define("SEND-INT0", doc: "( handle selName -- n ) Call 0-arg method returning integer/BOOL", in: objc) { vm in
        let selName = try vm.popString()
        let handle = try vm.pop()
        let result = MainActor.assumeIsolated { () -> Int64 in
            guard let target = store.resolve(handle) else { return 0 }
            let sel = sel_registerName(selName)
            guard let method = resolveMethod(on: target, selector: sel) else { return 0 }
            typealias Fn = @convention(c) (AnyObject, Selector) -> Int
            let imp = unsafeBitCast(method_getImplementation(method), to: Fn.self)
            return Int64(imp(target, sel))
        }
        try vm.push(result)
    }

    vm.define("SEND-REAL0", doc: "( handle selName -- f ) Call 0-arg method returning double/CGFloat", in: objc) { vm in
        let selName = try vm.popString()
        let handle = try vm.pop()
        let result = MainActor.assumeIsolated { () -> Double in
            guard let target = store.resolve(handle) else { return 0 }
            let sel = sel_registerName(selName)
            guard let method = resolveMethod(on: target, selector: sel) else { return 0 }
            typealias Fn = @convention(c) (AnyObject, Selector) -> Double
            let imp = unsafeBitCast(method_getImplementation(method), to: Fn.self)
            return imp(target, sel)
        }
        try vm.push(real: result)
    }

    vm.define("SEND-VOID0", doc: "( handle selName -- ) Call 0-arg method returning void", in: objc) { vm in
        let selName = try vm.popString()
        let handle = try vm.pop()
        MainActor.assumeIsolated {
            guard let target = store.resolve(handle) else { return }
            let sel = sel_registerName(selName)
            guard let method = resolveMethod(on: target, selector: sel) else { return }
            typealias Fn = @convention(c) (AnyObject, Selector) -> Void
            let imp = unsafeBitCast(method_getImplementation(method), to: Fn.self)
            imp(target, sel)
        }
    }

    vm.define("SEND-VOID1", doc: "( handle arg1 selName -- ) Call 1-arg (id) method returning void", in: objc) { vm in
        let selName = try vm.popString()
        let arg1Handle = try vm.pop()
        let handle = try vm.pop()
        MainActor.assumeIsolated {
            guard let target = store.resolve(handle) else { return }
            let arg1 = store.resolve(arg1Handle)
            let sel = sel_registerName(selName)
            guard let method = resolveMethod(on: target, selector: sel) else { return }
            typealias Fn = @convention(c) (AnyObject, Selector, AnyObject?) -> Void
            let imp = unsafeBitCast(method_getImplementation(method), to: Fn.self)
            imp(target, sel, arg1)
        }
    }

    vm.define("SEND-INT-VOID1", doc: "( handle n selName -- ) Call 1-arg (NSInteger/BOOL) method returning void", in: objc) { vm in
        let selName = try vm.popString()
        let arg1 = try vm.pop()
        let handle = try vm.pop()
        MainActor.assumeIsolated {
            guard let target = store.resolve(handle) else { return }
            let sel = sel_registerName(selName)
            guard let method = resolveMethod(on: target, selector: sel) else { return }
            typealias Fn = @convention(c) (AnyObject, Selector, Int) -> Void
            let imp = unsafeBitCast(method_getImplementation(method), to: Fn.self)
            imp(target, sel, Int(arg1))
        }
    }

    // MARK: - Additional Dispatch

    vm.define("SEND-INT1", doc: "( handle n selName -- res ) Call 1-arg (NSInteger) method returning NSInteger", in: objc) { vm in
        let selName = try vm.popString()
        let arg1 = try vm.pop()
        let handle = try vm.pop()
        let res = MainActor.assumeIsolated { () -> Int64 in
            guard let target = store.resolve(handle) else { return 0 }
            let sel = sel_registerName(selName)
            guard let method = resolveMethod(on: target, selector: sel) else { return 0 }
            typealias Fn = @convention(c) (AnyObject, Selector, Int) -> Int
            let imp = unsafeBitCast(method_getImplementation(method), to: Fn.self)
            return Int64(imp(target, sel, Int(arg1)))
        }
        try vm.push(res)
    }

    vm.define("SEND-REAL1", doc: "( handle f selName -- fRes ) Call 1-arg (double) method returning double", in: objc) { vm in
        let selName = try vm.popString()
        let arg1 = try vm.popReal()
        let handle = try vm.pop()
        let res = MainActor.assumeIsolated { () -> Double in
            guard let target = store.resolve(handle) else { return 0 }
            let sel = sel_registerName(selName)
            guard let method = resolveMethod(on: target, selector: sel) else { return 0 }
            typealias Fn = @convention(c) (AnyObject, Selector, Double) -> Double
            let imp = unsafeBitCast(method_getImplementation(method), to: Fn.self)
            return imp(target, sel, arg1)
        }
        try vm.push(real: res)
    }

    vm.define("SEND-REAL-VOID1", doc: "( handle f selName -- ) Call 1-arg (double) method returning void", in: objc) { vm in
        let selName = try vm.popString()
        let arg1 = try vm.popReal()
        let handle = try vm.pop()
        MainActor.assumeIsolated {
            guard let target = store.resolve(handle) else { return }
            let sel = sel_registerName(selName)
            guard let method = resolveMethod(on: target, selector: sel) else { return }
            typealias Fn = @convention(c) (AnyObject, Selector, Double) -> Void
            let imp = unsafeBitCast(method_getImplementation(method), to: Fn.self)
            imp(target, sel, arg1)
        }
    }

    vm.define("SEND-VOID2", doc: "( handle arg1 arg2 selName -- ) Call 2-arg (id,id) method returning void", in: objc) { vm in
        let selName = try vm.popString()
        let arg2Handle = try vm.pop()
        let arg1Handle = try vm.pop()
        let handle = try vm.pop()
        MainActor.assumeIsolated {
            guard let target = store.resolve(handle) else { return }
            let sel = sel_registerName(selName)
            guard let method = resolveMethod(on: target, selector: sel) else { return }
            typealias Fn = @convention(c) (AnyObject, Selector, AnyObject?, AnyObject?) -> Void
            let imp = unsafeBitCast(method_getImplementation(method), to: Fn.self)
            imp(target, sel, store.resolve(arg1Handle), store.resolve(arg2Handle))
        }
    }

    // MARK: - Collection Helpers

    vm.define("ARRAY-COUNT", doc: "( arrayHandle -- n ) Return NSArray count", in: objc) { vm in
        let handle = try vm.pop()
        let n = MainActor.assumeIsolated { () -> Int64 in
            guard let arr = store.resolve(handle) as? NSArray else { return 0 }
            return Int64(arr.count)
        }
        try vm.push(n)
    }

    vm.define("ARRAY-AT", doc: "( arrayHandle idx -- elemHandle ) Return element at index from NSArray", in: objc) { vm in
        let idx = Int(try vm.pop())
        let handle = try vm.pop()
        let out = MainActor.assumeIsolated { () -> Int64 in
            guard let arr = store.resolve(handle) as? NSArray, idx >= 0, idx < arr.count else { return 0 }
            return store.retain(arr.object(at: idx) as AnyObject)
        }
        try vm.push(out)
    }

    vm.define("DICT-GET", doc: "( dictHandle key -- valHandle ) Look up key in NSDictionary", in: objc) { vm in
        let key = try vm.popString()
        let handle = try vm.pop()
        let out = MainActor.assumeIsolated { () -> Int64 in
            guard let dict = store.resolve(handle) as? NSDictionary,
                  let val = dict.object(forKey: key) else { return 0 }
            return store.retain(val as AnyObject)
        }
        try vm.push(out)
    }

    vm.define("DICT-SET", doc: "( dictHandle key valHandle -- ) Set key/value on NSMutableDictionary", in: objc) { vm in
        let valHandle = try vm.pop()
        let key = try vm.popString()
        let handle = try vm.pop()
        MainActor.assumeIsolated {
            guard let dict = store.resolve(handle) as? NSMutableDictionary else { return }
            if let val = store.resolve(valHandle) {
                dict.setObject(val, forKey: key as NSString)
            } else {
                dict.removeObject(forKey: key as NSString)
            }
        }
    }

    vm.define("DICT-KEYS", doc: "( dictHandle -- arrayHandle ) Return NSArray of keys from NSDictionary", in: objc) { vm in
        let handle = try vm.pop()
        let out = MainActor.assumeIsolated { () -> Int64 in
            guard let dict = store.resolve(handle) as? NSDictionary else { return 0 }
            return store.retain(dict.allKeys as NSArray)
        }
        try vm.push(out)
    }

    // MARK: - Key-Value Coding (KVC)

    vm.define("KVC-GET", doc: "( handle key -- valueHandle ) Read property via valueForKey:", in: objc) { vm in
        let key = try vm.popString()
        let handle = try vm.pop()
        let out = MainActor.assumeIsolated { () -> Int64 in
            guard let obj = store.resolve(handle) as? NSObject else { return 0 }
            guard let val = obj.value(forKey: key) as AnyObject? else { return 0 }
            return store.retain(val)
        }
        try vm.push(out)
    }

    vm.define("KVC-SET", doc: "( handle valueHandle key -- ) Set property via setValue:forKey:", in: objc) { vm in
        let key = try vm.popString()
        let valHandle = try vm.pop()
        let handle = try vm.pop()
        MainActor.assumeIsolated {
            guard let obj = store.resolve(handle) as? NSObject else { return }
            obj.setValue(store.resolve(valHandle), forKey: key)
        }
    }

    // MARK: - Struct Boxing (NSValue)

    vm.define("POINT->NS", doc: "( fx fy -- handle ) Box CGPoint as NSValue", in: objc) { vm in
        let y = try vm.popReal()
        let x = try vm.popReal()
        let h = MainActor.assumeIsolated { store.retain(NSValue(cgPoint: CGPoint(x: x, y: y))) }
        try vm.push(h)
    }

    vm.define("NS->POINT", doc: "( handle -- fx fy ) Unbox NSValue CGPoint", in: objc) { vm in
        let h = try vm.pop()
        let pt = MainActor.assumeIsolated { (store.resolve(h) as? NSValue)?.cgPointValue ?? .zero }
        try vm.push(real: Double(pt.x))
        try vm.push(real: Double(pt.y))
    }

    vm.define("SIZE->NS", doc: "( fw fh -- handle ) Box CGSize as NSValue", in: objc) { vm in
        let hVal = try vm.popReal()
        let wVal = try vm.popReal()
        let h = MainActor.assumeIsolated { store.retain(NSValue(cgSize: CGSize(width: wVal, height: hVal))) }
        try vm.push(h)
    }

    vm.define("NS->SIZE", doc: "( handle -- fw fh ) Unbox NSValue CGSize", in: objc) { vm in
        let h = try vm.pop()
        let sz = MainActor.assumeIsolated { (store.resolve(h) as? NSValue)?.cgSizeValue ?? .zero }
        try vm.push(real: Double(sz.width))
        try vm.push(real: Double(sz.height))
    }

    vm.define("RECT->NS", doc: "( fx fy fw fh -- handle ) Box CGRect as NSValue", in: objc) { vm in
        let hVal = try vm.popReal()
        let wVal = try vm.popReal()
        let y = try vm.popReal()
        let x = try vm.popReal()
        let h = MainActor.assumeIsolated { store.retain(NSValue(cgRect: CGRect(x: x, y: y, width: wVal, height: hVal))) }
        try vm.push(h)
    }

    vm.define("NS->RECT", doc: "( handle -- fx fy fw fh ) Unbox NSValue CGRect", in: objc) { vm in
        let h = try vm.pop()
        let r = MainActor.assumeIsolated { (store.resolve(h) as? NSValue)?.cgRectValue ?? .zero }
        try vm.push(real: Double(r.origin.x))
        try vm.push(real: Double(r.origin.y))
        try vm.push(real: Double(r.size.width))
        try vm.push(real: Double(r.size.height))
    }

    // MARK: - 3-Arg Dispatch & Main-Queue Callback Trampoline

    vm.define("SEND3", doc: "( handle a1 a2 a3 selName -- res ) Call 3-arg (id,id,id) method returning id", in: objc) { vm in
        let selName = try vm.popString()
        let a3H = try vm.pop()
        let a2H = try vm.pop()
        let a1H = try vm.pop()
        let handle = try vm.pop()
        let out = MainActor.assumeIsolated { () -> Int64 in
            guard let target = store.resolve(handle),
                  let a1 = store.resolve(a1H),
                  let a2 = store.resolve(a2H),
                  let a3 = store.resolve(a3H) else { return 0 }
            let sel = sel_registerName(selName)
            guard let method = resolveMethod(on: target, selector: sel) else { return 0 }
            typealias Fn = @convention(c) (AnyObject, Selector, AnyObject, AnyObject, AnyObject) -> Unmanaged<AnyObject>?
            let imp = unsafeBitCast(method_getImplementation(method), to: Fn.self)
            let ret = imp(target, sel, a1, a2, a3)?.takeUnretainedValue()
            return store.retain(ret)
        }
        try vm.push(out)
    }

    vm.define("MAKE-BLOCK0", doc: "( action -- handle ) Create an Objective-C ()->Void block invoking Shmorth action", in: objc) { vm in
        let action = try vm.popString()
        let block: @convention(block) () -> Void = {
            Task { @MainActor in
                runAction(action)
            }
        }
        let h = MainActor.assumeIsolated { store.retain(block as AnyObject) }
        try vm.push(h)
    }

    vm.define("MAKE-BLOCK-STR", doc: "( action -- handle ) Create an Objective-C (NSString?)->Void block passing string in LAST-ARG", in: objc) { vm in
        let action = try vm.popString()
        let block: @convention(block) (NSString?) -> Void = { arg in
            let text = (arg as String?) ?? ""
            Task { @MainActor in
                store.lastBlockString = text
                runAction(action)
            }
        }
        let h = MainActor.assumeIsolated { store.retain(block as AnyObject) }
        try vm.push(h)
    }

    vm.define("MAKE-BLOCK-INT", doc: "( action -- handle ) Create an Objective-C (NSInteger)->Void block passing int in LAST-INT", in: objc) { vm in
        let action = try vm.popString()
        let block: @convention(block) (Int) -> Void = { arg in
            let val = Int64(arg)
            Task { @MainActor in
                store.lastBlockInt = val
                runAction(action)
            }
        }
        let h = MainActor.assumeIsolated { store.retain(block as AnyObject) }
        try vm.push(h)
    }

    vm.define("LAST-ARG", doc: "( -- cstr ) Last string received by a MAKE-BLOCK-STR callback", in: objc) { vm in
        let s = MainActor.assumeIsolated { store.lastBlockString }
        try vm.push(string: s)
    }

    vm.define("LAST-INT", doc: "( -- n ) Last integer received by a MAKE-BLOCK-INT callback", in: objc) { vm in
        let n = MainActor.assumeIsolated { store.lastBlockInt }
        try vm.push(n)
    }

    vm.define("CALL-BLOCK0", doc: "( handle -- ) Invoke a retained ()->Void block handle", in: objc) { vm in
        let h = try vm.pop()
        MainActor.assumeIsolated {
            guard let obj = store.resolve(h) else { return }
            let block = unsafeBitCast(obj, to: (@convention(block) () -> Void).self)
            block()
        }
    }
}
