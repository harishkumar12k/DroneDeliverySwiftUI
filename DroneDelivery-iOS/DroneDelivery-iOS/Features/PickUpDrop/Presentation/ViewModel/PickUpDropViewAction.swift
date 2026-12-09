//
//  PickUpDropViewAction.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Unidirectional UI actions accepted by ``PickUpDropViewModel``.
public enum PickUpDropViewAction: Sendable, Equatable {
    /// View became visible
    case didAppear
    /// View disappeared from hierarchy
    case didDisappear
    /// User tapped the "Pick Up from" header field
    case didTapPickupField
    /// User tapped the "Drop to" header field
    case didTapDropField
    /// User tapped the cross button on "Pick Up from" (clears both Pick Up and Drop To)
    case didTapClearPickup
    /// User tapped the cross button on "Drop to" (clears only Drop To)
    case didTapClearDrop
    /// User confirmed a location inside the Apple MapKit picker modal
    case didSelectLocation(DeliveryLocation, mode: LocationSelectionMode)
    /// User tapped directly on the embedded Apple MapKit map
    case didTapMapCoordinate(GeoCoordinate)
    /// User tapped "Initiate Drone" after selecting both addresses
    case didTapInitiateDrone
    /// User dismissed the zone or lookup error banner
    case didDismissError
}
