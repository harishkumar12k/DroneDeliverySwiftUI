//
//  DeliveryStageType.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Ordered sequence of the 9 drone pick-up and drop operational stages.
public enum DeliveryStageType: Int, CaseIterable, Identifiable, Sendable, Equatable {
    case takeOffFromHub = 0
    case transitToPickup = 1
    case arrivedAndWaitingForPackage = 2
    case analysingPackageWeight = 3
    case examiningSurroundingToTakeOff = 4
    case takeOffFromPickup = 5
    case transitToDrop = 6
    case arrivedAndDelivered = 7
    case returnToHub = 8

    public var id: Int { rawValue }

    /// Exact user-facing display title for the delivery stage.
    public var title: String {
        switch self {
        case .takeOffFromHub:
            return "Drone Take OFF from Drone Hub"
        case .transitToPickup:
            return "In Transit to Pick Up location"
        case .arrivedAndWaitingForPackage:
            return "Arrived and waiting for package"
        case .analysingPackageWeight:
            return "Analysing the weight of product"
        case .examiningSurroundingToTakeOff:
            return "Examining surrounding to Take-OFF"
        case .takeOffFromPickup:
            return "Drone Take OFF from Pick Up location"
        case .transitToDrop:
            return "Drone Transit to Drop Location"
        case .arrivedAndDelivered:
            return "Arrived and delivered the package"
        case .returnToHub:
            return "Return to Drone Hub"
        }
    }

    /// Indicates whether the stage duration is calculated from travel distance at 30 m/s.
    public var isTransitStage: Bool {
        switch self {
        case .transitToPickup, .transitToDrop, .returnToHub:
            return true
        case .takeOffFromHub,
             .arrivedAndWaitingForPackage,
             .analysingPackageWeight,
             .examiningSurroundingToTakeOff,
             .takeOffFromPickup,
             .arrivedAndDelivered:
            return false
        }
    }
}
