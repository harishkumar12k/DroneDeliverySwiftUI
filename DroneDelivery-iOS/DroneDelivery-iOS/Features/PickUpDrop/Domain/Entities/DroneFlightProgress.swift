//
//  DroneFlightProgress.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Real-time snapshot of an active or completed drone delivery mission.
public struct DroneFlightProgress: Sendable, Equatable {
    /// Currently active stage (or final stage when completed)
    public let currentStage: DeliveryStageType
    /// Ordered status list for all 9 delivery stages
    public let stages: [DeliveryStageItem]
    /// Current animated drone geographic coordinate
    public let droneCoordinate: GeoCoordinate
    /// Current drone heading in compass degrees
    public let droneHeadingDegrees: Double
    /// Remaining seconds in the current stage
    public let currentStageRemainingSeconds: TimeInterval
    /// Whether all 9 stages have completed
    public let isCompleted: Bool
    /// Completion timestamp if the mission has finished
    public let completedAt: Date?

    /// Creates a drone flight progress snapshot.
    public init(
        currentStage: DeliveryStageType,
        stages: [DeliveryStageItem],
        droneCoordinate: GeoCoordinate,
        droneHeadingDegrees: Double,
        currentStageRemainingSeconds: TimeInterval,
        isCompleted: Bool,
        completedAt: Date?
    ) {
        self.currentStage = currentStage
        self.stages = stages
        self.droneCoordinate = droneCoordinate
        self.droneHeadingDegrees = droneHeadingDegrees
        self.currentStageRemainingSeconds = currentStageRemainingSeconds
        self.isCompleted = isCompleted
        self.completedAt = completedAt
    }
}
