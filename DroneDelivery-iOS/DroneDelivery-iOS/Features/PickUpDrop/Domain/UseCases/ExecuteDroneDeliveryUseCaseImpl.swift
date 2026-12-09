//
//  ExecuteDroneDeliveryUseCaseImpl.swift
//  DroneDelivery-iOS
//
//  Created by Harish Kumar on 29/11/26.
//

import Foundation

/// Default implementation of ``ExecuteDroneDeliveryUseCase`` simulating straight-line 30 m/s drone flight across 9 stages.
public struct ExecuteDroneDeliveryUseCaseImpl: ExecuteDroneDeliveryUseCase {
    // MARK: - Nested Types

    private struct StageFlightPlan: Sendable {
        let stage: DeliveryStageType
        let startCoordinate: GeoCoordinate
        let endCoordinate: GeoCoordinate
        let headingDegrees: Double
        let durationSeconds: TimeInterval
    }

    // MARK: - Constants

    private enum Constants {
        static let minimumSpeedMetersPerSecond: Double = 0.001
        static let attosecondsPerSecond: Double = 1_000_000_000_000_000_000.0
        static let stationaryTickIntervalSeconds: TimeInterval = 1.0
        static let minimumTickIntervalSeconds: TimeInterval = 0.005
    }

    // MARK: - Properties

    private let repository: PickUpDropRepository
    private let configuration: DroneFlightConfiguration

    // MARK: - Lifecycle

    /// Creates the delivery execution use case.
    /// - Parameters:
    ///   - repository: Repository used for geodesic distance calculation and completion persistence.
    ///   - configuration: Flight parameters (zone radius, drone speed, stationary stage durations).
    public init(
        repository: PickUpDropRepository,
        configuration: DroneFlightConfiguration = .standard
    ) {
        self.repository = repository
        self.configuration = configuration
    }

    // MARK: - Public Methods

    /// Builds the ordered 9-stage flight schedule with transit durations derived from straight-line distance at 30 m/s.
    public func makeStageSchedule(
        hubCoordinate: GeoCoordinate,
        pickupCoordinate: GeoCoordinate,
        dropCoordinate: GeoCoordinate
    ) -> [DeliveryStageItem] {
        buildFlightPlans(
            hubCoordinate: hubCoordinate,
            pickupCoordinate: pickupCoordinate,
            dropCoordinate: dropCoordinate
        ).map { plan in
            DeliveryStageItem(
                stage: plan.stage,
                status: .pending,
                durationSeconds: plan.durationSeconds
            )
        }
    }

    /// Streams live 9-stage flight snapshots until completion or task cancellation.
    public func execute(
        hubCoordinate: GeoCoordinate,
        pickupCoordinate: GeoCoordinate,
        dropCoordinate: GeoCoordinate
    ) -> AsyncStream<DroneFlightProgress> {
        let flightPlans = buildFlightPlans(
            hubCoordinate: hubCoordinate,
            pickupCoordinate: pickupCoordinate,
            dropCoordinate: dropCoordinate
        )

        return AsyncStream { continuation in
            let workerTask = Task {
                await streamMission(
                    plans: flightPlans,
                    hubCoordinate: hubCoordinate,
                    dropCoordinate: dropCoordinate,
                    continuation: continuation
                )
            }

            continuation.onTermination = { _ in
                workerTask.cancel()
            }
        }
    }

    // MARK: - Private Helpers

    private func buildFlightPlans(
        hubCoordinate: GeoCoordinate,
        pickupCoordinate: GeoCoordinate,
        dropCoordinate: GeoCoordinate
    ) -> [StageFlightPlan] {
        let speed = max(configuration.droneSpeedMetersPerSecond, Constants.minimumSpeedMetersPerSecond)
        let stationaryDuration = configuration.stationaryStageDurationSeconds

        let hubToPickupMeters = repository.distanceMeters(from: hubCoordinate, to: pickupCoordinate)
        let pickupToDropMeters = repository.distanceMeters(from: pickupCoordinate, to: dropCoordinate)
        let dropToHubMeters = repository.distanceMeters(from: dropCoordinate, to: hubCoordinate)

        let hubToPickupHeading = hubCoordinate.bearingDegrees(to: pickupCoordinate)
        let pickupToDropHeading = pickupCoordinate.bearingDegrees(to: dropCoordinate)
        let dropToHubHeading = dropCoordinate.bearingDegrees(to: hubCoordinate)

        return [
            StageFlightPlan(
                stage: .takeOffFromHub,
                startCoordinate: hubCoordinate,
                endCoordinate: hubCoordinate,
                headingDegrees: hubToPickupHeading,
                durationSeconds: stationaryDuration
            ),
            StageFlightPlan(
                stage: .transitToPickup,
                startCoordinate: hubCoordinate,
                endCoordinate: pickupCoordinate,
                headingDegrees: hubToPickupHeading,
                durationSeconds: hubToPickupMeters / speed
            ),
            StageFlightPlan(
                stage: .arrivedAndWaitingForPackage,
                startCoordinate: pickupCoordinate,
                endCoordinate: pickupCoordinate,
                headingDegrees: hubToPickupHeading,
                durationSeconds: stationaryDuration
            ),
            StageFlightPlan(
                stage: .analysingPackageWeight,
                startCoordinate: pickupCoordinate,
                endCoordinate: pickupCoordinate,
                headingDegrees: hubToPickupHeading,
                durationSeconds: stationaryDuration
            ),
            StageFlightPlan(
                stage: .examiningSurroundingToTakeOff,
                startCoordinate: pickupCoordinate,
                endCoordinate: pickupCoordinate,
                headingDegrees: pickupToDropHeading,
                durationSeconds: stationaryDuration
            ),
            StageFlightPlan(
                stage: .takeOffFromPickup,
                startCoordinate: pickupCoordinate,
                endCoordinate: pickupCoordinate,
                headingDegrees: pickupToDropHeading,
                durationSeconds: stationaryDuration
            ),
            StageFlightPlan(
                stage: .transitToDrop,
                startCoordinate: pickupCoordinate,
                endCoordinate: dropCoordinate,
                headingDegrees: pickupToDropHeading,
                durationSeconds: pickupToDropMeters / speed
            ),
            StageFlightPlan(
                stage: .arrivedAndDelivered,
                startCoordinate: dropCoordinate,
                endCoordinate: dropCoordinate,
                headingDegrees: dropToHubHeading,
                durationSeconds: stationaryDuration
            ),
            StageFlightPlan(
                stage: .returnToHub,
                startCoordinate: dropCoordinate,
                endCoordinate: hubCoordinate,
                headingDegrees: dropToHubHeading,
                durationSeconds: dropToHubMeters / speed
            )
        ]
    }

