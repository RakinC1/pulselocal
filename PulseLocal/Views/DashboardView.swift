import SwiftUI

struct DashboardView: View {
    @ObservedObject var model: DashboardModel
    @State private var showingAbout = false

    var body: some View {
        ZStack {
            AppTheme.canvas.ignoresSafeArea()
            ScrollView {
                LazyVStack(spacing: 22) {
                    locationHeader

                    if let errorMessage = model.errorMessage {
                        ErrorBanner(message: errorMessage)
                    }

                    if model.location == nil {
                        LocationRequiredView {
                            Task { await model.requestLocationAndRefresh() }
                        }
                    } else {
                        noticeStatus
                        noticesPreview
                        contactSection
                        nearbyPreview
                        disclaimer
                    }
                }
                .padding(20)
                .frame(maxWidth: 760)
                .frame(maxWidth: .infinity)
            }
            .refreshable {
                guard model.location != nil else { return }
                await model.refresh()
            }
        }
        .navigationTitle("PulseLocal")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("About PulseLocal", systemImage: "info.circle") {
                    showingAbout = true
                }
            }
        }
        .sheet(isPresented: $showingAbout) {
            AboutView()
        }
        .sensoryFeedback(.success, trigger: model.lastUpdated)
    }

    private var locationHeader: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle().fill(AppTheme.mint)
                Image(systemName: "location.fill")
                    .foregroundStyle(AppTheme.teal)
                    .accessibilityHidden(true)
            }
            .frame(width: 46, height: 46)

            VStack(alignment: .leading, spacing: 2) {
                Text(model.location?.displayName ?? "Your area")
                    .font(.headline)
                    .foregroundStyle(AppTheme.ink)
                    .lineLimit(2)
                Text(updateText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if model.phase == .locating || model.phase == .loading {
                ProgressView().controlSize(.small)
            } else if model.location != nil {
                Button("Refresh", systemImage: "arrow.clockwise") {
                    Task { await model.refresh() }
                }
                .labelStyle(.iconOnly)
                .buttonStyle(.bordered)
                .accessibilityHint("Refresh notices, hospitals, and local contacts")
            }
        }
        .accessibilityElement(children: .contain)
    }

    private var noticeStatus: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 13) {
                Image(systemName: model.localAlerts.isEmpty ? "checkmark.shield.fill" : "exclamationmark.shield.fill")
                    .font(.system(size: 34))
                    .foregroundStyle(model.localAlerts.isEmpty ? AppTheme.teal : AppTheme.coral)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 5) {
                    Text(model.localAlerts.isEmpty ? "No matched WHO notice" : "Matched public-health notice")
                        .font(.title3.bold())
                        .foregroundStyle(AppTheme.ink)
                    Text(statusDetail)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            if !model.notificationsEnabled {
                Button("Turn On Notice Alerts", systemImage: "bell.badge") {
                    Task { await model.enableNotifications() }
                }
                .buttonStyle(.bordered)
                .font(.subheadline.weight(.semibold))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .appCard()
    }

    @ViewBuilder
    private var noticesPreview: some View {
        if !model.localAlerts.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader("For your area", subtitle: "Location matched from WHO notice text")
                ForEach(model.localAlerts.prefix(3)) { alert in
                    NavigationLink(value: alert) {
                        AlertRow(alert: alert, isLocal: true)
                    }
                    .buttonStyle(.plain)
                    if alert.id != model.localAlerts.prefix(3).last?.id { Divider() }
                }
            }
            .appCard()
            .navigationDestination(for: HealthAlert.self) { alert in
                AlertDetailView(alert: alert)
            }
        }
    }

    @ViewBuilder
    private var contactSection: some View {
        let contacts = [model.localHealthAuthority, model.nationalHealthContact].compactMap { $0 }
        if !contacts.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader("Talk to a health authority", subtitle: "Confirm advice with a qualified local source")
                ForEach(contacts, id: \.self) { contact in
                    ContactCard(contact: contact)
                }
            }
        }
    }

    @ViewBuilder
    private var nearbyPreview: some View {
        if let hospital = model.hospitals.first {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader("Nearest hospital", subtitle: hospital.distanceText)
                HospitalRow(hospital: hospital)
            }
            .appCard()
        }
    }

    private var disclaimer: some View {
        Label(
            "Not medical advice. Matching is based on place names in official notices and can miss events or include notices outside your exact area.",
            systemImage: "info.circle"
        )
        .font(.footnote)
        .foregroundStyle(.secondary)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var updateText: String {
        if let lastUpdated = model.lastUpdated {
            "Updated \(lastUpdated.formatted(.relative(presentation: .named)))"
        } else {
            "Ready when you are"
        }
    }

    private var statusDetail: String {
        if model.localAlerts.isEmpty {
            return "This means no recent notice in the retrieved feed matched your locality or country—not that illness is absent."
        }
        return "\(model.localAlerts.count) recent WHO notice\(model.localAlerts.count == 1 ? "" : "s") matched your location terms. Review the source and local guidance."
    }
}

struct AboutView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("What PulseLocal does") {
                    Text("Matches recent WHO Disease Outbreak News text to your locality, region, or country. It also searches Apple Maps for nearby hospitals and public-health offices.")
                }
                Section("What it does not do") {
                    Text("It does not inspect medical records, diagnose symptoms, measure infection rates, or prove that an area is safe.")
                }
                Section("Sources") {
                    Link("WHO Disease Outbreak News", destination: URL(string: "https://www.who.int/emergencies/disease-outbreak-news")!)
                    Link("Apple Maps", destination: URL(string: "https://www.apple.com/maps/")!)
                }
                Section("Privacy") {
                    Text("Location is requested only while the app is in use. This version does not create an account or send your location to a PulseLocal server.")
                }
            }
            .navigationTitle("About")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
