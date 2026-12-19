import Testing
@testable import Every_Cam_App_iOS_Build

struct OnboardingStepTests {
    @Test func tourHasThirteenUniqueSteps() {
        let steps = OnboardingStep.allCases
        #expect(steps.count == 13)
        #expect(Set(steps.map(\.id)).count == steps.count)
    }

    @Test func tourStartsWithShutterAndEndsWithAssignment() {
        #expect(OnboardingStep.allCases.first == .recordButton)
        #expect(OnboardingStep.allCases.last == .assignmentTrigger)
    }

    @Test func everyStepHasAFallbackIcon() {
        for step in OnboardingStep.allCases {
            #expect(!step.fallbackSystemImage.isEmpty)
        }
    }
}
