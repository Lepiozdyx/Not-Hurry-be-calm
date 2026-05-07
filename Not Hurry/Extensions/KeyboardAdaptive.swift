import SwiftUI
import UIKit

enum KeyboardBottomInset {
    /// Высота полосы снизу экрана под клавиатурой (включая бар предиктов), в pt.
    static func fromNotification(_ notification: Notification) -> CGFloat {
        guard let rect = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else {
            return 0
        }

        let screen = UIScreen.main.bounds
        var inset = max(0, screen.maxY - rect.minY)

        if let window = keyWindow() {
            let kb = window.convert(rect, from: nil)
            if kb.minY < window.bounds.maxY - 2 {
                inset = max(inset, window.bounds.maxY - kb.minY)
            }
        }

        let keyboardIntersectsScreen = rect.minY < screen.maxY - 1
        if keyboardIntersectsScreen, inset < 56, rect.height >= 90 {
            inset = max(inset, rect.height)
        }

        guard inset > 2 else { return 0 }
        return min(inset, screen.height * 0.92)
    }

    private static func keyWindow() -> UIWindow? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let scene = scenes.first(where: { $0.activationState == .foregroundActive }) ?? scenes.first
        guard let scene else { return nil }
        return scene.windows.first(where: \.isKeyWindow) ?? scene.windows.first
    }
}

extension UIApplication {
    static func dismissKeyboard() {
        shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

struct KeyboardAdaptivePaddingModifier: ViewModifier {
    @State private var keyboardInset: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .padding(.bottom, keyboardInset)
            .animation(.easeOut(duration: 0.22), value: keyboardInset)
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillChangeFrameNotification)) { notification in
                keyboardInset = KeyboardBottomInset.fromNotification(notification)
            }
    }
}

extension View {
    func keyboardAdaptivePadding() -> some View {
        modifier(KeyboardAdaptivePaddingModifier())
    }
}
