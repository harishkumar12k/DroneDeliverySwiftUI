//
//  MockPickUpDropRepository.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation
@testable import DroneDelivery_iOS

/// Thread-safe actor spy used by ``MockPickUpDropRepository`` to record persisted dates.
public actor MockDeliveryDateSpy {
    public private(set) var savedDates: [Date] = []

    public init() {}

    public func append(_ date: Date) {
        savedDates.append(date)
    }

    public func latest() -> Date? {
        savedDates.last
    }
}

/// Configurable Sendable mock repository for PickUpDrop unit tests.
public struct MockPickUpDropRepository: PickUpDropRepository {
    // MARK: - Properties

    public let hubCoordinate: GeoCoordinate
    public let reverseGeocodedAddress: String
    public let geocodeError: Error?
    public let searchResults: [LocationSearchResult]
    public let distanceOverride: (@Sendable (GeoCoordinate, GeoCoordinate) -> Double)?
    public let initialLastDeliveryDate: Date?
    public let savedDateSpy: MockDeliveryDateSpy

    // MARK: - Lifecycle

    public init(
        hubCoordinate: GeoCoordinate = GeoCoordinate(latitude: 12.9121, longitude: 77.6446),
        reverseGeocodedAddress: String = "100 Drone Lane, HSK, Bangalore",
        geocodeError: Error? = nil,
        searchResults: [LocationSearchResult] = [],
        distanceOverride: (@Sendable (GeoCoordinate, GeoCoordinate) -> Double)? = nil,
        initialLastDeliveryDate: Date? = nil,
        savedDateSpy: MockDeliveryDateSpy = MockDeliveryDateSpy()
    ) {
        self.hubCoordinate = hubCoordinate
        self.reverseGeocodedAddress = reverseGeocodedAddress
        self.geocodeError = geocodeError
        self.searchResults = searchResults
        self.distanceOverride = distanceOverride
        self.initialLastDeliveryDate = initialLastDeliveryDate
        self.savedDateSpy = savedDateSpy
    }

    // MARK: - PickUpDropRepository

    public func fetchDroneHubCoordinate() async -> GeoCoordinate {
        hubCoordinate
    }

    public func distanceMeters(from source: GeoCoordinate, to destination: GeoCoordinate) -> Double {
        if let distanceOverride {
            return distanceOverride(source, destination)
        }
        let deltaLat = (destination.latitude - source.latitude) * 111_000.0
        let deltaLon = (destination.longitude - source.longitude) * 108_000.0
        return hypot(deltaLat, deltaLon)
    }

    public func reverseGeocode(coordinate: GeoCoordinate) async throws -> String {
        if let geocodeError {
            throw geocodeError
        }
        return reverseGeocodedAddress
    }

    public func searchLocations(
        query: String,
        aroundHub hubCoordinate: GeoCoordinate,
        radiusMeters: Double
    ) async throws -> [LocationSearchResult] {
        searchResults
    }

    public func fetchLastSuccessfulDeliveryDate() async -> Date? {
        if let spyLatest = await savedDateSpy.latest() {
            return spyLatest
        }
        return initialLastDeliveryDate
    }

    public func saveLastSuccessfulDeliveryDate(_ date: Date) async {
        await savedDateSpy.append(date)
    }
}
