//
//  MapKitLocationServicing.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Abstraction over Apple MapKit search, reverse geocoding, and geodesic distance computation.
public protocol MapKitLocationServicing: Sendable {
    /// Calculates the straight-line surface distance in meters between two coordinates.
    func distanceMeters(from source: GeoCoordinate, to destination: GeoCoordinate) -> Double

    /// Resolves a coordinate into a human-readable street address using Apple geocoding.
    func reverseGeocode(coordinate: GeoCoordinate) async throws -> String

    /// Searches Apple MapKit points of interest and addresses around the Drone Hub.
    func searchLocations(
        query: String,
        aroundHub hubCoordinate: GeoCoordinate,
        radiusMeters: Double
    ) async throws -> [LocationSearchResult]
}
