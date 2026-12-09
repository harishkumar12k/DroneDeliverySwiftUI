//
//  ExecuteDroneDeliveryUseCaseTests.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Testing
@testable import DroneDelivery_iOS

struct ExecuteDroneDeliveryUseCaseTests {
    @Test func scheduleHasNineExactStagesAndCorrectThirtyMetersPerSecondTiming() {
        // Given
        let hub = GeoCoordinate(latitude: 12.9121, longitude: 77.6446)
        let pickup = GeoCoordinate(latitude: 12.9140, longitude: 77.6446)
        let drop = GeoCoordinate(latitude: 12.9160, longitude: 77.6460)
        let repository = MockPickUpDropRepository(
            hubCoordinate: hub,
            distanceOverride: { source, destination in
                if source == hub && destination == pickup { return 300.0 }
                if source == pickup && destination == drop { return 600.0 }
                return 900.0
            }
        )
        let sut = ExecuteDroneDeliveryUseCaseImpl(repository: repository, configuration: .standard)

        // When
        let schedule = sut.makeStageSchedule(
            hubCoordinate: hub,
            pickupCoordinate: pickup,
            dropCoordinate: drop
        )

        // Then
        #expect(schedule.count == 9)
        #expect(schedule[0].stage.title == "Drone Take OFF from Drone Hub")
        #expect(schedule[0].durationSeconds == 10.0)
        #expect(schedule[1].stage.title == "In Transit to Pick Up location")
        #expect(schedule[1].durationSeconds == 10.0)
        #expect(schedule[2].stage.title == "Arrived and waiting for package")
        #expect(schedule[2].durationSeconds == 10.0)
        #expect(schedule[3].stage.title == "Analysing the weight of product")
        #expect(schedule[3].durationSeconds == 10.0)
        #expect(schedule[4].stage.title == "Examining surrounding to Take-OFF")
        #expect(schedule[4].durationSeconds == 10.0)
        #expect(schedule[5].stage.title == "Drone Take OFF from Pick Up location")
        #expect(schedule[5].durationSeconds == 10.0)
        #expect(schedule[6].stage.title == "Drone Transit to Drop Location")
        #expect(schedule[6].durationSeconds == 20.0)
        #expect(schedule[7].stage.title == "Arrived and delivered the package")
        #expect(schedule[7].durationSeconds == 10.0)
        #expect(schedule[8].stage.title == "Return to Drone Hub")
        #expect(schedule[8].durationSeconds == 30.0)
    }

    @Test func executeStreamsAllNineStagesCompletesAndPersistsTimestamp() async {
        // Given
        let hub = GeoCoordinate(latitude: 12.9121, longitude: 77.6446)
        let pickup = GeoCoordinate(latitude: 12.9140, longitude: 77.6446)
        let drop = GeoCoordinate(latitude: 12.9160, longitude: 77.6470)
        let spy = MockDeliveryDateSpy()
        let repository = MockPickUpDropRepository(
            hubCoordinate: hub,
            distanceOverride: { _, _ in 300.0 },
            savedDateSpy: spy
        )
        let fastConfig = DroneFlightConfiguration(
            allowedRadiusMeters: 1_000.0,
            droneSpeedMetersPerSecond: 15_000.0,
            stationaryStageDurationSeconds: 0.015,
            animationFrameIntervalSeconds: 0.005
        )
        let sut = ExecuteDroneDeliveryUseCaseImpl(repository: repository, configuration: fastConfig)

        // When
        var observedStages: [DeliveryStageType] = []
        var finalSnapshot: DroneFlightProgress?
        for await progress in sut.execute(
            hubCoordinate: hub,
            pickupCoordinate: pickup,
            dropCoordinate: drop
        ) {
            if observedStages.last != progress.currentStage {
                observedStages.append(progress.currentStage)
            }
            finalSnapshot = progress
        }

        // Then
        #expect(observedStages == DeliveryStageType.allCases)
        #expect(finalSnapshot?.isCompleted == true)
        #expect(finalSnapshot?.droneCoordinate == hub)
        #expect(finalSnapshot?.completedAt != nil)
        #expect(finalSnapshot?.stages.allSatisfy { $0.status == .completed } == true)
        let persistedDate = await spy.latest()
        #expect(persistedDate != nil)
    }
}
