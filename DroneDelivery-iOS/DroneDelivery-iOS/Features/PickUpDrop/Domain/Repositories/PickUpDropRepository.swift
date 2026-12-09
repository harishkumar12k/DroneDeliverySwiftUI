//
//  PickUpDropRepository.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Contract providing location lookup, distance calculation, geocoding, and mission persistence.
public protocol PickUpDropRepository: Sendable {
    /// Fetches the current Drone Hub coordinate, falling back to a default hub if GPS is unavailable.
    /// - Returns: The resolved hub coordinate.
    func fetchDroneHubCoordinate() async -> GeoCoordinate

    /// Calculates the straight-line surface distance in meters between two coordinates.
    /// - Parameters:
    ///   - source: Starting coordinate.
    ///   - destination: Ending coordinate.
    /// - Returns: Distance in meters.
    func distanceMeters(from source: GeoCoordinate, to destination: GeoCoordinate) -> Double

    /// Resolves a coordinate into a human-readable street address.
    /// - Parameter coordinate: The coordinate to reverse geocode.
    /// - Returns: Formatted address string.
    /// - Throws: `PickUpDropDomainError.geocodingFailed` if address resolution fails.
    func reverseGeocode(coordinate: GeoCoordinate) async throws -> String

    /// Searches for locations matching the query around the Drone Hub.
    /// - Parameters:
    ///   - query: User-entered address or landmark text.
    ///   - hubCoordinate: Center coordinate of the Drone Hub.
    ///   - radiusMeters: Search region radius in meters.
    /// - Returns: Array of candidate search results annotated with zone eligibility.
    /// - Throws: `PickUpDropDomainError.searchFailed` if MapKit search fails.
    func searchLocations(
        query: String,
        aroundHub hubCoordinate: GeoCoordinate,
        radiusMeters: Double
    ) async throws -> [LocationSearchResult]

    /// Retrieves the persisted completion timestamp of the most recent PickUp/Drop flight.
    /// - Returns: The stored completion date, or `nil` if none exists.
    func fetchLastSuccessfulDeliveryDate() async -> Date?

    /// Persists the completion timestamp of a successful PickUp/Drop flight.
    /// - Parameter date: Completion timestamp to save.
    func saveLastSuccessfulDeliveryDate(_ date: Date) async
}
