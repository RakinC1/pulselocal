import SwiftUI

enum AppTheme {
    static let ink = Color(red: 0.04, green: 0.12, blue: 0.20)
    static let teal = Color(red: 0.08, green: 0.63, blue: 0.58)
    static let mint = Color(red: 0.78, green: 0.95, blue: 0.90)
    static let coral = Color(red: 0.93, green: 0.36, blue: 0.30)
    static let amber = Color(red: 0.96, green: 0.65, blue: 0.18)
    static let canvas = Color(red: 0.96, green: 0.98, blue: 0.98)
}

struct AppCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(18)
            .background(.background)
            .clipShape(.rect(cornerRadius: 22))
            .shadow(color: AppTheme.ink.opacity(0.07), radius: 16, y: 7)
    }
}

extension View {
    func appCard() -> some View {
        modifier(AppCardModifier())
    }
}
