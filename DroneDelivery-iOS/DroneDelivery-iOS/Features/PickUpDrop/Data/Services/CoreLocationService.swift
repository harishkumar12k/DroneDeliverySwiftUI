//
//  CoreLocationService.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import CoreLocation
import Foundation
import OSLog

/// CoreLocation wrapper resolving the current device location as the Drone Hub center.
@MainActor
public final class CoreLocationService: NSObject, LocationProviding, CLLocationManagerDelegate {
    // MARK: - Constants

    private enum Constants {
        /// Fallback hub coordinate aligned with the Drone Hub location in Bangalore (`#123, HSK, Bangalore`).
        static let defaultHubCoordinate: GeoCoordinate = GeoCoordinate(
            latitude: 12.9121,
            longitude: 77.6446
        )
        static let locationTimeoutSeconds: TimeInterval = 3.0
        static let freshLocationMaxAgeSeconds: TimeInterval = 30.0
    }

    // MARK: - Properties

    private let locationManager: CLLocationManager
    private let logger: Logger
    private var pendingContinuation: CheckedContinuation<GeoCoordinate, Never>?
    private var timeoutTask: Task<Void, Never>?

    // MARK: - Lifecycle

    /// Creates the CoreLocation service and binds its delegate.
    public override init() {
        self.locationManager = CLLocationManager()
        self.logger = Logger(
            subsystem: Bundle.main.bundleIdentifier ?? "com.dronedelivery.ios",
            category: "CoreLocationService"
        )
        super.init()
        self.locationManager.delegate = self
        self.locationManager.desiredAccuracy = kCLLocationAccuracyBest
    }

    // MARK: - Public Methods

    /// Requests the current coordinate via CoreLocation with a deterministic timeout fallback.
    /// - Returns: Current device coordinate or default Bangalore hub fallback.
    public func requestCurrentCoordinate() async -> GeoCoordinate {
        if let cachedLocation = locationManager.location,
           abs(cachedLocation.timestamp.timeIntervalSinceNow) <= Constants.freshLocationMaxAgeSeconds {
            let coordinate = cachedLocation.coordinate
            return GeoCoordinate(latitude: coordinate.latitude, longitude: coordinate.longitude)
        }

        let authorizationStatus = locationManager.authorizationStatus
        if authorizationStatus == .denied || authorizationStatus == .restricted {
            logger.info("Location authorization denied or restricted; using fallback Drone Hub coordinate.")
            return Constants.defaultHubCoordinate
        }

        finishPendingRequest(with: Constants.defaultHubCoordinate)

        return await withCheckedContinuation { continuation in
            pendingContinuation = continuation
            startTimeoutTimer()

            switch authorizationStatus {
            case .notDetermined:
                locationManager.requestWhenInUseAuthorization()
            case .authorizedAlways, .authorizedWhenInUse:
                locationManager.requestLocation()
            case .denied, .restricted:
                finishPendingRequest(with: Constants.defaultHubCoordinate)
            @unknown default:
                finishPendingRequest(with: Constants.defaultHubCoordinate)
            }
        }
    }

    // MARK: - CLLocationManagerDelegate

    public nonisolated func locationManager(
        _ manager: CLLocationManager,
        didUpdateLocations locations: [CLLocation]
    ) {
        guard let latestCoordinate = locations.last?.coordinate else { return }
        let geoCoordinate = GeoCoordinate(
            latitude: latestCoordinate.latitude,
            longitude: latestCoordinate.longitude
        )

        Task { @MainActor [weak self] in
            guard let self else { return }
            self.finishPendingRequest(with: geoCoordinate)
        }
    }

    public nonisolated func locationManager(
        _ manager: CLLocationManager,
        didFailWithError error: Error
    ) {
        let errorDescription = error.localizedDescription

        Task { @MainActor [weak self] in
            guard let self else { return }
            self.logger.error("CoreLocation failed to resolve current fix: \(errorDescription, privacy: .public)")
            self.finishPendingRequest(with: Constants.defaultHubCoordinate)
        }
    }

    public nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let updatedStatus = manager.authorizationStatus

        Task { @MainActor [weak self] in
            guard let self else { return }
            self.handleAuthorizationChange(updatedStatus)
        }
    }

    // MARK: - Private Helpers

    private func handleAuthorizationChange(_ status: CLAuthorizationStatus) {
        guard pendingContinuation != nil else { return }

        switch status {
        case .authorizedAlways, .authorizedWhenInUse:
            locationManager.requestLocation()
        case .denied, .restricted:
            logger.info("Location authorization changed to denied/restricted; falling back to Drone Hub.")
            finishPendingRequest(with: Constants.defaultHubCoordinate)
        case .notDetermined:
            break
        @unknown default:
            finishPendingRequest(with: Constants.defaultHubCoordinate)
        }
    }

    private func startTimeoutTimer() {
        timeoutTask?.cancel()
        timeoutTask = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(Constants.locationTimeoutSeconds))
            guard let self, !Task.isCancelled else { return }
            self.logger.warning("CoreLocation request timed out; falling back to default Drone Hub coordinate.")
            self.finishPendingRequest(with: Constants.defaultHubCoordinate)
        }
    }

    private func finishPendingRequest(with coordinate: GeoCoordinate) {
        timeoutTask?.cancel()
        timeoutTask = nil
        guard let continuation = pendingContinuation else { return }
        pendingContinuation = nil
        continuation.resume(returning: coordinate)
    }
}
