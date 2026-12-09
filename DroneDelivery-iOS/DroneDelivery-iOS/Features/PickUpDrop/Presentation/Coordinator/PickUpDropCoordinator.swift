//
//  PickUpDropCoordinator.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Observation
import SwiftUI

/// Coordinator owning ``PickUpDropViewModel`` lifecycle and modal MapKit picker presentation.
@Observable
@MainActor
public final class PickUpDropCoordinator {
    // MARK: - Properties

    /// Currently presented modal route bound cleanly to the root screen
    public var presentedRoute: PickUpDropRoute?
    /// Retained feature ViewModel ensuring state and drone animation persist across tab switches
    public let viewModel: PickUpDropViewModel

    private let searchDeliveryLocationsUseCase: SearchDeliveryLocationsUseCase
    private let resolveAddressUseCase: ResolveAddressUseCase

    // MARK: - Lifecycle

    /// Creates the PickUpDrop coordinator with Domain Use Case dependencies.
    public init(
        getDroneHubLocationUseCase: GetDroneHubLocationUseCase,
        resolveAddressUseCase: ResolveAddressUseCase,
        searchDeliveryLocationsUseCase: SearchDeliveryLocationsUseCase,
        executeDroneDeliveryUseCase: ExecuteDroneDeliveryUseCase,
        getLastSuccessfulDeliveryUseCase: GetLastSuccessfulDeliveryUseCase
    ) {
        self.searchDeliveryLocationsUseCase = searchDeliveryLocationsUseCase
        self.resolveAddressUseCase = resolveAddressUseCase
        self.viewModel = PickUpDropViewModel(
            getDroneHubLocationUseCase: getDroneHubLocationUseCase,
            resolveAddressUseCase: resolveAddressUseCase,
            executeDroneDeliveryUseCase: executeDroneDeliveryUseCase,
            getLastSuccessfulDeliveryUseCase: getLastSuccessfulDeliveryUseCase
        )
        bindRoutes()
    }

    // MARK: - Public Methods

    /// Builds the root PickUpDrop SwiftUI view backed by the retained ViewModel.
    public func makePickUpDropView() -> some View {
        PickUpDropView(viewModel: viewModel)
    }

    /// Builds the Apple MapKit location picker view for either Pick Up or Drop To selection.
    /// - Parameter mode: Target address field being edited.
    /// - Returns: A configured ``LocationPickerView`` wired with coordinator dismissal and selection callbacks.
    public func makeLocationPickerView(for mode: LocationSelectionMode) -> some View {
        let existingLocation: DeliveryLocation? = switch mode {
        case .pickup:
            viewModel.state.pickupLocation
        case .drop:
            viewModel.state.dropLocation
        }

        let pickerViewModel = LocationPickerViewModel(
            mode: mode,
            hubCoordinate: viewModel.state.droneHubCoordinate,
            initialSelectedLocation: existingLocation,
            allowedRadiusMeters: viewModel.state.allowedRadiusMeters,
            searchDeliveryLocationsUseCase: searchDeliveryLocationsUseCase,
            resolveAddressUseCase: resolveAddressUseCase
        )

        pickerViewModel.onLocationConfirmed = { [weak self] selectedLocation in
            guard let self else { return }
            self.viewModel.send(.didSelectLocation(selectedLocation, mode: mode))
            self.presentedRoute = nil
        }

        pickerViewModel.onDismiss = { [weak self] in
            guard let self else { return }
            self.presentedRoute = nil
        }

        return LocationPickerView(viewModel: pickerViewModel)
    }

    // MARK: - Private Helpers

    private func bindRoutes() {
        viewModel.onRoute = { [weak self] route in
            guard let self else { return }
            self.presentedRoute = route
        }
    }
}
