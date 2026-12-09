//
//  GetDroneHubLocationUseCaseImpl.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Default implementation of ``GetDroneHubLocationUseCase`` backed by ``PickUpDropRepository``.
public struct GetDroneHubLocationUseCaseImpl: GetDroneHubLocationUseCase {
    // MARK: - Properties

    private let repository: PickUpDropRepository

    // MARK: - Lifecycle

    /// Creates the use case with a repository dependency.
    /// - Parameter repository: PickUpDrop repository instance.
    public init(repository: PickUpDropRepository) {
        self.repository = repository
    }

    // MARK: - Public Methods

    /// Fetches the current Drone Hub coordinate from the repository.
    /// - Returns: The resolved Drone Hub coordinate.
    public func execute() async -> GeoCoordinate {
        await repository.fetchDroneHubCoordinate()
    }
}
