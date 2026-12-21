import Foundation
import Shmorth
import SwiftUI
import WebKit

private func makeWebVocabulary(_ name: String, doc: String, on vm: ShmorthVM) -> ShmorthVocab? {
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
final class ShmorthWebStore: ObservableObject {
    @Published var title: String = "Web"
    @Published var isPresented: Bool = false
    @Published var urlString: String?
    @Published var htmlString: String?
    @Published var lastJSResult: String = ""
    weak var webView: WKWebView?

    func clear() {
        urlString = nil
        htmlString = nil
        lastJSResult = ""
    }

    func evalJS(_ script: String) {
        webView?.evaluateJavaScript(script) { [weak self] result, error in
            let text = error?.localizedDescription ?? result.map { String(describing: $0) } ?? ""
            Task { @MainActor in
                self?.lastJSResult = text
            }
        }
    }
}

private struct ShmorthWKWebView: UIViewRepresentable {
    @ObservedObject var store: ShmorthWebStore

    func makeUIView(context: Context) -> WKWebView {
        let wv = WKWebView()
        store.webView = wv
        return wv
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        if let html = store.htmlString {
            if uiView.tag != html.hashValue {
                uiView.tag = html.hashValue
                uiView.loadHTMLString(html, baseURL: nil)
            }
        } else if let raw = store.urlString, let url = URL(string: raw), uiView.url != url {
            uiView.load(URLRequest(url: url))
        }
    }
}

struct ShmorthWebSheet: View {
    @ObservedObject var store: ShmorthWebStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ShmorthWKWebView(store: store)
                .navigationTitle(store.title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Close") { dismiss() }
                    }
                }
        }
    }
}

@MainActor
func registerShmorthWebPrimitives(on vm: ShmorthVM, store: ShmorthWebStore) {
    guard let web = makeWebVocabulary("WEB", doc: "( -- ) Embedded WKWebView sheet", on: vm) else { return }

    vm.define("SHOW", doc: "( -- ) Present the WebKit sheet", in: web) { _ in
        MainActor.assumeIsolated { store.isPresented = true }
    }
    vm.define("HIDE", doc: "( -- ) Dismiss the WebKit sheet", in: web) { _ in
        MainActor.assumeIsolated { store.isPresented = false }
    }
    vm.define("TITLE", doc: "( cstr -- ) Set WebKit sheet title", in: web) { vm in
        let t = try vm.popString()
        MainActor.assumeIsolated { store.title = t }
    }
    vm.define("LOAD-URL", doc: "( url -- ) Load a web URL in WKWebView", in: web) { vm in
        let u = try vm.popString()
        MainActor.assumeIsolated {
            store.htmlString = nil
            store.urlString = u
        }
    }
    vm.define("LOAD-HTML", doc: "( html -- ) Render raw HTML string in WKWebView", in: web) { vm in
        let h = try vm.popString()
        MainActor.assumeIsolated {
            store.urlString = nil
            store.htmlString = h
        }
    }
    vm.define("EVAL-JS", doc: "( script -- ) Evaluate JavaScript in WKWebView", in: web) { vm in
        let js = try vm.popString()
        MainActor.assumeIsolated { store.evalJS(js) }
    }
    vm.define("LAST-RESULT", doc: "( -- cstr ) Last JavaScript evaluation result", in: web) { vm in
        let r = MainActor.assumeIsolated { store.lastJSResult }
        try vm.push(string: r)
    }
}
