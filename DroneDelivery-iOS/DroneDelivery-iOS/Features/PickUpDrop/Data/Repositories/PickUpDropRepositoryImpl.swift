//
//  PickUpDropRepositoryImpl.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Concrete repository coordinating CoreLocation, MapKit geocoding/search, and delivery persistence.
public struct PickUpDropRepositoryImpl: PickUpDropRepository {
    // MARK: - Properties

    private let locationProvider: LocationProviding
    private let mapKitService: MapKitLocationServicing
    private let deliveryStore: DeliveryHistoryStoring

    // MARK: - Lifecycle

    /// Creates the PickUpDrop repository with injected data services.
    /// - Parameters:
    ///   - locationProvider: Service supplying the Drone Hub coordinate.
    ///   - mapKitService: Service performing geodesic math, geocoding, and MapKit search.
    ///   - deliveryStore: Persistence store for last successful PickUp/Drop completion timestamps.
    @MainActor
    public init(
        locationProvider: LocationProviding? = nil,
        mapKitService: MapKitLocationServicing = MapKitLocationService(),
        deliveryStore: DeliveryHistoryStoring = UserDefaultsDeliveryStore()
    ) {
        self.locationProvider = locationProvider ?? CoreLocationService()
        self.mapKitService = mapKitService
        self.deliveryStore = deliveryStore
    }

    /// Non-isolated initializer when all dependencies are explicitly constructed and supplied.
    public init(
        injectedLocationProvider: LocationProviding,
        mapKitService: MapKitLocationServicing,
        deliveryStore: DeliveryHistoryStoring
    ) {
        self.locationProvider = injectedLocationProvider
        self.mapKitService = mapKitService
        self.deliveryStore = deliveryStore
    }

    // MARK: - Public Methods

    /// Fetches the current Drone Hub coordinate from the location provider.
    public func fetchDroneHubCoordinate() async -> GeoCoordinate {
        await locationProvider.requestCurrentCoordinate()
    }

    /// Computes straight-line distance in meters between two coordinates.
    public func distanceMeters(from source: GeoCoordinate, to destination: GeoCoordinate) -> Double {
        mapKitService.distanceMeters(from: source, to: destination)
    }

    /// Resolves a coordinate to a formatted street address via MapKit/CoreLocation.
    public func reverseGeocode(coordinate: GeoCoordinate) async throws -> String {
        try await mapKitService.reverseGeocode(coordinate: coordinate)
    }

    /// Searches candidate addresses around the Drone Hub via MapKit.
    public func searchLocations(
        query: String,
        aroundHub hubCoordinate: GeoCoordinate,
        radiusMeters: Double
    ) async throws -> [LocationSearchResult] {
        try await mapKitService.searchLocations(
            query: query,
            aroundHub: hubCoordinate,
            radiusMeters: radiusMeters
        )
    }

    /// Reads the stored completion timestamp of the previous PickUp/Drop mission.
    public func fetchLastSuccessfulDeliveryDate() async -> Date? {
        await deliveryStore.loadLastDeliveryDate()
    }

    /// Saves the completion timestamp of a finished PickUp/Drop mission.
    public func saveLastSuccessfulDeliveryDate(_ date: Date) async {
        await deliveryStore.saveLastDeliveryDate(date)
    }
}
