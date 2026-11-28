import SwiftUI

struct AlertsView: View {
    @ObservedObject var model: DashboardModel

    var body: some View {
        ZStack {
            AppTheme.canvas.ignoresSafeArea()
            if model.location == nil {
                ScrollView {
                    LocationRequiredView {
                        Task { await model.requestLocationAndRefresh() }
                    }
                    .padding(20)
                }
            } else {
                List {
                    Section {
                        if model.localAlerts.isEmpty {
                            ContentUnavailableView(
                                "No matched notices",
                                systemImage: "mappin.slash",
                                description: Text("No recent WHO notice matched the names of your locality, region, or country. This is not an all-clear.")
                            )
                        } else {
                            ForEach(model.localAlerts) { alert in
                                NavigationLink(value: alert) {
                                    AlertRow(alert: alert, isLocal: true)
                                }
                            }
                        }
                    } header: {
                        Text("Matched to your area")
                    }

                    Section {
                        ForEach(model.globalAlerts) { alert in
                            NavigationLink(value: alert) {
                                AlertRow(alert: alert, isLocal: false)
                            }
                        }
                    } header: {
                        Text("Recent worldwide notices")
                    } footer: {
                        Text("Worldwide notices are shown for awareness and are not presented as local risks.")
                    }
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
                .refreshable { await model.refresh() }
            }
        }
        .navigationTitle("Health notices")
        .navigationDestination(for: HealthAlert.self) { alert in
            AlertDetailView(alert: alert)
        }
    }
}

struct AlertDetailView: View {
    let alert: HealthAlert

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 10) {
                    Text(alert.category.rawValue.uppercased())
                        .font(.caption.bold())
                        .foregroundStyle(AppTheme.teal)
                    Text(alert.title)
                        .font(.largeTitle.bold())
                        .foregroundStyle(AppTheme.ink)
                    Text(alert.publishedAt, format: .dateTime.month(.wide).day().year())
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                if !alert.summary.isEmpty {
                    Text(alert.summary)
                        .font(.body)
                        .appCard()
                }

                if !alert.advice.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader("WHO advice")
                        Text(alert.advice).font(.body)
                    }
                    .appCard()
                }

                GuidanceColumns(guidance: .forCategory(alert.category))

                Link(destination: alert.sourceURL) {
                    Label("Read the complete WHO notice", systemImage: "arrow.up.right.square")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)

                Text("This screen summarizes an official notice and general precautions. It is not a personal risk assessment or diagnosis.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding(20)
            .frame(maxWidth: 760)
            .frame(maxWidth: .infinity)
        }
        .background(AppTheme.canvas)
        .navigationTitle("Notice")
        .navigationBarTitleDisplayMode(.inline)
    }
}
