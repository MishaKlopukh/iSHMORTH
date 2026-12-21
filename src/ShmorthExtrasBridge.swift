import Charts
import EventKit
import Foundation
import MapKit
import PhotosUI
import Shmorth
import SwiftUI
import UIKit

private func makeExtrasVocabulary(_ name: String, doc: String, on vm: ShmorthVM) -> ShmorthVocab? {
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

// MARK: - EVENTKIT

@MainActor
final class ShmorthEventKitManager {
    private let store = EKEventStore()
    var lastError: String = ""

    func requestAccess() {
        store.requestAccess(to: .event) { _, _ in }
        store.requestAccess(to: .reminder) { _, _ in }
    }

    func addEvent(title: String, startTimestamp: Double, durationMinutes: Double) -> Bool {
        let event = EKEvent(eventStore: store)
        event.title = title
        let start = Date(timeIntervalSince1970: startTimestamp)
        event.startDate = start
        event.endDate = start.addingTimeInterval(max(60, durationMinutes * 60))
        event.calendar = store.defaultCalendarForNewEvents
        do {
            try store.save(event, span: .thisEvent)
            lastError = ""
            return true
        } catch {
            lastError = error.localizedDescription
            return false
        }
    }

    func addReminder(title: String) -> Bool {
        let rem = EKReminder(eventStore: store)
        rem.title = title
        rem.calendar = store.defaultCalendarForNewReminders()
        do {
            try store.save(rem, commit: true)
            lastError = ""
            return true
        } catch {
            lastError = error.localizedDescription
            return false
        }
    }

    func upcomingEventCount(daysAhead: Int) -> Int64 {
        let start = Date()
        let end = Calendar.current.date(byAdding: .day, value: max(1, daysAhead), to: start) ?? start
        let predicate = store.predicateForEvents(withStart: start, end: end, calendars: nil)
        return Int64(store.events(matching: predicate).count)
    }
}

// MARK: - PHOTOS (PHPickerViewController)

@MainActor
final class ShmorthPhotosManager: NSObject, PHPickerViewControllerDelegate {
    var lastPath: String = ""
    private var callbackXT: Int64 = 0
    private var runAction: (@MainActor (Int64) -> Void)?

    func clear() {
        lastPath = ""
        callbackXT = 0
    }

    func presentPicker(callbackXT: Int64, runAction: @escaping @MainActor (Int64) -> Void) {
        self.callbackXT = callbackXT
        self.runAction = runAction
        guard let scene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: { $0.activationState == .foregroundActive }),
              var top = scene.windows.first(where: { $0.isKeyWindow })?.rootViewController else {
            return
        }
        while let presented = top.presentedViewController {
            top = presented
        }
        var config = PHPickerConfiguration()
        config.selectionLimit = 1
        config.filter = .images
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = self
        top.present(picker, animated: true)
    }

    nonisolated func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        let provider = results.first?.itemProvider
        Task { @MainActor in
            picker.dismiss(animated: true)
        }
        guard let provider, provider.canLoadObject(ofClass: UIImage.self) else { return }
        provider.loadObject(ofClass: UIImage.self) { [weak self] object, _ in
            guard let image = object as? UIImage,
                  let data = image.jpegData(compressionQuality: 0.9) else { return }
            let dest = FileManager.default.temporaryDirectory
                .appendingPathComponent("shmorth-photo-\(UUID().uuidString).jpg")
            try? data.write(to: dest)
            let path = dest.path
            Task { @MainActor in
                self?.lastPath = path
                if let xt = self?.callbackXT, xt != 0 {
                    self?.runAction?(xt)
                }
            }
        }
    }
}

// MARK: - MAP (MapKit)

struct ShmorthMapPin: Identifiable {
    let id: Int64
    let title: String
    let coordinate: CLLocationCoordinate2D
}

