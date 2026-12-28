import SwiftUI

extension Color {
    /// Зелёный, как обложка старого словаря; в тёмной теме светлее.
    static let brand = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.36, green: 0.78, blue: 0.62, alpha: 1)
            : UIColor(red: 0.05, green: 0.42, blue: 0.32, alpha: 1)
    })
    /// Цвет текста поверх заливки `brand`.
    static let onBrand = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark ? .black : .white
    })
}

struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(Color.onBrand)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(Color.brand, in: .rect(cornerRadius: 16))
            .opacity(!isEnabled ? 0.4 : configuration.isPressed ? 0.75 : 1)
    }
}

struct SpeakButton: View {
    let text: String

    var body: some View {
        Button { Speaker.shared.say(text) } label: {
            Image(systemName: "speaker.wave.2.fill")
                .frame(width: 44, height: 44)
                .contentShape(.rect)
        }
        .buttonStyle(.borderless)
        .tint(.brand)
        .accessibilityLabel("Произнести")
    }
}
