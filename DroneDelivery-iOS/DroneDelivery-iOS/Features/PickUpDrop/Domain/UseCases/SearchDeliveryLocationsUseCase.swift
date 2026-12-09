//
//  SearchDeliveryLocationsUseCase.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Searches for addresses or landmarks centered around the Drone Hub.
public protocol SearchDeliveryLocationsUseCase: Sendable {
    /// Executes a location search query around the Drone Hub.
    /// - Parameters:
    ///   - query: User-typed search query.
    ///   - hubCoordinate: Center coordinate of the Drone Hub.
    /// - Returns: Matching candidate locations annotated with distance and zone status.
    /// - Throws: ``PickUpDropDomainError`` if the search fails.
    func execute(
        query: String,
        hubCoordinate: GeoCoordinate
    ) async throws -> [LocationSearchResult]
}
