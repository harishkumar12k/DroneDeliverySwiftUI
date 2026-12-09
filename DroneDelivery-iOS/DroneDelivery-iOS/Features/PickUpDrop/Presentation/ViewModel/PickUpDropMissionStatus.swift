//
//  PickUpDropMissionStatus.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Lifecycle phase of the current PickUp/Drop drone mission.
public enum PickUpDropMissionStatus: Sendable, Equatable {
    /// Waiting for user address selection or mission initiation
    case idle
    /// Actively animating through the 9 drone delivery stages
    case inProgress
    /// All 9 stages finished and delivery confirmation is shown
    case completed
}
