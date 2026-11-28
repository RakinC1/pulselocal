import SwiftUI

struct DashboardView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            NavigationStack {
                DashboardView(model: DashboardModel.preview())
            }
            .previewDisplayName("Dashboard — matched notice")

            OnboardingView(onContinue: {})
                .previewDisplayName("First launch")

            NavigationStack {
                SafetyView(model: DashboardModel.preview())
            }
            .previewDisplayName("Safety guidance")
        }
    }
}
