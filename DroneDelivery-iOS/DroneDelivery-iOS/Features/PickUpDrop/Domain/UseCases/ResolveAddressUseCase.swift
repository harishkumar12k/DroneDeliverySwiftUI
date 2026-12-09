//
//  ResolveAddressUseCase.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Validates whether a coordinate lies within the 1 km Drone Hub zone and resolves its street address.
public protocol ResolveAddressUseCase: Sendable {
    /// Validates zone eligibility and reverse-geocodes the specified coordinate.
    /// - Parameters:
    ///   - coordinate: Candidate coordinate selected by the user.
    ///   - hubCoordinate: Center Drone Hub coordinate.
    /// - Returns: A validated ``DeliveryLocation``.
    /// - Throws: ``PickUpDropDomainError/outsideDeliveryZone(distanceMeters:allowedRadiusMeters:)`` if outside range,
    ///   or ``PickUpDropDomainError/geocodingFailed`` if address lookup fails.
    func execute(
        coordinate: GeoCoordinate,
        hubCoordinate: GeoCoordinate
    ) async throws -> DeliveryLocation
}
