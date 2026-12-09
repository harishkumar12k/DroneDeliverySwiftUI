//
//  SearchDeliveryLocationsUseCaseImpl.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Default implementation of ``SearchDeliveryLocationsUseCase``.
public struct SearchDeliveryLocationsUseCaseImpl: SearchDeliveryLocationsUseCase {
    // MARK: - Properties

    private let repository: PickUpDropRepository
    private let configuration: DroneFlightConfiguration

    // MARK: - Lifecycle

    /// Creates the location search use case.
    /// - Parameters:
    ///   - repository: Repository providing location search services.
    ///   - configuration: Flight configuration providing search radius.
    public init(
        repository: PickUpDropRepository,
        configuration: DroneFlightConfiguration = .standard
    ) {
        self.repository = repository
        self.configuration = configuration
    }

    // MARK: - Public Methods

    /// Searches candidate addresses around the Drone Hub.
    /// - Parameters:
    ///   - query: Free-form search query text.
    ///   - hubCoordinate: Current Drone Hub coordinate.
    /// - Returns: Sorted candidate search results, or an empty array when query is blank.
    /// - Throws: ``PickUpDropDomainError`` if the underlying search request fails.
    public func execute(
        query: String,
        hubCoordinate: GeoCoordinate
    ) async throws -> [LocationSearchResult] {
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedQuery.isEmpty else {
            return []
        }

        return try await repository.searchLocations(
            query: trimmedQuery,
            aroundHub: hubCoordinate,
            radiusMeters: configuration.allowedRadiusMeters
        )
    }
}
