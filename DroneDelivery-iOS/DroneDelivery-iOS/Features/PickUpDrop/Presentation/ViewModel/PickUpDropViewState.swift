//
//  PickUpDropViewState.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Immutable UI state snapshot for the PickUpDrop screen.
public struct PickUpDropViewState: Sendable, Equatable {
    /// Current Drone Hub coordinate (user location center of the 1 km delivery zone)
    public let droneHubCoordinate: GeoCoordinate
    /// Delivery zone radius in meters (1,000 m / 1 km)
    public let allowedRadiusMeters: Double
    /// Selected pickup address and coordinate (empty initially)
    public let pickupLocation: DeliveryLocation?
    /// Selected drop destination address and coordinate (empty initially)
    public let dropLocation: DeliveryLocation?
    /// Overall mission lifecycle status
    public let missionStatus: PickUpDropMissionStatus
    /// Timeline stages (all 9 stages shown during and after mission flight)
    public let stages: [DeliveryStageItem]
    /// Current active flight stage when in progress or completed
    public let currentStage: DeliveryStageType?
    /// Current animated coordinate of the drone icon
    public let droneCoordinate: GeoCoordinate
    /// Compass heading of the drone icon in degrees
    public let droneHeadingDegrees: Double
    /// Pre-formatted remaining time string for the active stage
    public let remainingStageTimeText: String
    /// Pre-formatted completion message `"Your last PickUp/Drop is Successful on <Date> and <Time>"`
    public let lastSuccessfulDeliveryMessage: String?
    /// Error message when a coordinate outside 1 km or lookup fails
    public let errorMessage: String?
    /// Indicates whether the initial hub location load has completed
    public let hasLoadedInitialData: Bool
    /// Indicates whether an inline map tap is currently resolving an address
    public let isResolvingMapTap: Bool

    /// Drop To field stays disabled until Pick Up location is set and no mission is running.
    public var isDropSelectionEnabled: Bool {
        pickupLocation != nil && missionStatus != .inProgress
    }

    /// Pick Up field is editable whenever a flight mission is not actively running.
    public var isPickupSelectionEnabled: Bool {
        missionStatus != .inProgress
    }

    /// Shows "Please select address" until both Pick Up and Drop To locations are selected.
    public var shouldShowSelectAddressPrompt: Bool {
        missionStatus == .idle && (pickupLocation == nil || dropLocation == nil)
    }

    /// Shows "Initiate Drone" button once both addresses are selected and mission has not started.
    public var canInitiateDrone: Bool {
        missionStatus == .idle && pickupLocation != nil && dropLocation != nil
    }

    /// Creates a PickUpDrop ViewState snapshot.
    public init(
        droneHubCoordinate: GeoCoordinate = GeoCoordinate(latitude: 12.9121, longitude: 77.6446),
        allowedRadiusMeters: Double = DroneFlightConfiguration.standard.allowedRadiusMeters,
        pickupLocation: DeliveryLocation? = nil,
        dropLocation: DeliveryLocation? = nil,
        missionStatus: PickUpDropMissionStatus = .idle,
        stages: [DeliveryStageItem] = [],
        currentStage: DeliveryStageType? = nil,
        droneCoordinate: GeoCoordinate = GeoCoordinate(latitude: 12.9121, longitude: 77.6446),
        droneHeadingDegrees: Double = 0,
        remainingStageTimeText: String = "",
        lastSuccessfulDeliveryMessage: String? = nil,
        errorMessage: String? = nil,
        hasLoadedInitialData: Bool = false,
        isResolvingMapTap: Bool = false
    ) {
        self.droneHubCoordinate = droneHubCoordinate
        self.allowedRadiusMeters = allowedRadiusMeters
        self.pickupLocation = pickupLocation
        self.dropLocation = dropLocation
        self.missionStatus = missionStatus
        self.stages = stages
        self.currentStage = currentStage
        self.droneCoordinate = droneCoordinate
        self.droneHeadingDegrees = droneHeadingDegrees
        self.remainingStageTimeText = remainingStageTimeText
        self.lastSuccessfulDeliveryMessage = lastSuccessfulDeliveryMessage
        self.errorMessage = errorMessage
        self.hasLoadedInitialData = hasLoadedInitialData
        self.isResolvingMapTap = isResolvingMapTap
    }
}
