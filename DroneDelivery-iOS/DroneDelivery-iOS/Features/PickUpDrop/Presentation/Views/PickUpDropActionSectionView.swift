//
//  PickUpDropActionSectionView.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import SwiftUI

/// Bottom PickUpDrop section rendering the address prompt, "Initiate Drone" button, 9-stage timeline, and completion message.
public struct PickUpDropActionSectionView: View {
    // MARK: - Constants

    private enum Constants {
        static let statusBadgeHorizontalPadding: CGFloat = 20
        static let statusBadgeVerticalPadding: CGFloat = 10
        static let buttonHeight: CGFloat = 48
    }

    // MARK: - Properties

    private let state: PickUpDropViewState
    private let onTapInitiateDrone: () -> Void

    // MARK: - Lifecycle

    /// Creates the bottom action and progress section view.
    /// - Parameters:
    ///   - state: Current immutable PickUpDrop ViewState.
    ///   - onTapInitiateDrone: Callback triggered when tapping "Initiate Drone".
    public init(state: PickUpDropViewState, onTapInitiateDrone: @escaping () -> Void) {
        self.state = state
        self.onTapInitiateDrone = onTapInitiateDrone
    }

    // MARK: - Body

    public var body: some View {
        VStack(spacing: Spacing.md) {
            if state.shouldShowSelectAddressPrompt {
                selectAddressPromptCard
                historicalDeliveryBanner
            } else if state.canInitiateDrone {
                initiateDroneButton
                historicalDeliveryBanner
            } else {
                PickUpDropTimelineView(
                    stages: state.stages,
                    remainingTimeText: state.remainingStageTimeText
                )
                missionStatusFooter
            }
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.md)
    }

    private var selectAddressPromptCard: some View {
        VStack(spacing: Spacing.xs) {
            Image(systemName: "mappin.and.ellipse")
                .font(.title2)
                .foregroundStyle(AppColors.primary)

            Text("Please select address")
                .font(.headline.weight(.semibold))
                .foregroundStyle(AppColors.textLight)

            Text(promptInstructionText)
                .font(.footnote)
                .multilineTextAlignment(.center)
                .foregroundStyle(AppColors.strikethroughPrice)
        }
        .padding(Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(AppColors.searchBarBackground)
        .clipShape(RoundedRectangle(cornerRadius: Radius.card))
        .accessibilityIdentifier("select_address_prompt")
    }

    private var initiateDroneButton: some View {
        Button(action: onTapInitiateDrone) {
            Text("Initiate Drone")
                .font(.headline.weight(.bold))
                .frame(maxWidth: .infinity, minHeight: Constants.buttonHeight)
                .background(AppColors.primary)
                .clipShape(RoundedRectangle(cornerRadius: Radius.button))
                .foregroundStyle(.white)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("initiate_drone_button")
    }

    @ViewBuilder
    private var missionStatusFooter: some View {
        switch state.missionStatus {
        case .inProgress:
            Text("In Progress")
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, Constants.statusBadgeHorizontalPadding)
                .padding(.vertical, Constants.statusBadgeVerticalPadding)
                .background(AppColors.deliveryProgressGreen)
                .clipShape(RoundedRectangle(cornerRadius: Radius.button))
                .foregroundStyle(.white)
                .accessibilityIdentifier("mission_in_progress_badge")

        case .completed:
            if let message = state.lastSuccessfulDeliveryMessage {
                completionSuccessBanner(message: message)
            }

        case .idle:
            EmptyView()
        }
    }

    @ViewBuilder
    private var historicalDeliveryBanner: some View {
        if let message = state.lastSuccessfulDeliveryMessage {
            completionSuccessBanner(message: message)
        }
    }

    private func completionSuccessBanner(message: String) -> some View {
        HStack(spacing: Spacing.xs) {
            Image(systemName: "checkmark.seal.fill")
                .font(.title3)
                .foregroundStyle(AppColors.deliveryProgressGreen)

            Text(message)
                .font(.subheadline.weight(.semibold))
                .multilineTextAlignment(.leading)
                .foregroundStyle(AppColors.textDark)
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.deliveryProgressGreen.opacity(0.16))
        .clipShape(RoundedRectangle(cornerRadius: Radius.card))
        .overlay(
            RoundedRectangle(cornerRadius: Radius.card)
                .stroke(AppColors.deliveryProgressGreen, lineWidth: 1)
        )
        .accessibilityIdentifier("last_delivery_success_banner")
    }

    private var promptInstructionText: String {
        if state.pickupLocation == nil {
            return "Tap Pick Up from above or tap inside the highlighted 1 km green zone on the map."
        }
        return "Now tap Drop to above or tap the destination inside the highlighted 1 km green zone."
    }
}

#Preview {
    PickUpDropActionSectionView(
        state: PickUpDropViewState(
            pickupLocation: DeliveryLocation(
                address: "Hub Point, HSK",
                coordinate: GeoCoordinate(latitude: 12.9121, longitude: 77.6446)
            ),
            dropLocation: DeliveryLocation(
                address: "Drop Point, HSK",
                coordinate: GeoCoordinate(latitude: 12.9150, longitude: 77.6470)
            )
        ),
        onTapInitiateDrone: {}
    )
}
