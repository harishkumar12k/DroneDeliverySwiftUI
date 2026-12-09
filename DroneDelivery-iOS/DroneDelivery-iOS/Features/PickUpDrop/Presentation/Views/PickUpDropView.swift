//
//  PickUpDropView.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import SwiftUI

/// Root PickUp/Drop tab screen coordinating address fields, Apple MapKit 1 km delivery zone, and 9-stage flight progress.
public struct PickUpDropView: View {
    // MARK: - Constants

    private enum Constants {
        static let mapHeight: CGFloat = 221
    }

    // MARK: - Properties

    private let viewModel: PickUpDropViewModel

    // MARK: - Lifecycle

    /// Creates the PickUpDrop screen backed by its unidirectional ViewModel.
    /// - Parameter viewModel: Feature ViewModel managing screen state and flight animations.
    public init(viewModel: PickUpDropViewModel) {
        self.viewModel = viewModel
    }

    // MARK: - Body

    public var body: some View {
        VStack(spacing: Spacing.zero) {
            headerSection
            weightNoteBanner
            errorNotificationBanner
            embeddedMapSection
            bottomScrollSection
        }
        .background(AppColors.background)
        .onAppear { viewModel.send(.didAppear) }
        .onDisappear { viewModel.send(.didDisappear) }
        .accessibilityIdentifier("pickup_drop_screen")
    }

    private var headerSection: some View {
        PickUpDropHeaderView(
            pickupAddressText: viewModel.state.pickupLocation?.address ?? "",
            dropAddressText: viewModel.state.dropLocation?.address ?? "",
            isPickupEnabled: viewModel.state.isPickupSelectionEnabled,
            isDropEnabled: viewModel.state.isDropSelectionEnabled,
            canClearPickup: viewModel.state.pickupLocation != nil && viewModel.state.isPickupSelectionEnabled,
            canClearDrop: viewModel.state.dropLocation != nil && viewModel.state.isDropSelectionEnabled,
            onTapPickupField: { viewModel.send(.didTapPickupField) },
            onTapDropField: { viewModel.send(.didTapDropField) },
            onTapClearPickup: { viewModel.send(.didTapClearPickup) },
            onTapClearDrop: { viewModel.send(.didTapClearDrop) }
        )
    }

    private var weightNoteBanner: some View {
        Text("Note: Weight of product should be less than 1Kg")
            .font(.footnote.weight(.medium))
            .multilineTextAlignment(.center)
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
            .frame(maxWidth: .infinity)
            .foregroundStyle(AppColors.textLight)
    }

    @ViewBuilder
    private var errorNotificationBanner: some View {
        if let message = viewModel.state.errorMessage {
            HStack(spacing: Spacing.xs) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.footnote)
                Text(message)
                    .font(.caption.weight(.medium))
                    .frame(maxWidth: .infinity, alignment: .leading)
                Button("Dismiss") {
                    viewModel.send(.didDismissError)
                }
                .font(.caption.weight(.bold))
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.xs)
            .background(AppColors.validationError.opacity(0.12))
            .foregroundStyle(AppColors.validationError)
            .accessibilityIdentifier("pickup_drop_error_banner")
        }
    }

    private var embeddedMapSection: some View {
        PickUpDropMapView(state: viewModel.state) { tappedCoordinate in
            viewModel.send(.didTapMapCoordinate(tappedCoordinate))
        }
        .frame(height: Constants.mapHeight)
    }

    private var bottomScrollSection: some View {
        ScrollView {
            PickUpDropActionSectionView(state: viewModel.state) {
                viewModel.send(.didTapInitiateDrone)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    let repository = PreviewPickUpDropRepository()
    let viewModel = PickUpDropViewModel(
        getDroneHubLocationUseCase: GetDroneHubLocationUseCaseImpl(repository: repository),
        resolveAddressUseCase: ResolveAddressUseCaseImpl(repository: repository),
        executeDroneDeliveryUseCase: ExecuteDroneDeliveryUseCaseImpl(repository: repository),
        getLastSuccessfulDeliveryUseCase: GetLastSuccessfulDeliveryUseCaseImpl(repository: repository)
    )
    return PickUpDropView(viewModel: viewModel)
}
