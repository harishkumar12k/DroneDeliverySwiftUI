//
//  LocationPickerView.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import CoreLocation
import MapKit
import SwiftUI

/// Modal Apple MapKit search and map-tap picker restricted to the highlighted 1 km Drone Hub perimeter.
public struct LocationPickerView: View {
    // MARK: - Constants

    private enum Constants {
        static let mapSpanMeters: CLLocationDistance = 2_600
        static let zoneFillOpacity: Double = 0.5
        static let zoneStrokeWidth: CGFloat = 2
        static let resultsMaxHeight: CGFloat = 220
        static let confirmButtonHeight: CGFloat = 46
        static let pinBadgeSize: CGFloat = 28
    }

    // MARK: - Properties

    private let viewModel: LocationPickerViewModel
    @State private var cameraPosition: MapCameraPosition

    // MARK: - Lifecycle

    /// Creates the Apple MapKit location picker view.
    /// - Parameter viewModel: Picker ViewModel handling search, map taps, and 1 km validation.
    public init(viewModel: LocationPickerViewModel) {
        self.viewModel = viewModel
        let focusCoordinate = viewModel.state.selectedLocation?.coordinate ?? viewModel.state.hubCoordinate
        let region = MKCoordinateRegion(
            center: CLLocationCoordinate2D(
                latitude: focusCoordinate.latitude,
                longitude: focusCoordinate.longitude
            ),
            latitudinalMeters: Constants.mapSpanMeters,
            longitudinalMeters: Constants.mapSpanMeters
        )
        _cameraPosition = State(initialValue: .region(region))
    }

    // MARK: - Body

