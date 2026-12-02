import Combine
import CoreMotion
import SwiftUI
import UIKit

/// Wykrywa ruchy telefonu na podstawie akcelerometru (wymaganie a).
///
/// - Potrząśnięcie: chwilowe przyspieszenie > `shakeThreshold` g.
/// - Przechylenie w lewo/prawo: składowa grawitacji na osi X
///   (po wygładzeniu filtrem dolnoprzepustowym) przekracza `tiltThreshold` g.
///   Kolejne przechylenie zadziała dopiero po powrocie telefonu do pionu.
///
/// CoreMotion podaje przyspieszenie w jednostkach g (1 g ≈ 9,81 m/s²).
final class MotionDetector {
    var onShake: () -> Void = {}
    var onTiltLeft: () -> Void = {}
    var onTiltRight: () -> Void = {}

    private let manager = CMMotionManager()
    private var gravityX = 0.0
    private var lastShake = Date.distantPast
    private var tiltArmed = false // true = telefon był w pionie, można wykryć przechylenie

    private let shakeThreshold = 2.5   // g
    private let shakeCooldown = 1.0    // s
    private let tiltThreshold = 0.5    // g, ok. 30° przechylenia
    private let neutralThreshold = 0.2 // g, ok. 12° – "telefon prosto"
    private let alpha = 0.8

    func start() {
        // Symulator nie ma akcelerometru – wtedy po prostu nic nie robimy.
        guard manager.isAccelerometerAvailable, !manager.isAccelerometerActive else { return }
        tiltArmed = false
        manager.accelerometerUpdateInterval = 1.0 / 50.0
        manager.startAccelerometerUpdates(to: .main) { [weak self] data, _ in
            guard let self, let a = data?.acceleration else { return }
            self.handle(a)
        }
    }

    func stop() {
        manager.stopAccelerometerUpdates()
    }

    private func handle(_ a: CMAcceleration) {
        let now = Date()

        // 1) Potrząśnięcie – liczone na surowych wartościach
        let force = (a.x * a.x + a.y * a.y + a.z * a.z).squareRoot()
        if force > shakeThreshold, now.timeIntervalSince(lastShake) > shakeCooldown {
            lastShake = now
            tiltArmed = false // potrząśnięcie nie może zostać uznane za przechylenie
            onShake()
            return
        }
        if now.timeIntervalSince(lastShake) < shakeCooldown { return }

        // 2) Przechylenie – na wygładzonej grawitacji (filtr dolnoprzepustowy)
        gravityX = alpha * gravityX + (1 - alpha) * a.x

        if abs(gravityX) < neutralThreshold {
            tiltArmed = true
        } else if tiltArmed {
            // iOS: prawa krawędź w dół -> X dodatnie; lewa krawędź w dół -> X ujemne
            if gravityX > tiltThreshold {
                tiltArmed = false
                onTiltRight()
            } else if gravityX < -tiltThreshold {
                tiltArmed = false
                onTiltLeft()
            }
        }
    }
}

// MARK: - Systemowy gest potrząśnięcia (działa też w symulatorze: Device → Shake)

extension Notification.Name {
    static let deviceDidShake = Notification.Name("deviceDidShake")
    static let simulatorTiltLeft = Notification.Name("simulatorTiltLeft")
    static let simulatorTiltRight = Notification.Name("simulatorTiltRight")
}

extension UIWindow {
    open override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        if motion == .motionShake {
            NotificationCenter.default.post(name: .deviceDidShake, object: nil)
        }
        super.motionEnded(motion, with: event)
    }
}

// MARK: - Tryb testowy w symulatorze: strzałki ← / → udają przechylenie
// Symulator nie ma akcelerometru. Ten kod kompiluje się TYLKO dla symulatora,
// na prawdziwym iPhonie działa wyłącznie akcelerometr.

#if targetEnvironment(simulator)
extension UIWindow {
    open override func pressesBegan(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
        var handled = false
        for press in presses {
            switch press.key?.keyCode {
            case .keyboardLeftArrow:
                NotificationCenter.default.post(name: .simulatorTiltLeft, object: nil)
                handled = true
            case .keyboardRightArrow:
                NotificationCenter.default.post(name: .simulatorTiltRight, object: nil)
                handled = true
            default:
                break
            }
        }
        if !handled {
            super.pressesBegan(presses, with: event)
        }
    }
}
#endif

// MARK: - Podłączenie do widoku SwiftUI

private struct MotionControlsModifier: ViewModifier {
    let onShake: () -> Void
    let onTiltLeft: () -> Void
    let onTiltRight: () -> Void

    @State private var detector = MotionDetector()

    func body(content: Content) -> some View {
        content
            .onAppear {
                detector.onShake = onShake
                detector.onTiltLeft = onTiltLeft
                detector.onTiltRight = onTiltRight
                detector.start()
            }
            .onDisappear {
                detector.stop()
            }
            .onReceive(NotificationCenter.default.publisher(for: .deviceDidShake)) { _ in
                onShake()
            }
            // Wysyłane tylko w symulatorze (strzałki na klawiaturze)
            .onReceive(NotificationCenter.default.publisher(for: .simulatorTiltLeft)) { _ in
                onTiltLeft()
            }
            .onReceive(NotificationCenter.default.publisher(for: .simulatorTiltRight)) { _ in
                onTiltRight()
            }
    }
}

extension View {
    /// Włącza akcelerometr, gdy widok jest na ekranie, i wyłącza go po zniknięciu.
    func motionControls(
        onShake: @escaping () -> Void,
        onTiltLeft: @escaping () -> Void,
        onTiltRight: @escaping () -> Void
    ) -> some View {
        modifier(MotionControlsModifier(onShake: onShake, onTiltLeft: onTiltLeft, onTiltRight: onTiltRight))
    }
}
