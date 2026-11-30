//
//  Copyright © 2023 Hidden Spectrum, LLC.
//

#if os(iOS) || os(macOS)

@testable import SecondFoundation

import Foundation
import os
import Testing


@Suite("StoreReviewPromptManager Tests", .serialized)
struct StoreReviewPromptManagerTests {
    
    // MARK: Private
    
    private let promptedKarma = OSAllocatedUnfairLock<Int?>(initialState: nil)
    private let reportedKarma = OSAllocatedUnfairLock<Int?>(initialState: nil)
    private let reviewPromptManager: StoreReviewPromptManager
    
    // MARK: Lifecycle
    
    init() {
        if let bundleID = Bundle.main.bundleIdentifier {
            UserDefaults.standard.removePersistentDomain(forName: bundleID)
        }
        let promptedKarma = promptedKarma
        let reportedKarma = reportedKarma
        reviewPromptManager = StoreReviewPromptManager(
            promptThreshold: 5,
            onKarmaChange: { karma in
                reportedKarma.withLock { $0 = karma }
            },
            onWillPromptForReview: { _, karma in
                promptedKarma.withLock { $0 = karma }
            }
        )
    }
    
    // MARK: Tests
    
    @Test("Karma starts at zero")
    func karmaInitialization() {
        #expect(reviewPromptManager.karma == 0)
    }
    
    @Test("Logging points reports the new karma to the change action")
    func karmaChangeAction() async {
        reviewPromptManager.logPoints(for: .init(points: 2))
        
        let karma = reportedKarma.withLock { $0 }
        #expect(karma == 2)
    }
    
    @Test("Karma accumulates while below the prompt threshold")
    func promptThresholdNotReached() async {
        reviewPromptManager.logPoints(for: .init(points: 3))
        
        #expect(reviewPromptManager.karma == 3)
    }
    
    @Test("Reaching the threshold reports karma to the prompt action, then resets karma")
    func promptThresholdReached() async {
        reviewPromptManager.logPoints(for: .init(points: 5))
        
        let karma = promptedKarma.withLock { $0 }
        #expect(karma == 5)
        #expect(reviewPromptManager.karma == 0)
    }
}

#endif
