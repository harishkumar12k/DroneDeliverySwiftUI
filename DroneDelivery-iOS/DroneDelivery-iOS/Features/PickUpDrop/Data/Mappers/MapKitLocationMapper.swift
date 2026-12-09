//
//  MapKitLocationMapper.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import CoreLocation
import Foundation
import MapKit

/// Stateless mapper converting CoreLocation and MapKit models into PickUpDrop Domain entities.
public enum MapKitLocationMapper {
    // MARK: - Public Methods

    /// Converts a `CLLocationCoordinate2D` to a pure Domain ``GeoCoordinate``.
    public static func toDomainCoordinate(_ coordinate: CLLocationCoordinate2D) -> GeoCoordinate {
        GeoCoordinate(latitude: coordinate.latitude, longitude: coordinate.longitude)
    }

    /// Converts a Domain ``GeoCoordinate`` into a `CLLocationCoordinate2D`.
    public static func toCoreLocationCoordinate(_ coordinate: GeoCoordinate) -> CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: coordinate.latitude, longitude: coordinate.longitude)
    }

    /// Converts an `MKMapItem` into a Domain ``LocationSearchResult`` annotated with zone eligibility.
    /// - Parameters:
    ///   - mapItem: MapKit search item.
    ///   - hubCoordinate: Reference Drone Hub coordinate.
    ///   - allowedRadiusMeters: Maximum allowed distance in meters.
    /// - Returns: Mapped ``LocationSearchResult``.
    public static func toSearchResult(
        mapItem: MKMapItem,
        hubCoordinate: GeoCoordinate,
        allowedRadiusMeters: Double
    ) -> LocationSearchResult {
        let itemCoordinate = toDomainCoordinate(mapItem.placemark.coordinate)
        let hubLocation = CLLocation(latitude: hubCoordinate.latitude, longitude: hubCoordinate.longitude)
        let itemLocation = CLLocation(latitude: itemCoordinate.latitude, longitude: itemCoordinate.longitude)
        let distanceMeters = hubLocation.distance(from: itemLocation)

        let formattedAddress = formatAddress(from: mapItem.placemark)
        let displayTitle = mapItem.name?.trimmingCharacters(in: .whitespacesAndNewlines)
        let resolvedTitle = (displayTitle?.isEmpty == false) ? (displayTitle ?? formattedAddress) : formattedAddress

        return LocationSearchResult(
            title: resolvedTitle,
            address: formattedAddress,
            coordinate: itemCoordinate,
            distanceFromHubMeters: distanceMeters,
            isWithinAllowedZone: distanceMeters <= allowedRadiusMeters
        )
    }

    /// Formats a `CLPlacemark` into a concise single-line street address.
    /// - Parameter placemark: CoreLocation placemark resolved by geocoder or MapKit.
    /// - Returns: Comma-separated address string, falling back to formatted coordinates if unavailable.
    public static func formatAddress(from placemark: CLPlacemark) -> String {
        let streetLine = [placemark.subThoroughfare, placemark.thoroughfare]
            .compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: " ")

        var components: [String] = []
        let rawCandidates: [String?] = [
            placemark.name,
            streetLine.isEmpty ? nil : streetLine,
            placemark.subLocality,
            placemark.locality,
            placemark.administrativeArea
        ]

        for candidate in rawCandidates {
            guard let trimmed = candidate?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !trimmed.isEmpty,
                  !components.contains(trimmed) else {
                continue
            }
            components.append(trimmed)
        }

        if !components.isEmpty {
            return components.joined(separator: ", ")
        }

        if let coordinate = placemark.location?.coordinate {
            return String(format: "%.5f, %.5f", coordinate.latitude, coordinate.longitude)
        }

        return "Selected Location"
    }
}
