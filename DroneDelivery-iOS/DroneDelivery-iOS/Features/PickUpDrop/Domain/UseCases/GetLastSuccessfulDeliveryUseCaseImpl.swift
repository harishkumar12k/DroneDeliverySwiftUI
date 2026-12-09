//
//  GetLastSuccessfulDeliveryUseCaseImpl.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Default implementation of ``GetLastSuccessfulDeliveryUseCase`` backed by ``PickUpDropRepository``.
public struct GetLastSuccessfulDeliveryUseCaseImpl: GetLastSuccessfulDeliveryUseCase {
    // MARK: - Properties

    private let repository: PickUpDropRepository

    // MARK: - Lifecycle

    /// Creates the use case with a repository dependency.
    /// - Parameter repository: PickUpDrop repository instance.
    public init(repository: PickUpDropRepository) {
        self.repository = repository
    }

    // MARK: - Public Methods

    /// Fetches the stored completion date of the last successful PickUp/Drop flight.
    /// - Returns: Completion `Date` or `nil`.
    public func execute() async -> Date? {
        await repository.fetchLastSuccessfulDeliveryDate()
    }
}
