//
//  PickUpDropMapView.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import CoreLocation
import MapKit
import SwiftUI

/// Interactive Apple MapKit view rendering the 1 km Drone Hub perimeter, straight-line flight path, and live drone marker.
public struct PickUpDropMapView: View {
    // MARK: - Constants

    private enum Constants {
        static let mapSpanMeters: CLLocationDistance = 2_400
        static let zoneStrokeWidth: CGFloat = 2
        static let zoneFillOpacity: Double = 0.5
        static let routeLineWidth: CGFloat = 3
        static let returnLineWidth: CGFloat = 2
        static let pinBadgeSize: CGFloat = 26
    }

    // MARK: - Properties

    private let state: PickUpDropViewState
    private let onTapCoordinate: (GeoCoordinate) -> Void

    @State private var cameraPosition: MapCameraPosition

    // MARK: - Lifecycle

    /// Creates the PickUpDrop map canvas.
    /// - Parameters:
    ///   - state: Current PickUpDrop UI state snapshot.
    ///   - onTapCoordinate: Callback emitted when the user taps directly on the map.
    public init(
        state: PickUpDropViewState,
        onTapCoordinate: @escaping (GeoCoordinate) -> Void
    ) {
        self.state = state
        self.onTapCoordinate = onTapCoordinate
        let initialCenter = CLLocationCoordinate2D(
            latitude: state.droneHubCoordinate.latitude,
            longitude: state.droneHubCoordinate.longitude
        )
        let initialRegion = MKCoordinateRegion(
            center: initialCenter,
            latitudinalMeters: Constants.mapSpanMeters,
            longitudinalMeters: Constants.mapSpanMeters
        )
        _cameraPosition = State(initialValue: .region(initialRegion))
    }

    // MARK: - Body

    public var body: some View {
        MapReader { proxy in
            Map(position: $cameraPosition) {
                zoneOverlayCircle
                hubAnnotation
                pickupAnnotation
                dropAnnotation
                straightFlightPathPolylines
                liveDroneAnnotation
            }
            .onTapGesture { screenPoint in
                handleTap(at: screenPoint, proxy: proxy)
            }
            .onChange(of: state.droneHubCoordinate) { _, updatedHub in
                centerCamera(on: updatedHub)
            }
            .accessibilityIdentifier("pickup_drop_map")
        }
    }

    // MARK: - Map Content Helpers

    private var zoneOverlayCircle: some MapContent {
        MapCircle(center: clCoordinate(state.droneHubCoordinate), radius: state.allowedRadiusMeters)
            .foregroundStyle(AppColors.allowedDeliveryZone.opacity(Constants.zoneFillOpacity))
            .stroke(AppColors.allowedDeliveryZone, lineWidth: Constants.zoneStrokeWidth)
    }

    private var hubAnnotation: some MapContent {
        Annotation("Drone Hub", coordinate: clCoordinate(state.droneHubCoordinate)) {
            Image(systemName: "building.2.fill")
                .font(.caption.weight(.bold))
                .frame(width: Constants.pinBadgeSize, height: Constants.pinBadgeSize)
                .background(AppColors.primary)
                .clipShape(Circle())
                .foregroundStyle(.white)
                .accessibilityLabel("Drone Hub")
        }
    }

    @MapContentBuilder
    private var pickupAnnotation: some MapContent {
        if let pickup = state.pickupLocation {
            Annotation("Pick Up", coordinate: clCoordinate(pickup.coordinate)) {
                Image(systemName: "shippingbox.fill")
                    .font(.caption.weight(.bold))
                    .frame(width: Constants.pinBadgeSize, height: Constants.pinBadgeSize)
                    .background(AppColors.deliveryProgressGreen)
                    .clipShape(Circle())
                    .foregroundStyle(.white)
                    .accessibilityLabel("Pick Up Location")
            }
        }
    }

    @MapContentBuilder
    private var dropAnnotation: some MapContent {
        if let drop = state.dropLocation {
            Annotation("Drop To", coordinate: clCoordinate(drop.coordinate)) {
                Image(systemName: "flag.fill")
                    .font(.caption.weight(.bold))
                    .frame(width: Constants.pinBadgeSize, height: Constants.pinBadgeSize)
                    .background(AppColors.badgeText)
                    .clipShape(Circle())
                    .foregroundStyle(.white)
                    .accessibilityLabel("Drop Location")
            }
        }
    }

    @MapContentBuilder
    private var straightFlightPathPolylines: some MapContent {
        if let pickup = state.pickupLocation, let drop = state.dropLocation {
            MapPolyline(coordinates: [
                clCoordinate(state.droneHubCoordinate),
                clCoordinate(pickup.coordinate),
                clCoordinate(drop.coordinate)
            ])
            .stroke(AppColors.primary, lineWidth: Constants.routeLineWidth)

            MapPolyline(coordinates: [
                clCoordinate(drop.coordinate),
                clCoordinate(state.droneHubCoordinate)
            ])
            .stroke(
                AppColors.deliveryProgressGreen,
                style: StrokeStyle(lineWidth: Constants.returnLineWidth, dash: [6, 4])
            )
        } else if let pickup = state.pickupLocation {
            MapPolyline(coordinates: [
                clCoordinate(state.droneHubCoordinate),
                clCoordinate(pickup.coordinate)
            ])
            .stroke(AppColors.primary.opacity(0.6), lineWidth: Constants.returnLineWidth)
        }
    }

    @MapContentBuilder
    private var liveDroneAnnotation: some MapContent {
        if state.missionStatus != .idle {
            Annotation("Drone", coordinate: clCoordinate(state.droneCoordinate)) {
                DroneMarkerView(
                    headingDegrees: state.droneHeadingDegrees,
                    isInFlight: state.missionStatus == .inProgress
                )
            }
        }
    }

    // MARK: - Private Helpers

    private func clCoordinate(_ coordinate: GeoCoordinate) -> CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: coordinate.latitude, longitude: coordinate.longitude)
    }

    private func handleTap(at point: CGPoint, proxy: MapProxy) {
        guard let coordinate = proxy.convert(point, from: .local) else { return }
        onTapCoordinate(GeoCoordinate(latitude: coordinate.latitude, longitude: coordinate.longitude))
    }

    private func centerCamera(on hubCoordinate: GeoCoordinate) {
        let region = MKCoordinateRegion(
            center: clCoordinate(hubCoordinate),
            latitudinalMeters: Constants.mapSpanMeters,
            longitudinalMeters: Constants.mapSpanMeters
        )
        cameraPosition = .region(region)
    }
}

#Preview {
    PickUpDropMapView(
        state: PickUpDropViewState(
            pickupLocation: DeliveryLocation(
                address: "Pickup HSK",
                coordinate: GeoCoordinate(latitude: 12.9150, longitude: 77.6460)
            ),
            dropLocation: DeliveryLocation(
                address: "Drop HSK",
                coordinate: GeoCoordinate(latitude: 12.9100, longitude: 77.6480)
            )
        ),
        onTapCoordinate: { _ in }
    )
    .frame(height: 240)
}