    private func streamMission(
        plans: [StageFlightPlan],
        hubCoordinate: GeoCoordinate,
        dropCoordinate: GeoCoordinate,
        continuation: AsyncStream<DroneFlightProgress>.Continuation
    ) async {
        let clock = ContinuousClock()

        for index in plans.indices {
            guard !Task.isCancelled else {
                continuation.finish()
                return
            }

            let activePlan = plans[index]
            let stagesSnapshot = makeStagesSnapshot(plans: plans, activeIndex: index)

            continuation.yield(
                DroneFlightProgress(
                    currentStage: activePlan.stage,
                    stages: stagesSnapshot,
                    droneCoordinate: activePlan.startCoordinate,
                    droneHeadingDegrees: activePlan.headingDegrees,
                    currentStageRemainingSeconds: activePlan.durationSeconds,
                    isCompleted: false,
                    completedAt: nil
                )
            )

            await animateStage(
                plan: activePlan,
                stagesSnapshot: stagesSnapshot,
                clock: clock,
                continuation: continuation
            )

            guard !Task.isCancelled else {
                continuation.finish()
                return
            }
        }

        let completedStages = plans.map { plan in
            DeliveryStageItem(
                stage: plan.stage,
                status: .completed,
                durationSeconds: plan.durationSeconds
            )
        }
        let completionDate = Date()
        await repository.saveLastSuccessfulDeliveryDate(completionDate)

        continuation.yield(
            DroneFlightProgress(
                currentStage: .returnToHub,
                stages: completedStages,
                droneCoordinate: hubCoordinate,
                droneHeadingDegrees: dropCoordinate.bearingDegrees(to: hubCoordinate),
                currentStageRemainingSeconds: 0,
                isCompleted: true,
                completedAt: completionDate
            )
        )
        continuation.finish()
    }

    private func animateStage(
        plan: StageFlightPlan,
        stagesSnapshot: [DeliveryStageItem],
        clock: ContinuousClock,
        continuation: AsyncStream<DroneFlightProgress>.Continuation
    ) async {
        guard plan.durationSeconds > 0 else { return }

        let startInstant = clock.now
        let tickSeconds: TimeInterval = if plan.stage.isTransitStage {
            max(configuration.animationFrameIntervalSeconds, Constants.minimumTickIntervalSeconds)
        } else {
            min(
                Constants.stationaryTickIntervalSeconds,
                max(plan.durationSeconds, Constants.minimumTickIntervalSeconds)
            )
        }

        while !Task.isCancelled {
            try? await clock.sleep(for: .seconds(tickSeconds))
            guard !Task.isCancelled else { return }

            let elapsedDuration = startInstant.duration(to: clock.now)
            let elapsedSeconds = secondsValue(from: elapsedDuration)
            let progressFraction = min(max(elapsedSeconds / plan.durationSeconds, 0.0), 1.0)
            let interpolatedCoordinate = plan.startCoordinate.interpolated(
                to: plan.endCoordinate,
                fraction: progressFraction
            )
            let remainingSeconds = max(plan.durationSeconds - elapsedSeconds, 0.0)

            continuation.yield(
                DroneFlightProgress(
                    currentStage: plan.stage,
                    stages: stagesSnapshot,
                    droneCoordinate: interpolatedCoordinate,
                    droneHeadingDegrees: plan.headingDegrees,
                    currentStageRemainingSeconds: remainingSeconds,
                    isCompleted: false,
                    completedAt: nil
                )
            )

            if progressFraction >= 1.0 {
                break
            }
        }
    }

    private func makeStagesSnapshot(plans: [StageFlightPlan], activeIndex: Int) -> [DeliveryStageItem] {
        plans.enumerated().map { index, plan in
            let status: DeliveryStageStatus = if index < activeIndex {
                .completed
            } else if index == activeIndex {
                .inProgress
            } else {
                .pending
            }

            return DeliveryStageItem(
                stage: plan.stage,
                status: status,
                durationSeconds: plan.durationSeconds
            )
        }
    }

    private func secondsValue(from duration: Duration) -> TimeInterval {
        let components = duration.components
        return Double(components.seconds)
            + (Double(components.attoseconds) / Constants.attosecondsPerSecond)
    }
}
