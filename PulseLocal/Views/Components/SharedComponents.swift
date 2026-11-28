import SwiftUI

struct SectionHeader: View {
    let title: String
    let subtitle: String?

    init(_ title: String, subtitle: String? = nil) {
        self.title = title
        self.subtitle = subtitle
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.title2.bold())
                .foregroundStyle(AppTheme.ink)
            if let subtitle {
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct AlertRow: View {
    let alert: HealthAlert
    let isLocal: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 13) {
            Image(systemName: isLocal ? "mappin.and.ellipse" : "globe.americas.fill")
                .font(.title3)
                .foregroundStyle(isLocal ? AppTheme.coral : AppTheme.teal)
                .frame(width: 30, height: 30)
                .background((isLocal ? AppTheme.coral : AppTheme.teal).opacity(0.12))
                .clipShape(.circle)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 7) {
                Text(alert.title)
                    .font(.headline)
                    .foregroundStyle(AppTheme.ink)
                    .lineLimit(3)
                HStack {
                    Text(alert.publishedAt, format: .dateTime.month(.abbreviated).day().year())
                    Text("•")
                    Text(alert.category.rawValue)
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.caption.bold())
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 5)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens the official notice details")
    }
}

struct ErrorBanner: View {
    let message: String

    var body: some View {
        Label(message, systemImage: "wifi.exclamationmark")
            .font(.subheadline)
            .foregroundStyle(AppTheme.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(AppTheme.amber.opacity(0.16))
            .clipShape(.rect(cornerRadius: 15))
    }
}

struct ContactCard: View {
    let contact: PublicHealthContact

    var body: some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack(alignment: .top) {
                Image(systemName: "phone.badge.waveform.fill")
                    .font(.title2)
                    .foregroundStyle(AppTheme.teal)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 3) {
                    Text(contact.name).font(.headline)
                    Text(contact.note).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                }
            }

            HStack {
                if let phoneURL = contact.phoneURL, let phone = contact.phone {
                    Link(destination: phoneURL) {
                        Label(phone, systemImage: "phone.fill")
                    }
                    .buttonStyle(.borderedProminent)
                }
                if let website = contact.website {
                    Link(destination: website) {
                        Label("Website", systemImage: "safari")
                    }
                    .buttonStyle(.bordered)
                }
            }
            .font(.subheadline.weight(.semibold))
        }
        .appCard()
    }
}

struct LocationRequiredView: View {
    let action: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "location.slash.circle")
                .font(.system(size: 46))
                .foregroundStyle(AppTheme.teal)
                .accessibilityHidden(true)
            Text("Location needed")
                .font(.title3.bold())
            Text("Use your location to match notices and find nearby care. PulseLocal requests When In Use access only.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button("Use My Location", systemImage: "location.fill", action: action)
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
        }
        .frame(maxWidth: .infinity)
        .appCard()
    }
}
