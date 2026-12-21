import AVFoundation
import CoreLocation
import CoreMotion
import Foundation
import Shmorth

private func makeSMVocabulary(_ name: String, doc: String, on vm: ShmorthVM) -> ShmorthVocab? {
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

// MARK: - LOCATION Manager

@MainActor
final class ShmorthLocationManager: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    var lastLocation: CLLocation?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
    }

    func requestAuth() {
        manager.requestWhenInUseAuthorization()
    }

    func start() {
        manager.startUpdatingLocation()
    }

    func stop() {
        manager.stopUpdatingLocation()
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let latest = locations.last else { return }
        Task { @MainActor in
            self.lastLocation = latest
        }
    }
}

// MARK: - MOTION Manager

@MainActor
final class ShmorthMotionManager {
    private let manager = CMMotionManager()
    var accel: (x: Double, y: Double, z: Double) = (0, 0, 0)
    var gyro: (x: Double, y: Double, z: Double) = (0, 0, 0)

    func start() {
        if manager.isAccelerometerAvailable {
            manager.accelerometerUpdateInterval = 1.0 / 30.0
            manager.startAccelerometerUpdates(to: .main) { [weak self] data, _ in
                guard let a = data?.acceleration else { return }
                self?.accel = (a.x, a.y, a.z)
            }
        }
        if manager.isGyroAvailable {
            manager.gyroUpdateInterval = 1.0 / 30.0
            manager.startGyroUpdates(to: .main) { [weak self] data, _ in
                guard let r = data?.rotationRate else { return }
                self?.gyro = (r.x, r.y, r.z)
            }
        }
    }

    func stop() {
        manager.stopAccelerometerUpdates()
        manager.stopGyroUpdates()
    }
}

// MARK: - AUDIO Manager

@MainActor
final class ShmorthAudioManager {
    private var player: AVAudioPlayer?
    private var recorder: AVAudioRecorder?

    func startRecording(path: String) -> Bool {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try session.setActive(true)
            let url = URL(fileURLWithPath: path)
            let settings: [String: Any] = [
                AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
                AVSampleRateKey: 44100.0,
                AVNumberOfChannelsKey: 1,
                AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
            ]
            let rec = try AVAudioRecorder(url: url, settings: settings)
            rec.prepareToRecord()
            recorder = rec
            return rec.record()
        } catch {
            return false
        }
    }

    func stopRecording() {
        recorder?.stop()
        recorder = nil
    }

    var isRecording: Bool { recorder?.isRecording ?? false }

    func playFile(path: String) -> Bool {
        let url = URL(fileURLWithPath: path)
        do {
            let p = try AVAudioPlayer(contentsOf: url)
            p.prepareToPlay()
            player = p
            return p.play()
        } catch {
            return false
        }
    }

    func stop() {
        player?.stop()
        player?.currentTime = 0
    }

    func pause() {
        player?.pause()
    }

    func resume() {
        player?.play()
    }

    var isPlaying: Bool { player?.isPlaying ?? false }
    var duration: Double { player?.duration ?? 0 }
    var position: Double { player?.currentTime ?? 0 }

    func setVolume(_ vol: Float) {
        player?.volume = max(0, min(1, vol))
    }
}

// MARK: - Registration

