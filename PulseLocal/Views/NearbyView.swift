import MapKit
import SwiftUI

struct NearbyView: View {
    @ObservedObject var model: DashboardModel
    @State private var cameraPosition: MapCameraPosition = .automatic

    var body: some View {
        ZStack {
            AppTheme.canvas.ignoresSafeArea()
            if let location = model.location {
                ScrollView {
                    VStack(spacing: 20) {
                        Map(position: $cameraPosition) {
                            Marker("You", systemImage: "location.fill", coordinate: location.coordinate)
                                .tint(AppTheme.teal)
                            ForEach(model.hospitals) { hospital in
                                Marker(hospital.name, systemImage: "cross.case.fill", coordinate: hospital.coordinate)
                                    .tint(AppTheme.coral)
                            }
                        }
                        .frame(minHeight: 320)
                        .clipShape(.rect(cornerRadius: 24))
                        .overlay(alignment: .bottomLeading) {
                            Text("Results from Apple Maps")
                                .font(.caption.weight(.medium))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 7)
                                .background(.regularMaterial)
                                .clipShape(.capsule)
                                .padding(12)
                        }

                        VStack(alignment: .leading, spacing: 12) {
                            SectionHeader("Nearby hospitals", subtitle: "Sorted by straight-line distance")
                            if model.hospitals.isEmpty {
                                ContentUnavailableView(
                                    "No hospitals returned",
                                    systemImage: "cross.case",
                                    description: Text("Try refreshing, or search Apple Maps directly.")
                                )
                            } else {
                                ForEach(model.hospitals) { hospital in
                                    HospitalRow(hospital: hospital)
                                    if hospital.id != model.hospitals.last?.id { Divider() }
                                }
                            }
                        }
                        .appCard()

                        if let authority = model.localHealthAuthority {
                            VStack(alignment: .leading, spacing: 12) {
                                SectionHeader("Nearby health authority")
                                ContactCard(contact: authority)
                            }
                        }

                        Text("Call ahead when possible. Map listings, hours, phone numbers, and service availability can change.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .padding(20)
                    .frame(maxWidth: 760)
                    .frame(maxWidth: .infinity)
                }
                .task(id: location.latitude) {
                    cameraPosition = .region(
                        MKCoordinateRegion(
                            center: location.coordinate,
                            latitudinalMeters: 30_000,
                            longitudinalMeters: 30_000
                        )
                    )
                }
                .refreshable { await model.refresh() }
            } else {
                ScrollView {
                    LocationRequiredView {
                        Task { await model.requestLocationAndRefresh() }
                    }
                    .padding(20)
                }
            }
        }
        .navigationTitle("Care nearby")
    }
}

struct HospitalRow: View {
    let hospital: NearbyPlace

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "cross.case.fill")
                    .font(.title3)
                    .foregroundStyle(AppTheme.coral)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(hospital.name).font(.headline).foregroundStyle(AppTheme.ink)
                    Text(hospital.address).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                }
                Spacer()
                Text(hospital.distanceText)
                    .font(.caption.bold())
                    .foregroundStyle(AppTheme.teal)
            }

            HStack {
                if let directionsURL = hospital.directionsURL {
                    Link(destination: directionsURL) {
                        Label("Directions", systemImage: "arrow.triangle.turn.up.right.diamond.fill")
                    }
                    .buttonStyle(.borderedProminent)
                }
                if let phoneURL = hospital.phoneURL {
                    Link(destination: phoneURL) {
                        Label("Call", systemImage: "phone.fill")
                    }
                    .buttonStyle(.bordered)
                }
            }
            .font(.subheadline.weight(.semibold))
        }
        .padding(.vertical, 5)
        .accessibilityElement(children: .contain)
    }
}
