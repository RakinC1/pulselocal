import SwiftUI

struct LaunchView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isAnimating = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [AppTheme.ink, Color(red: 0.03, green: 0.29, blue: 0.31)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            Circle()
                .fill(AppTheme.teal.opacity(0.16))
                .frame(width: 330, height: 330)
                .scaleEffect(isAnimating && !reduceMotion ? 1.18 : 0.82)
                .opacity(isAnimating ? 0.1 : 0.7)
                .animation(
                    reduceMotion ? nil : .easeOut(duration: 1.6).repeatForever(autoreverses: false),
                    value: isAnimating
                )

            VStack(spacing: 18) {
                ZStack {
                    Circle()
                        .fill(.white.opacity(0.12))
                        .frame(width: 112, height: 112)
                    Image(systemName: "cross.case.fill")
                        .font(.system(size: 52, weight: .semibold))
                        .foregroundStyle(AppTheme.mint)
                        .symbolEffect(.pulse, options: .repeating, value: isAnimating)
                }

                Text("PulseLocal")
                    .font(.largeTitle.weight(.bold))
                    .foregroundStyle(.white)
                Text("Official health notices. Close to home.")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.72))
            }
            .scaleEffect(isAnimating ? 1 : 0.92)
            .opacity(isAnimating ? 1 : 0)
            .animation(.spring(response: 0.7, dampingFraction: 0.8), value: isAnimating)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("PulseLocal. Official health notices close to home.")
        .onAppear { isAnimating = true }
    }
}

struct OnboardingView: View {
    let onContinue: () -> Void

    var body: some View {
        ZStack {
            AppTheme.canvas.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    VStack(alignment: .leading, spacing: 12) {
                        Image(systemName: "location.circle.fill")
                            .font(.system(size: 56))
                            .foregroundStyle(AppTheme.teal)
                            .accessibilityHidden(true)
                        Text("Health context for where you are")
                            .font(.largeTitle.bold())
                            .foregroundStyle(AppTheme.ink)
                        Text("PulseLocal matches official outbreak notices to your approximate location and finds nearby care. Your location is used on-device for these searches and is not stored by this app.")
                            .font(.body)
                            .foregroundStyle(.secondary)
                    }

                    VStack(spacing: 14) {
                        FeatureRow(icon: "shield.checkered", title: "Official notices", detail: "Recent Disease Outbreak News from the World Health Organization")
                        FeatureRow(icon: "cross.case", title: "Care nearby", detail: "Hospitals and public-health offices from Apple Maps")
                        FeatureRow(icon: "list.clipboard", title: "Safer next steps", detail: "Plain-language do’s and don’ts, with links to the source")
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Label("Important", systemImage: "exclamationmark.triangle.fill")
                            .font(.headline)
                            .foregroundStyle(AppTheme.amber)
                        Text("PulseLocal is informational. It does not diagnose illness, replace local authorities, or guarantee that no illness is present when no notice is matched.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .appCard()

                    Button(action: onContinue) {
                        Text("Continue")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 5)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .accessibilityHint("Opens the app. Location permission is requested only when you choose Use My Location.")
                }
                .padding(24)
                .frame(maxWidth: 720)
                .frame(maxWidth: .infinity)
            }
        }
    }
}

private struct FeatureRow: View {
    let icon: String
    let title: String
    let detail: String

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(AppTheme.teal)
                .frame(width: 34)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.headline)
                Text(detail).font(.subheadline).foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
    }
}
