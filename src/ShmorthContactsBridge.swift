import Contacts
import Foundation
import Shmorth

private func makeContactsVocabulary(_ name: String, doc: String, on vm: ShmorthVM) -> ShmorthVocab? {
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

@MainActor
final class ShmorthContactsManager {
    private let store = CNContactStore()

    func requestAuth() {
        store.requestAccess(for: .contacts) { _, _ in }
    }

    func count() -> Int64 {
        let req = CNContactFetchRequest(keysToFetch: [CNContactIdentifierKey as CNKeyDescriptor])
        var total: Int64 = 0
        try? store.enumerateContacts(with: req) { _, _ in total += 1 }
        return total
    }

    func search(name: String) -> String {
        let keys: [CNKeyDescriptor] = [
            CNContactGivenNameKey as CNKeyDescriptor,
            CNContactFamilyNameKey as CNKeyDescriptor,
            CNContactPhoneNumbersKey as CNKeyDescriptor
        ]
        let predicate = CNContact.predicateForContacts(matchingName: name)
        guard let results = try? store.unifiedContacts(matching: predicate, keysToFetch: keys) else {
            return ""
        }
        return results.map { c in
            let full = "\(c.givenName) \(c.familyName)".trimmingCharacters(in: .whitespaces)
            let phone = c.phoneNumbers.first?.value.stringValue ?? ""
            return phone.isEmpty ? full : "\(full)\t\(phone)"
        }.joined(separator: "\n")
    }
}

@MainActor
func registerShmorthContactsPrimitives(on vm: ShmorthVM, manager: ShmorthContactsManager) {
    guard let contacts = makeContactsVocabulary("CONTACTS", doc: "( -- ) Address book access via Contacts framework", on: vm) else { return }

    vm.define("AUTH", doc: "( -- ) Request Contacts access permission", in: contacts) { _ in
        MainActor.assumeIsolated { manager.requestAuth() }
    }
    vm.define("COUNT", doc: "( -- n ) Return total contact count", in: contacts) { vm in
        let n = MainActor.assumeIsolated { manager.count() }
        try vm.push(n)
    }
    vm.define("SEARCH", doc: "( name -- cstr ) Search contacts by name (tab-separated name/phone lines)", in: contacts) { vm in
        let q = try vm.popString()
        let out = MainActor.assumeIsolated { manager.search(name: q) }
        try vm.push(string: out)
    }
}
