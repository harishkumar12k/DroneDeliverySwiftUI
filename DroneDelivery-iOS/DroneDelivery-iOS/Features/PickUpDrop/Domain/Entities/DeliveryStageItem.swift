//
//  DeliveryStageItem.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Represents a stage row in the Pick Up and Drop progress timeline.
public struct DeliveryStageItem: Identifiable, Sendable, Equatable {
    /// Stage type identifier
    public let stage: DeliveryStageType
    /// Current status of this stage
    public let status: DeliveryStageStatus
    /// Scheduled duration in seconds for this stage
    public let durationSeconds: TimeInterval

    public var id: DeliveryStageType { stage }

    /// Creates a timeline stage item.
    /// - Parameters:
    ///   - stage: Operational stage type.
    ///   - status: Current completion state.
    ///   - durationSeconds: Stage duration in seconds.
    public init(stage: DeliveryStageType, status: DeliveryStageStatus, durationSeconds: TimeInterval) {
        self.stage = stage
        self.status = status
        self.durationSeconds = durationSeconds
    }
}
