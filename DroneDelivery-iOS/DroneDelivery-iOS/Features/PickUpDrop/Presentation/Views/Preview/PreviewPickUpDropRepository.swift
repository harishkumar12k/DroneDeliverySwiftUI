//
//  PreviewPickUpDropRepository.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

#if DEBUG
import Foundation

/// Mock repository dedicated to SwiftUI `#Preview` rendering of PickUpDrop screens.
public struct PreviewPickUpDropRepository: PickUpDropRepository {
    public init() {}

    public func fetchDroneHubCoordinate() async -> GeoCoordinate {
        GeoCoordinate(latitude: 12.9121, longitude: 77.6446)
    }

    public func distanceMeters(from source: GeoCoordinate, to destination: GeoCoordinate) -> Double {
        let deltaLat = (destination.latitude - source.latitude) * 111_000.0
        let deltaLon = (destination.longitude - source.longitude) * 108_000.0
        return hypot(deltaLat, deltaLon)
    }

    public func reverseGeocode(coordinate: GeoCoordinate) async throws -> String {
        "HSK Sector 2, Bangalore"
    }

    public func searchLocations(
        query: String,
        aroundHub hubCoordinate: GeoCoordinate,
        radiusMeters: Double
    ) async throws -> [LocationSearchResult] {
        [
            LocationSearchResult(
                title: "HSK Central Park",
                address: "45 Main Road, HSK, Bangalore",
                coordinate: GeoCoordinate(
                    latitude: hubCoordinate.latitude + 0.003,
                    longitude: hubCoordinate.longitude + 0.002
                ),
                distanceFromHubMeters: 400,
                isWithinAllowedZone: true
            ),
            LocationSearchResult(
                title: "Outer Ring Mall",
                address: "Outer Ring Road, Bangalore",
                coordinate: GeoCoordinate(
                    latitude: hubCoordinate.latitude + 0.015,
                    longitude: hubCoordinate.longitude + 0.010
                ),
                distanceFromHubMeters: 1_950,
                isWithinAllowedZone: false
            )
        ]
    }

    public func fetchLastSuccessfulDeliveryDate() async -> Date? {
        nil
    }

    public func saveLastSuccessfulDeliveryDate(_ date: Date) async {}
}
#endif
