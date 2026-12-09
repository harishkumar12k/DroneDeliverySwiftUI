//
//  LastDeliveryRecordDTO.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Data transfer object representing a persisted PickUp/Drop completion record.
public struct LastDeliveryRecordDTO: Codable, Sendable, Equatable {
    /// Timestamp when the PickUp/Drop flight finished
    public let completedAt: Date

    private enum CodingKeys: String, CodingKey {
        case completedAt = "completed_at"
    }

    /// Creates a delivery completion record DTO.
    /// - Parameter completedAt: Completion date and time.
    public init(completedAt: Date) {
        self.completedAt = completedAt
    }
}
