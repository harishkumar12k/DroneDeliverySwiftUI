//
//  ResolveAddressUseCaseTests.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Testing
@testable import DroneDelivery_iOS

struct ResolveAddressUseCaseTests {
    @Test func acceptsCoordinateWithinOneKilometerZone() async throws {
        // Given
        let hub = GeoCoordinate(latitude: 12.9121, longitude: 77.6446)
        let candidate = GeoCoordinate(latitude: 12.9150, longitude: 77.6450)
        let repository = MockPickUpDropRepository(
            hubCoordinate: hub,
            reverseGeocodedAddress: "42 Park View, HSK, Bangalore",
            distanceOverride: { _, _ in 650.0 }
        )
        let sut = ResolveAddressUseCaseImpl(repository: repository, configuration: .standard)

        // When
        let location = try await sut.execute(coordinate: candidate, hubCoordinate: hub)

        // Then
        #expect(location.address == "42 Park View, HSK, Bangalore")
        #expect(location.coordinate == candidate)
    }

    @Test func acceptsCoordinateOnExactOneKilometerBoundary() async throws {
        // Given
        let hub = GeoCoordinate(latitude: 12.9121, longitude: 77.6446)
        let candidate = GeoCoordinate(latitude: 12.9200, longitude: 77.6446)
        let repository = MockPickUpDropRepository(
            hubCoordinate: hub,
            reverseGeocodedAddress: "Perimeter Edge, HSK",
            distanceOverride: { _, _ in 1_000.0 }
        )
        let sut = ResolveAddressUseCaseImpl(repository: repository, configuration: .standard)

        // When
        let location = try await sut.execute(coordinate: candidate, hubCoordinate: hub)

        // Then
        #expect(location.address == "Perimeter Edge, HSK")
    }

    @Test func throwsOutsideZoneErrorBeyondOneKilometer() async {
        // Given
        let hub = GeoCoordinate(latitude: 12.9121, longitude: 77.6446)
        let outsideCandidate = GeoCoordinate(latitude: 12.9300, longitude: 77.6600)
        let repository = MockPickUpDropRepository(
            hubCoordinate: hub,
            distanceOverride: { _, _ in 1_250.0 }
        )
        let sut = ResolveAddressUseCaseImpl(repository: repository, configuration: .standard)

        // When / Then
        await #expect(throws: PickUpDropDomainError.outsideDeliveryZone(distanceMeters: 1_250.0, allowedRadiusMeters: 1_000.0)) {
            try await sut.execute(coordinate: outsideCandidate, hubCoordinate: hub)
        }
    }
}
