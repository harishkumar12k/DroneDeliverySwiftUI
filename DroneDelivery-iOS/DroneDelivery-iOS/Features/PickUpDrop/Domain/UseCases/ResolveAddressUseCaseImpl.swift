//
//  ResolveAddressUseCaseImpl.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Default implementation of ``ResolveAddressUseCase`` enforcing the Drone Hub perimeter constraint.
public struct ResolveAddressUseCaseImpl: ResolveAddressUseCase {
    // MARK: - Properties

    private let repository: PickUpDropRepository
    private let configuration: DroneFlightConfiguration

    // MARK: - Lifecycle

    /// Creates the address resolution use case.
    /// - Parameters:
    ///   - repository: Repository handling distance and reverse geocoding.
    ///   - configuration: Flight configuration supplying allowed delivery radius.
    public init(
        repository: PickUpDropRepository,
        configuration: DroneFlightConfiguration = .standard
    ) {
        self.repository = repository
        self.configuration = configuration
    }

    // MARK: - Public Methods

    /// Validates that the coordinate is within the allowed delivery zone and resolves its address.
    /// - Parameters:
    ///   - coordinate: Candidate coordinate selected on the map or search list.
    ///   - hubCoordinate: Current Drone Hub coordinate.
    /// - Returns: Validated ``DeliveryLocation``.
    /// - Throws: ``PickUpDropDomainError`` if outside zone or geocoding fails.
    public func execute(
        coordinate: GeoCoordinate,
        hubCoordinate: GeoCoordinate
    ) async throws -> DeliveryLocation {
        let distanceMeters = repository.distanceMeters(from: hubCoordinate, to: coordinate)
        guard distanceMeters <= configuration.allowedRadiusMeters else {
            throw PickUpDropDomainError.outsideDeliveryZone(
                distanceMeters: distanceMeters,
                allowedRadiusMeters: configuration.allowedRadiusMeters
            )
        }

        let resolvedAddress = try await repository.reverseGeocode(coordinate: coordinate)
        return DeliveryLocation(address: resolvedAddress, coordinate: coordinate)
    }
}
