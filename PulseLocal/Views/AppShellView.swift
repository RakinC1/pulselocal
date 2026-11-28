import SwiftUI

struct AppShellView: View {
    let model: DashboardModel

    var body: some View {
        TabView {
            Tab("Overview", systemImage: "shield.lefthalf.filled") {
                NavigationStack {
                    DashboardView(model: model)
                }
            }

            Tab("Notices", systemImage: "bell.badge") {
                NavigationStack {
                    AlertsView(model: model)
                }
            }

            Tab("Nearby", systemImage: "cross.case.fill") {
                NavigationStack {
                    NearbyView(model: model)
                }
            }

            Tab("Safety", systemImage: "checklist") {
                NavigationStack {
                    SafetyView(model: model)
                }
            }
        }
    }
}
