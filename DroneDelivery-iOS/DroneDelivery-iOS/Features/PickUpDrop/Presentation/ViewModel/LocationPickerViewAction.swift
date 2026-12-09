//
//  LocationPickerViewAction.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Unidirectional UI actions accepted by ``LocationPickerViewModel``.
public enum LocationPickerViewAction: Sendable, Equatable {
    /// Search input text changed
    case didUpdateSearchQuery(String)
    /// User submitted the keyboard search action
    case didSubmitSearch
    /// User tapped a candidate row returned by Apple MapKit search
    case didSelectSearchResult(LocationSearchResult)
    /// User tapped a coordinate on the picker map
    case didTapMapCoordinate(GeoCoordinate)
    /// User tapped the confirm button to return the chosen address
    case didTapConfirmSelection
    /// User tapped Cancel/Close on the picker sheet
    case didTapCancel
    /// Picker sheet disappeared from view hierarchy
    case didDisappear
}