@MainActor
final class ShmorthMapStore: ObservableObject {
    @Published var title: String = "Map"
    @Published var isPresented: Bool = false
    @Published var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194),
        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
    )
    @Published private(set) var pins: [ShmorthMapPin] = []
    private var nextID: Int64 = 1

    func clear() {
        pins.removeAll()
        nextID = 1
    }

    func addPin(title: String, lat: Double, lon: Double) {
        let pin = ShmorthMapPin(
            id: nextID,
            title: title,
            coordinate: CLLocationCoordinate2D(latitude: lat, longitude: lon)
        )
        nextID += 1
        pins.append(pin)
    }
}

struct ShmorthMapSheet: View {
    @ObservedObject var store: ShmorthMapStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Map(coordinateRegion: $store.region, annotationItems: store.pins) { pin in
                MapMarker(coordinate: pin.coordinate, tint: .red)
            }
            .navigationTitle(store.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Clear") { store.clear() }
                }
            }
        }
    }
}

// MARK: - CHART (Swift Charts)

struct ShmorthChartPoint: Identifiable {
    let id: Int64
    let label: String
    let value: Double
    let isLine: Bool
}

@MainActor
final class ShmorthChartStore: ObservableObject {
    @Published var title: String = "Chart"
    @Published var isPresented: Bool = false
    @Published private(set) var points: [ShmorthChartPoint] = []
    private var nextID: Int64 = 1

    func clear() {
        points.removeAll()
        nextID = 1
    }

    func addPoint(label: String, value: Double, isLine: Bool) {
        points.append(ShmorthChartPoint(id: nextID, label: label, value: value, isLine: isLine))
        nextID += 1
    }
}