@MainActor
func registerShmorthSensorsMediaPrimitives(
    on vm: ShmorthVM,
    locationManager: ShmorthLocationManager,
    motionManager: ShmorthMotionManager,
    audioManager: ShmorthAudioManager
) {
    // MARK: LOCATION
    if let loc = makeSMVocabulary("LOCATION", doc: "( -- ) GPS / CoreLocation primitives", on: vm) {
        vm.define("AUTH", doc: "( -- ) Request when-in-use location permission", in: loc) { _ in
            MainActor.assumeIsolated { locationManager.requestAuth() }
        }
        vm.define("START", doc: "( -- ) Start location updates", in: loc) { _ in
            MainActor.assumeIsolated { locationManager.start() }
        }
        vm.define("STOP", doc: "( -- ) Stop location updates", in: loc) { _ in
            MainActor.assumeIsolated { locationManager.stop() }
        }
        vm.define("LAT", doc: "( -- f ) Last latitude in degrees", in: loc) { vm in
            let v = MainActor.assumeIsolated { locationManager.lastLocation?.coordinate.latitude ?? 0 }
            try vm.push(real: v)
        }
        vm.define("LON", doc: "( -- f ) Last longitude in degrees", in: loc) { vm in
            let v = MainActor.assumeIsolated { locationManager.lastLocation?.coordinate.longitude ?? 0 }
            try vm.push(real: v)
        }
        vm.define("ALT", doc: "( -- f ) Last altitude in meters", in: loc) { vm in
            let v = MainActor.assumeIsolated { locationManager.lastLocation?.altitude ?? 0 }
            try vm.push(real: v)
        }
        vm.define("SPEED", doc: "( -- f ) Last speed in m/s", in: loc) { vm in
            let v = MainActor.assumeIsolated { locationManager.lastLocation?.speed ?? -1 }
            try vm.push(real: v)
        }
        vm.define("ACCURACY", doc: "( -- f ) Horizontal accuracy in meters", in: loc) { vm in
            let v = MainActor.assumeIsolated { locationManager.lastLocation?.horizontalAccuracy ?? -1 }
            try vm.push(real: v)
        }
    }

    // MARK: MOTION
    if let mot = makeSMVocabulary("MOTION", doc: "( -- ) Accelerometer and gyroscope via CoreMotion", on: vm) {
        vm.define("START", doc: "( -- ) Start accelerometer and gyro updates", in: mot) { _ in
            MainActor.assumeIsolated { motionManager.start() }
        }
        vm.define("STOP", doc: "( -- ) Stop accelerometer and gyro updates", in: mot) { _ in
            MainActor.assumeIsolated { motionManager.stop() }
        }
        vm.define("ACCEL-X", doc: "( -- f ) Accelerometer X (g)", in: mot) { vm in
            let v = MainActor.assumeIsolated { motionManager.accel.x }
            try vm.push(real: v)
        }
        vm.define("ACCEL-Y", doc: "( -- f ) Accelerometer Y (g)", in: mot) { vm in
            let v = MainActor.assumeIsolated { motionManager.accel.y }
            try vm.push(real: v)
        }
        vm.define("ACCEL-Z", doc: "( -- f ) Accelerometer Z (g)", in: mot) { vm in
            let v = MainActor.assumeIsolated { motionManager.accel.z }
            try vm.push(real: v)
        }
        vm.define("GYRO-X", doc: "( -- f ) Gyroscope X (rad/s)", in: mot) { vm in
            let v = MainActor.assumeIsolated { motionManager.gyro.x }
            try vm.push(real: v)
        }
        vm.define("GYRO-Y", doc: "( -- f ) Gyroscope Y (rad/s)", in: mot) { vm in
            let v = MainActor.assumeIsolated { motionManager.gyro.y }
            try vm.push(real: v)
        }
        vm.define("GYRO-Z", doc: "( -- f ) Gyroscope Z (rad/s)", in: mot) { vm in
            let v = MainActor.assumeIsolated { motionManager.gyro.z }
            try vm.push(real: v)
        }
    }

    // MARK: AUDIO
    if let aud = makeSMVocabulary("AUDIO", doc: "( -- ) Audio playback via AVAudioPlayer", on: vm) {
        vm.define("PLAY-FILE", doc: "( path -- flag ) Play local audio file (-1 on success)", in: aud) { vm in
            let path = try vm.popString()
            let ok = MainActor.assumeIsolated { audioManager.playFile(path: path) }
            try vm.push(ok ? -1 : 0)
        }
        vm.define("STOP", doc: "( -- ) Stop playback and rewind", in: aud) { _ in
            MainActor.assumeIsolated { audioManager.stop() }
        }
        vm.define("PAUSE", doc: "( -- ) Pause playback", in: aud) { _ in
            MainActor.assumeIsolated { audioManager.pause() }
        }
        vm.define("RESUME", doc: "( -- ) Resume paused playback", in: aud) { _ in
            MainActor.assumeIsolated { audioManager.resume() }
        }
        vm.define("PLAYING?", doc: "( -- flag ) Return -1 if playing", in: aud) { vm in
            let p = MainActor.assumeIsolated { audioManager.isPlaying }
            try vm.push(p ? -1 : 0)
        }
        vm.define("SET-VOL", doc: "( fvol -- ) Set playback volume (0.0..1.0)", in: aud) { vm in
            let v = try vm.popReal()
            MainActor.assumeIsolated { audioManager.setVolume(Float(v)) }
        }
        vm.define("DURATION", doc: "( -- fsec ) Total duration in seconds", in: aud) { vm in
            let d = MainActor.assumeIsolated { audioManager.duration }
            try vm.push(real: d)
        }
        vm.define("POSITION", doc: "( -- fsec ) Current playback position in seconds", in: aud) { vm in
            let pos = MainActor.assumeIsolated { audioManager.position }
            try vm.push(real: pos)
        }
        vm.define("REC-START", doc: "( path -- flag ) Record microphone audio to M4A file", in: aud) { vm in
            let path = try vm.popString()
            let ok = MainActor.assumeIsolated { audioManager.startRecording(path: path) }
            try vm.push(ok ? -1 : 0)
        }
        vm.define("REC-STOP", doc: "( -- ) Stop active audio recording", in: aud) { _ in
            MainActor.assumeIsolated { audioManager.stopRecording() }
        }
        vm.define("RECORDING?", doc: "( -- flag ) Return -1 if currently recording", in: aud) { vm in
            let r = MainActor.assumeIsolated { audioManager.isRecording }
            try vm.push(r ? -1 : 0)
        }
    }
}