    public var body: some View {
        NavigationStack {
            VStack(spacing: Spacing.zero) {
                errorBannerSection
                interactiveMapContainer
                confirmationFooter
            }
            .navigationTitle(viewModel.state.mode.pickerNavigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { viewModel.send(.didTapCancel) }
                }
            }
            .onDisappear { viewModel.send(.didDisappear) }
        }
    }

    private var searchInputBar: some View {
        HStack(spacing: Spacing.xs) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(AppColors.strikethroughPrice)

            TextField("Search address or place within 1 km", text: searchQueryBinding)
                .textInputAutocapitalization(.words)
                .submitLabel(.search)
                .onSubmit { viewModel.send(.didSubmitSearch) }

            if viewModel.state.isSearching {
                ProgressView()
            } else if !viewModel.state.searchQuery.isEmpty {
                Button {
                    viewModel.send(.didUpdateSearchQuery(""))
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(AppColors.strikethroughPrice)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, Spacing.sm)
        .padding(.vertical, Spacing.sm)
        .background(AppColors.searchBarBackground)
        .clipShape(RoundedRectangle(cornerRadius: Radius.button))
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
    }

    @ViewBuilder
    private var errorBannerSection: some View {
        if let errorMessage = viewModel.state.errorMessage {
            Text(errorMessage)
                .font(.caption.weight(.medium))
                .padding(.horizontal, Spacing.md)
                .padding(.vertical, Spacing.xs)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppColors.validationError.opacity(0.12))
                .foregroundStyle(AppColors.validationError)
        }
    }

    private var interactiveMapContainer: some View {
        ZStack(alignment: .top) {
            MapReader { proxy in
                Map(position: $cameraPosition) {
                    MapCircle(
                        center: clCoordinate(viewModel.state.hubCoordinate),
                        radius: viewModel.state.allowedRadiusMeters
                    )
                    .foregroundStyle(AppColors.allowedDeliveryZone.opacity(Constants.zoneFillOpacity))
                    .stroke(AppColors.allowedDeliveryZone, lineWidth: Constants.zoneStrokeWidth)

                    Annotation("Drone Hub", coordinate: clCoordinate(viewModel.state.hubCoordinate)) {
                        Image(systemName: "building.2.fill")
                            .font(.caption.weight(.bold))
                            .frame(width: Constants.pinBadgeSize, height: Constants.pinBadgeSize)
                            .background(AppColors.primary)
                            .clipShape(Circle())
                            .foregroundStyle(.white)
                    }

                    if let selected = viewModel.state.selectedLocation {
                        Annotation(
                            viewModel.state.mode.headerTitle,
                            coordinate: clCoordinate(selected.coordinate)
                        ) {
                            Image(systemName: "mappin.circle.fill")
                                .font(.title2)
                                .foregroundStyle(AppColors.validationError)
                        }
                    }
                }
                .onTapGesture { point in
                    handleMapTap(at: point, proxy: proxy)
                }
            }

            if !viewModel.state.searchResults.isEmpty {
                searchResultsOverlay
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var searchResultsOverlay: some View {
        ScrollView {
            LazyVStack(spacing: Spacing.xxxs) {
                ForEach(viewModel.state.searchResults) { result in
                    LocationSearchResultRowView(result: result) {
                        selectSearchResult(result)
                    }
                }
            }
        }
        .frame(maxHeight: Constants.resultsMaxHeight)
        .background(AppColors.background)
        .clipShape(RoundedRectangle(cornerRadius: Radius.card))
        .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 4)
        .padding(.horizontal, Spacing.md)
        .padding(.top, Spacing.xs)
    }

    private var confirmationFooter: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text(footerAddressPreviewText)
                .font(.subheadline.weight(.medium))
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)
                .foregroundStyle(AppColors.textLight)

            Button {
                viewModel.send(.didTapConfirmSelection)
            } label: {
                Text("Confirm \(viewModel.state.mode.headerTitle)")
                    .font(.headline.weight(.bold))
                    .frame(maxWidth: .infinity, minHeight: Constants.confirmButtonHeight)
                    .background(viewModel.state.canConfirmSelection ? AppColors.primary : AppColors.tabUnselected)
                    .clipShape(RoundedRectangle(cornerRadius: Radius.button))
                    .foregroundStyle(.white)
            }
            .buttonStyle(.plain)
            .disabled(!viewModel.state.canConfirmSelection)
            .accessibilityIdentifier("confirm_location_button")
        }
        .padding(Spacing.md)
        .background(AppColors.background)
    }

    // MARK: - Private Helpers

    private var searchQueryBinding: Binding<String> {
        Binding(
            get: { viewModel.state.searchQuery },
            set: { viewModel.send(.didUpdateSearchQuery($0)) }
        )
    }

    private var footerAddressPreviewText: String {
        if viewModel.state.isResolvingCoordinate {
            return "Resolving selected map location..."
        }
        if let selectedAddress = viewModel.state.selectedLocation?.address {
            return selectedAddress
        }
        return "Tap anywhere inside the 1 km green circle or search an address."
    }

    private func handleMapTap(at point: CGPoint, proxy: MapProxy) {
        guard let coordinate = proxy.convert(point, from: .local) else { return }
        viewModel.send(
            .didTapMapCoordinate(GeoCoordinate(latitude: coordinate.latitude, longitude: coordinate.longitude))
        )
    }

    private func selectSearchResult(_ result: LocationSearchResult) {
        viewModel.send(.didSelectSearchResult(result))
        if result.isWithinAllowedZone {
            cameraPosition = .region(
                MKCoordinateRegion(
                    center: clCoordinate(result.coordinate),
                    latitudinalMeters: Constants.mapSpanMeters,
                    longitudinalMeters: Constants.mapSpanMeters
                )
            )
        }
    }

    private func clCoordinate(_ coordinate: GeoCoordinate) -> CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: coordinate.latitude, longitude: coordinate.longitude)
    }
}

#Preview {
    let repository = PreviewPickUpDropRepository()
    let viewModel = LocationPickerViewModel(
        mode: .pickup,
        hubCoordinate: GeoCoordinate(latitude: 12.9121, longitude: 77.6446),
        searchDeliveryLocationsUseCase: SearchDeliveryLocationsUseCaseImpl(repository: repository),
        resolveAddressUseCase: ResolveAddressUseCaseImpl(repository: repository)
    )
    return LocationPickerView(viewModel: viewModel)
}
