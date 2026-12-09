//
//  DeliveryStageStatus.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Execution status of an individual drone delivery stage.
public enum DeliveryStageStatus: Sendable, Equatable {
    case pending
    case inProgress
    case completed
}
