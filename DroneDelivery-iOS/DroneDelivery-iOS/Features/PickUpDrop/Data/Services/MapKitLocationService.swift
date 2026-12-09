//
//  MapKitLocationService.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

@preconcurrency import CoreLocation
import Foundation
@preconcurrency import MapKit
import OSLog

/// Concrete Apple MapKit and CoreLocation service backing PickUpDrop address lookup and distance math.
public struct MapKitLocationService: MapKitLocationServicing {
    // MARK: - Constants

    private enum Constants {
        static let searchSpanMultiplier: Double = 3.0
    }

    // MARK: - Properties

    private let logger: Logger

    // MARK: - Lifecycle

    /// Creates a MapKit location service.
    public init() {
        self.logger = Logger(
            subsystem: Bundle.main.bundleIdentifier ?? "com.dronedelivery.ios",
            category: "MapKitLocationService"
        )
    }

    // MARK: - Public Methods

    /// Computes accurate surface distance between two coordinates using `CLLocation`.
    public func distanceMeters(from source: GeoCoordinate, to destination: GeoCoordinate) -> Double {
        let sourceLocation = CLLocation(latitude: source.latitude, longitude: source.longitude)
        let destinationLocation = CLLocation(latitude: destination.latitude, longitude: destination.longitude)
        return sourceLocation.distance(from: destinationLocation)
    }

    /// Reverse-geocodes the given coordinate into a readable address string.
    public func reverseGeocode(coordinate: GeoCoordinate) async throws -> String {
        let targetLocation = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        let geocoder = CLGeocoder()

        do {
            let placemarks = try await geocoder.reverseGeocodeLocation(targetLocation)
            guard let primaryPlacemark = placemarks.first else {
                logger.warning("Reverse geocoding returned no placemarks; using coordinate fallback.")
                return String(format: "%.5f, %.5f", coordinate.latitude, coordinate.longitude)
            }
            return MapKitLocationMapper.formatAddress(from: primaryPlacemark)
        } catch {
            logger.error("Reverse geocoding failed: \(error.localizedDescription, privacy: .public); using coordinate fallback.")
            return String(format: "%.5f, %.5f", coordinate.latitude, coordinate.longitude)
        }
    }

    /// Searches Apple MapKit around the Drone Hub and sorts nearby matches first.
    public func searchLocations(
        query: String,
        aroundHub hubCoordinate: GeoCoordinate,
        radiusMeters: Double
    ) async throws -> [LocationSearchResult] {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = query
        request.resultTypes = [.address, .pointOfInterest]
        let spanMeters = radiusMeters * Constants.searchSpanMultiplier
        request.region = MKCoordinateRegion(
            center: MapKitLocationMapper.toCoreLocationCoordinate(hubCoordinate),
            latitudinalMeters: spanMeters,
            longitudinalMeters: spanMeters
        )

        do {
            let search = MKLocalSearch(request: request)
            let response = try await search.start()
            return response.mapItems
                .map { item in
                    MapKitLocationMapper.toSearchResult(
                        mapItem: item,
                        hubCoordinate: hubCoordinate,
                        allowedRadiusMeters: radiusMeters
                    )
                }
                .sorted { lhs, rhs in
                    lhs.distanceFromHubMeters < rhs.distanceFromHubMeters
                }
        } catch {
            logger.error("MapKit search failed: \(error.localizedDescription, privacy: .public)")
            throw PickUpDropDomainError.searchFailed(error.localizedDescription)
        }
    }
}
