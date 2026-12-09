//
//  LocationPickerViewModel.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation
import Observation

/// Unidirectional `@MainActor` ViewModel driving MapKit search and 1 km zone selection in the picker sheet.
@Observable
@MainActor
public final class LocationPickerViewModel {
    // MARK: - Constants

    private enum Constants {
        static let searchDebounceNanoseconds: Duration = .milliseconds(300)
    }

    // MARK: - Properties

    /// Current immutable picker UI state
    public private(set) var state: LocationPickerViewState
    /// Callback triggered when the user confirms a valid location within 1 km
    public var onLocationConfirmed: ((DeliveryLocation) -> Void)?
    /// Callback triggered when the user cancels selection
    public var onDismiss: (() -> Void)?

    private let searchDeliveryLocationsUseCase: SearchDeliveryLocationsUseCase
    private let resolveAddressUseCase: ResolveAddressUseCase

    private var searchTask: Task<Void, Never>?
    private var resolveTask: Task<Void, Never>?

    // MARK: - Lifecycle

    /// Creates a location picker ViewModel.
    public init(
        mode: LocationSelectionMode,
        hubCoordinate: GeoCoordinate,
        initialSelectedLocation: DeliveryLocation? = nil,
        allowedRadiusMeters: Double = DroneFlightConfiguration.standard.allowedRadiusMeters,
        searchDeliveryLocationsUseCase: SearchDeliveryLocationsUseCase,
        resolveAddressUseCase: ResolveAddressUseCase
    ) {
        self.searchDeliveryLocationsUseCase = searchDeliveryLocationsUseCase
        self.resolveAddressUseCase = resolveAddressUseCase
        self.state = LocationPickerViewState(
            mode: mode,
            hubCoordinate: hubCoordinate,
            allowedRadiusMeters: allowedRadiusMeters,
            selectedLocation: initialSelectedLocation
        )
    }

    // MARK: - Public Methods

    /// Processes all picker interactions deterministically in unidirectional flow.
    public func send(_ action: LocationPickerViewAction) {
        switch action {
        case .didUpdateSearchQuery(let query):
            handleSearchQueryUpdate(query)

        case .didSubmitSearch:
            executeSearch(debounced: false)

        case .didSelectSearchResult(let result):
            handleSearchResultSelection(result)

        case .didTapMapCoordinate(let coordinate):
            handleMapCoordinateTap(coordinate)

        case .didTapConfirmSelection:
            guard let location = state.selectedLocation else { return }
            onLocationConfirmed?(location)

        case .didTapCancel:
            cancelPendingTasks()
            onDismiss?()

        case .didDisappear:
            cancelPendingTasks()
        }
    }

    // MARK: - Private Helpers

    private func handleSearchQueryUpdate(_ query: String) {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        updateState(
            searchQuery: query,
            searchResults: trimmed.isEmpty ? [] : nil,
            isSearching: trimmed.isEmpty ? false : nil,
            errorMessage: .some(nil)
        )

        if trimmed.isEmpty {
            searchTask?.cancel()
            searchTask = nil
            return
        }

        executeSearch(debounced: true)
    }

    private func executeSearch(debounced: Bool) {
        let currentQuery = state.searchQuery
        let hubCoordinate = state.hubCoordinate

        searchTask?.cancel()
        searchTask = Task { @MainActor [weak self] in
            if debounced {
                try? await Task.sleep(for: Constants.searchDebounceNanoseconds)
            }
            guard let self, !Task.isCancelled else { return }

            self.updateState(isSearching: true, errorMessage: .some(nil))
            do {
                let results = try await self.searchDeliveryLocationsUseCase.execute(
                    query: currentQuery,
                    hubCoordinate: hubCoordinate
                )
                guard !Task.isCancelled else { return }
                self.updateState(searchResults: results, isSearching: false)
            } catch {
                guard !Task.isCancelled else { return }
                self.updateState(
                    searchResults: [],
                    isSearching: false,
                    errorMessage: .some(error.localizedDescription)
                )
            }
            self.searchTask = nil
        }
    }

    private func handleSearchResultSelection(_ result: LocationSearchResult) {
        guard result.isWithinAllowedZone else {
            let zoneError = PickUpDropDomainError.outsideDeliveryZone(
                distanceMeters: result.distanceFromHubMeters,
                allowedRadiusMeters: state.allowedRadiusMeters
            )
            updateState(errorMessage: .some(zoneError.localizedDescription))
            return
        }

        let location = DeliveryLocation(address: result.address, coordinate: result.coordinate)
        updateState(
            searchResults: [],
            selectedLocation: .some(location),
            errorMessage: .some(nil)
        )
    }

    private func handleMapCoordinateTap(_ coordinate: GeoCoordinate) {
        resolveTask?.cancel()
        let hubCoordinate = state.hubCoordinate
        updateState(isResolvingCoordinate: true, errorMessage: .some(nil))

        resolveTask = Task { @MainActor [weak self] in
            guard let self else { return }
            do {
                let resolvedLocation = try await self.resolveAddressUseCase.execute(
                    coordinate: coordinate,
                    hubCoordinate: hubCoordinate
                )
                guard !Task.isCancelled else { return }
                self.updateState(
                    selectedLocation: .some(resolvedLocation),
                    isResolvingCoordinate: false,
                    errorMessage: .some(nil)
                )
            } catch {
                guard !Task.isCancelled else { return }
                self.updateState(
                    isResolvingCoordinate: false,
                    errorMessage: .some(error.localizedDescription)
                )
            }
            self.resolveTask = nil
        }
    }

    private func cancelPendingTasks() {
        searchTask?.cancel()
        searchTask = nil
        resolveTask?.cancel()
        resolveTask = nil
    }

    private func updateState(
        searchQuery: String? = nil,
        searchResults: [LocationSearchResult]? = nil,
        selectedLocation: DeliveryLocation?? = nil,
        isSearching: Bool? = nil,
        isResolvingCoordinate: Bool? = nil,
        errorMessage: String?? = nil
    ) {
        state = LocationPickerViewState(
            mode: state.mode,
            hubCoordinate: state.hubCoordinate,
            allowedRadiusMeters: state.allowedRadiusMeters,
            searchQuery: searchQuery ?? state.searchQuery,
            searchResults: searchResults ?? state.searchResults,
            selectedLocation: selectedLocation ?? state.selectedLocation,
            isSearching: isSearching ?? state.isSearching,
            isResolvingCoordinate: isResolvingCoordinate ?? state.isResolvingCoordinate,
            errorMessage: errorMessage ?? state.errorMessage
        )
    }
}
