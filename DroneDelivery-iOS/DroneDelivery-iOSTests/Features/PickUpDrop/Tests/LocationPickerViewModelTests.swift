//
//  LocationPickerViewModelTests.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Testing
@testable import DroneDelivery_iOS

@MainActor
struct LocationPickerViewModelTests {
    @Test func selectingSearchResultOutsideZoneDisplaysErrorAndKeepsConfirmDisabled() {
        // Given
        let hub = GeoCoordinate(latitude: 12.9121, longitude: 77.6446)
        let outsideResult = LocationSearchResult(
            title: "Far Location",
            address: "Far Road, Bangalore",
            coordinate: GeoCoordinate(latitude: 12.9300, longitude: 77.6600),
            distanceFromHubMeters: 2_100.0,
            isWithinAllowedZone: false
        )
        let repository = MockPickUpDropRepository(hubCoordinate: hub, searchResults: [outsideResult])
        let sut = LocationPickerViewModel(
            mode: .pickup,
            hubCoordinate: hub,
            searchDeliveryLocationsUseCase: SearchDeliveryLocationsUseCaseImpl(repository: repository),
            resolveAddressUseCase: ResolveAddressUseCaseImpl(repository: repository)
        )

        // When
        sut.send(.didSelectSearchResult(outsideResult))

        // Then
        #expect(sut.state.selectedLocation == nil)
        #expect(sut.state.canConfirmSelection == false)
        #expect(sut.state.errorMessage?.contains("1000 m") == true)
    }

    @Test func selectingValidSearchResultEnablesConfirmAndEmitsLocation() {
        // Given
        let hub = GeoCoordinate(latitude: 12.9121, longitude: 77.6446)
        let validResult = LocationSearchResult(
            title: "Near Park",
            address: "Near Park, HSK, Bangalore",
            coordinate: GeoCoordinate(latitude: 12.9140, longitude: 77.6450),
            distanceFromHubMeters: 320.0,
            isWithinAllowedZone: true
        )
        let repository = MockPickUpDropRepository(hubCoordinate: hub, searchResults: [validResult])
        let sut = LocationPickerViewModel(
            mode: .pickup,
            hubCoordinate: hub,
            searchDeliveryLocationsUseCase: SearchDeliveryLocationsUseCaseImpl(repository: repository),
            resolveAddressUseCase: ResolveAddressUseCaseImpl(repository: repository)
        )
        var confirmedLocation: DeliveryLocation?
        sut.onLocationConfirmed = { location in confirmedLocation = location }

        // When
        sut.send(.didSelectSearchResult(validResult))
        sut.send(.didTapConfirmSelection)

        // Then
        #expect(sut.state.errorMessage == nil)
        #expect(confirmedLocation?.address == "Near Park, HSK, Bangalore")
        #expect(confirmedLocation?.coordinate == validResult.coordinate)
    }
}