struct ShmorthChartSheet: View {
    @ObservedObject var store: ShmorthChartStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Group {
                if store.points.isEmpty {
                    Text("No chart data.")
                        .foregroundColor(.secondary)
                } else {
                    Chart(store.points) { pt in
                        if pt.isLine {
                            LineMark(
                                x: .value("Label", pt.label),
                                y: .value("Value", pt.value)
                            )
                        } else {
                            BarMark(
                                x: .value("Label", pt.label),
                                y: .value("Value", pt.value)
                            )
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle(store.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Clear") { store.clear() }
                }
            }
        }
    }
}

// MARK: - Registration

@MainActor
func registerShmorthExtrasPrimitives(
    on vm: ShmorthVM,
    eventKitManager: ShmorthEventKitManager,
    photosManager: ShmorthPhotosManager,
    mapStore: ShmorthMapStore,
    chartStore: ShmorthChartStore,
    runAction: @escaping @MainActor (Int64) -> Void
) {
    // MARK: EVENTKIT
    if let ek = makeExtrasVocabulary("EVENTKIT", doc: "( -- ) Calendar and Reminders via EventKit", on: vm) {
        vm.define("AUTH", doc: "( -- ) Request Calendar & Reminders permission", in: ek) { _ in
            MainActor.assumeIsolated { eventKitManager.requestAccess() }
        }
        vm.define("EVENT-ADD", doc: "( title fstartTs fdurationMin -- flag ) Add calendar event", in: ek) { vm in
            let dur = try vm.popReal()
            let ts = try vm.popReal()
            let title = try vm.popString()
            let ok = MainActor.assumeIsolated { eventKitManager.addEvent(title: title, startTimestamp: ts, durationMinutes: dur) }
            try vm.push(ok ? -1 : 0)
        }
        vm.define("REMINDER-ADD", doc: "( title -- flag ) Add a reminder", in: ek) { vm in
            let title = try vm.popString()
            let ok = MainActor.assumeIsolated { eventKitManager.addReminder(title: title) }
            try vm.push(ok ? -1 : 0)
        }
        vm.define("EVENT-COUNT", doc: "( daysAhead -- n ) Count upcoming events", in: ek) { vm in
            let days = Int(try vm.pop())
            let n = MainActor.assumeIsolated { eventKitManager.upcomingEventCount(daysAhead: days) }
            try vm.push(n)
        }
        vm.define("LAST-ERROR", doc: "( -- cstr ) Last EventKit error message", in: ek) { vm in
            let err = MainActor.assumeIsolated { eventKitManager.lastError }
            try vm.push(string: err)
        }
    }

    // MARK: PHOTOS
    if let ph = makeExtrasVocabulary("PHOTOS", doc: "( -- ) Photo library picker via PhotosUI", on: vm) {
        vm.define("PICK", doc: "( xt -- ) Open photo picker; saves selection to temp JPG and invokes xt", in: ph) { vm in
            let xt = try vm.pop()
            MainActor.assumeIsolated { photosManager.presentPicker(callbackXT: xt, runAction: runAction) }
        }
        vm.define("LAST-PATH", doc: "( -- cstr ) File path of last picked photo", in: ph) { vm in
            let p = MainActor.assumeIsolated { photosManager.lastPath }
            try vm.push(string: p)
        }
    }

    // MARK: MAP
    if let map = makeExtrasVocabulary("MAP", doc: "( -- ) Interactive MapKit sheet", on: vm) {
        vm.define("CLEAR", doc: "( -- ) Remove all map pins", in: map) { _ in
            MainActor.assumeIsolated { mapStore.clear() }
        }
        vm.define("SHOW", doc: "( -- ) Present the map sheet", in: map) { _ in
            MainActor.assumeIsolated { mapStore.isPresented = true }
        }
        vm.define("HIDE", doc: "( -- ) Dismiss the map sheet", in: map) { _ in
            MainActor.assumeIsolated { mapStore.isPresented = false }
        }
        vm.define("TITLE", doc: "( cstr -- ) Set map sheet title", in: map) { vm in
            let t = try vm.popString()
            MainActor.assumeIsolated { mapStore.title = t }
        }
        vm.define("REGION", doc: "( flat flon fspan -- ) Center map region", in: map) { vm in
            let span = max(0.001, try vm.popReal())
            let lon = try vm.popReal()
            let lat = try vm.popReal()
            MainActor.assumeIsolated {
                mapStore.region = MKCoordinateRegion(
                    center: CLLocationCoordinate2D(latitude: lat, longitude: lon),
                    span: MKCoordinateSpan(latitudeDelta: span, longitudeDelta: span)
                )
            }
        }
        vm.define("PIN", doc: "( title flat flon -- ) Add a map marker pin", in: map) { vm in
            let lon = try vm.popReal()
            let lat = try vm.popReal()
            let title = try vm.popString()
            MainActor.assumeIsolated { mapStore.addPin(title: title, lat: lat, lon: lon) }
        }
    }

    // MARK: CHART
    if let ch = makeExtrasVocabulary("CHART", doc: "( -- ) Swift Charts bar/line sheet", on: vm) {
        vm.define("CLEAR", doc: "( -- ) Clear all chart data points", in: ch) { _ in
            MainActor.assumeIsolated { chartStore.clear() }
        }
        vm.define("SHOW", doc: "( -- ) Present the chart sheet", in: ch) { _ in
            MainActor.assumeIsolated { chartStore.isPresented = true }
        }
        vm.define("HIDE", doc: "( -- ) Dismiss the chart sheet", in: ch) { _ in
            MainActor.assumeIsolated { chartStore.isPresented = false }
        }
        vm.define("TITLE", doc: "( cstr -- ) Set chart sheet title", in: ch) { vm in
            let t = try vm.popString()
            MainActor.assumeIsolated { chartStore.title = t }
        }
        vm.define("BAR", doc: "( label fval -- ) Add a bar data point", in: ch) { vm in
            let v = try vm.popReal()
            let l = try vm.popString()
            MainActor.assumeIsolated { chartStore.addPoint(label: l, value: v, isLine: false) }
        }
        vm.define("LINE", doc: "( label fval -- ) Add a line data point", in: ch) { vm in
            let v = try vm.popReal()
            let l = try vm.popString()
            MainActor.assumeIsolated { chartStore.addPoint(label: l, value: v, isLine: true) }
        }
    }
}
