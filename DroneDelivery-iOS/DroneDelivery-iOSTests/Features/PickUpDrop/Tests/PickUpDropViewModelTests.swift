//
//  PickUpDropViewModelTests.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Testing
@testable import DroneDelivery_iOS

@MainActor
struct PickUpDropViewModelTests {
    @Test func initialStateStartsEmptyWithDropDisabledAndPromptVisible() {
        // Given
        let sut = makeViewModel()

        // When / Then
        #expect(sut.state.pickupLocation == nil)
        #expect(sut.state.dropLocation == nil)
        #expect(sut.state.isPickupSelectionEnabled == true)
        #expect(sut.state.isDropSelectionEnabled == false)
        #expect(sut.state.shouldShowSelectAddressPrompt == true)
        #expect(sut.state.canInitiateDrone == false)
    }

    @Test func dropRemainsDisabledAndIgnoresTapUntilPickupIsSelected() {
        // Given
        let sut = makeViewModel()
        var capturedRoutes: [PickUpDropRoute] = []
        sut.onRoute = { route in capturedRoutes.append(route) }

        // When
        sut.send(.didTapDropField)
        sut.send(.didTapPickupField)

        // Then
        #expect(capturedRoutes == [.locationPicker(.pickup)])
    }

    @Test func selectingBothLocationsEnablesInitiateDroneButton() {
        // Given
        let sut = makeViewModel()
        let pickup = DeliveryLocation(
            address: "Pickup Spot",
            coordinate: GeoCoordinate(latitude: 12.9130, longitude: 77.6450)
        )
        let drop = DeliveryLocation(
            address: "Drop Spot",
            coordinate: GeoCoordinate(latitude: 12.9150, longitude: 77.6470)
        )

        // When
        sut.send(.didSelectLocation(pickup, mode: .pickup))
        let stateAfterPickup = sut.state
        sut.send(.didSelectLocation(drop, mode: .drop))

        // Then
        #expect(stateAfterPickup.isDropSelectionEnabled == true)
        #expect(stateAfterPickup.shouldShowSelectAddressPrompt == true)
        #expect(stateAfterPickup.canInitiateDrone == false)
        #expect(sut.state.shouldShowSelectAddressPrompt == false)
        #expect(sut.state.canInitiateDrone == true)
    }

    @Test func clearingDropDeletesOnlyDropWhileClearingPickupDeletesBoth() {
        // Given
        let sut = makeViewModel()
        let pickup = DeliveryLocation(
            address: "Pickup Spot",
            coordinate: GeoCoordinate(latitude: 12.9130, longitude: 77.6450)
        )
        let drop = DeliveryLocation(
            address: "Drop Spot",
            coordinate: GeoCoordinate(latitude: 12.9150, longitude: 77.6470)
        )
        sut.send(.didSelectLocation(pickup, mode: .pickup))
        sut.send(.didSelectLocation(drop, mode: .drop))

        // When: Clear Drop only
        sut.send(.didTapClearDrop)

        // Then
        #expect(sut.state.pickupLocation == pickup)
        #expect(sut.state.dropLocation == nil)
        #expect(sut.state.isDropSelectionEnabled == true)

        // When: Clear Pick Up after re-selecting Drop
        sut.send(.didSelectLocation(drop, mode: .drop))
        sut.send(.didTapClearPickup)

        // Then
        #expect(sut.state.pickupLocation == nil)
        #expect(sut.state.dropLocation == nil)
        #expect(sut.state.isDropSelectionEnabled == false)
        #expect(sut.state.shouldShowSelectAddressPrompt == true)
    }

    @Test func initiatingDroneCompletesNineStagesAndFormatsCompletionMessage() async {
        // Given
        let fastConfig = DroneFlightConfiguration(
            allowedRadiusMeters: 1_000.0,
            droneSpeedMetersPerSecond: 30_000.0,
            stationaryStageDurationSeconds: 0.01,
            animationFrameIntervalSeconds: 0.005
        )
        let sut = makeViewModel(configuration: fastConfig)
        let pickup = DeliveryLocation(
            address: "Pickup Spot",
            coordinate: GeoCoordinate(latitude: 12.9130, longitude: 77.6450)
        )
        let drop = DeliveryLocation(
            address: "Drop Spot",
            coordinate: GeoCoordinate(latitude: 12.9150, longitude: 77.6470)
        )
        sut.send(.didSelectLocation(pickup, mode: .pickup))
        sut.send(.didSelectLocation(drop, mode: .drop))

        // When
        sut.send(.didTapInitiateDrone)
        for _ in 0..<50 where sut.state.missionStatus != .completed {
            try? await Task.sleep(for: .milliseconds(20))
        }

        // Then
        #expect(sut.state.missionStatus == .completed)
        #expect(sut.state.stages.count == 9)
        #expect(sut.state.stages.allSatisfy { $0.status == .completed })
        #expect(sut.state.lastSuccessfulDeliveryMessage?.hasPrefix("Your last PickUp/Drop is Successful on ") == true)
        #expect(sut.state.lastSuccessfulDeliveryMessage?.contains(" and ") == true)
    }

    private func makeViewModel(
        configuration: DroneFlightConfiguration = .standard
    ) -> PickUpDropViewModel {
        let repository = MockPickUpDropRepository(distanceOverride: { _, _ in 150.0 })
        return PickUpDropViewModel(
            getDroneHubLocationUseCase: GetDroneHubLocationUseCaseImpl(repository: repository),
            resolveAddressUseCase: ResolveAddressUseCaseImpl(
                repository: repository,
                configuration: configuration
            ),
            executeDroneDeliveryUseCase: ExecuteDroneDeliveryUseCaseImpl(
                repository: repository,
                configuration: configuration
            ),
            getLastSuccessfulDeliveryUseCase: GetLastSuccessfulDeliveryUseCaseImpl(repository: repository),
            initialConfiguration: configuration
        )
    }
}
