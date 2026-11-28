import SwiftUI

struct SafetyView: View {
    @ObservedObject var model: DashboardModel

    var body: some View {
        ZStack {
            AppTheme.canvas.ignoresSafeArea()
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 22) {
                    emergencyCard
                    SectionHeader("Everyday prevention", subtitle: "Choose a topic for practical guidance")

                    ForEach(PrecautionCategory.allCases) { category in
                        DisclosureGroup {
                            GuidanceColumns(guidance: .forCategory(category))
                                .padding(.top, 14)
                        } label: {
                            Label(category.rawValue, systemImage: icon(for: category))
                                .font(.headline)
                                .foregroundStyle(AppTheme.ink)
                        }
                        .tint(AppTheme.teal)
                        .appCard()
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader("Get urgent help")
                        Text("Seek emergency care for severe trouble breathing, chest pain, new confusion, fainting, blue or gray lips or skin, uncontrolled bleeding, or another life-threatening symptom.")
                            .font(.body)
                        Text("Warning signs vary. When in doubt, contact local emergency services or a qualified clinician.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .appCard()
                }
                .padding(20)
                .frame(maxWidth: 760)
                .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle("Do’s & don’ts")
    }

    @ViewBuilder
    private var emergencyCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Image(systemName: "sos.circle.fill")
                    .font(.system(size: 38))
                    .foregroundStyle(AppTheme.coral)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Emergency help").font(.title3.bold())
                    Text("For immediate, life-threatening danger only")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            if let number = model.emergencyNumber, let url = Telephone.url(for: number) {
                Link(destination: url) {
                    Label("Call \(number)", systemImage: "phone.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(AppTheme.coral)
                .controlSize(.large)
            } else {
                Text("PulseLocal could not determine the emergency number for this location. Use your local emergency service.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .appCard()
    }

    private func icon(for category: PrecautionCategory) -> String {
        switch category {
        case .respiratory: "lungs.fill"
        case .foodAndWater: "drop.fill"
        case .mosquitoAndTick: "ant.fill"
        case .contact: "person.2.fill"
        case .general: "shield.fill"
        }
    }
}

struct GuidanceColumns: View {
    let guidance: SafetyGuidance

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            GuidanceList(title: "Do", icon: "checkmark.circle.fill", color: AppTheme.teal, items: guidance.dos)
            Divider()
            GuidanceList(title: "Don’t", icon: "xmark.circle.fill", color: AppTheme.coral, items: guidance.donts)
        }
    }
}

private struct GuidanceList: View {
    let title: String
    let icon: String
    let color: Color
    let items: [GuidanceItem]

    var body: some View {
        VStack(alignment: .leading, spacing: 11) {
            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundStyle(color)
            ForEach(items) { item in
                HStack(alignment: .top, spacing: 9) {
                    Circle()
                        .fill(color)
                        .frame(width: 5, height: 5)
                        .padding(.top, 7)
                        .accessibilityHidden(true)
                    Text(item.text)
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.ink)
                }
            }
        }
    }
}
