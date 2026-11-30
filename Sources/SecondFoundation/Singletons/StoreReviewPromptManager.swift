//
//  Copyright © 2023 Hidden Spectrum, LLC.
//

import Foundation
import os.log
import StoreKit
import SwiftUI


#if os(iOS) || os(macOS)

public extension EnvironmentValues {
    @Entry var reviewPromptManager: StoreReviewPromptManager = .shared
}


public struct StoreReviewPromptEvent: Sendable {
    
    // MARK: Public
    
    public typealias Event = Self
    
    public let points: Int
    public let promptDelayInSeconds: UInt64
    
    // MARK: Lifecycle
    
    public init(points: Int, promptDelayInSeconds: UInt64 = 1) {
        self.points = points
        self.promptDelayInSeconds = promptDelayInSeconds
    }
}


public final class StoreReviewPromptManager: Sendable {
    
    // MARK: Public
    
    public typealias KarmaClosure = @Sendable (Int) -> Void
    public typealias LastPromptVersionClosure = @Sendable (String?, Int) -> Void
    
    public var karma: Int {
        userDefaults.integer(forKey: .reviewPromptKarma)
    }
    
    public var promptPending: Bool {
        if let appVersion {
            return karma >= promptThreshold && lastPromptVersion != appVersion
        } else {
            return karma >= promptThreshold
        }
    }
    
    // MARK: Internal
    
    static let shared = StoreReviewPromptManager(promptThreshold: 100)
    
    var lastPromptVersion: String? {
        userDefaults.string(forKey: .lastVersionPromptedForStoreReview)
    }
    
    let promptThreshold: UInt
    
    // MARK: Private
    
    private let appVersion = AppInfo()?.version
    private let autoPrompt: Bool
    private let karmaChangeAction: KarmaClosure?
    private let log = Logger(subsystem: "io.hiddenspectrum.secondfoundation", category: "StoreReviewPromptManager")
    private let willPromptForReviewAction: LastPromptVersionClosure?
    
    private var userDefaults: UserDefaults {
        .standard
    }
    
    // MARK: Lifecycle
    
    public init(
        promptThreshold: UInt,
        autoPrompt: Bool = true,
        onKarmaChange: KarmaClosure? = nil,
        onWillPromptForReview: LastPromptVersionClosure? = nil
    ) {
        self.autoPrompt = autoPrompt
        self.karmaChangeAction = onKarmaChange
        self.promptThreshold = promptThreshold
        self.willPromptForReviewAction = onWillPromptForReview
    }
    
    // MARK: Event logging
    
    public func logPoints(for event: StoreReviewPromptEvent) {
        let karma = karma + event.points
        setKarma(karma)
        log.debug("Store review prompt karma: \(karma)")
        
        guard karma >= promptThreshold && autoPrompt else {
            return
        }
        
        if let appVersion {
            if lastPromptVersion != appVersion {
                promptForStoreReview(delay: event.promptDelayInSeconds)
            } else {
                log.info("User has already been prompted to review this version, resetting karma")
                setKarma(0)
            }
        } else {
            log.warning("Could not determine app version, user may be prompted to review again for this version")
            promptForStoreReview(delay: event.promptDelayInSeconds)
        }
    }
    
    // MARK: Prompt
    
    public func promptForStoreReview(delay: UInt64 = 0) {
        userDefaults.set(appVersion, forKey: .lastVersionPromptedForStoreReview)
        willPromptForReviewAction?(appVersion, karma)
        setKarma(0)
        
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: delay * 1_000_000_000)
            SKStoreReviewController.requestReview()
        }
    }
    
    public func deferToNextVersion() {
        userDefaults.set(appVersion, forKey: .lastVersionPromptedForStoreReview)
        setKarma(0)
        log.info("Deferred store review prompt to next version")
    }
    
    // MARK: Private
    
    private func setKarma(_ karma: Int) {
        userDefaults.set(karma, forKey: .reviewPromptKarma)
        karmaChangeAction?(karma)
    }
}


private extension String {
    static let reviewPromptKarma = "StoreReviewPromptKarma"
    static let lastVersionPromptedForStoreReview = "LastVersionPromptedForStoreReview"
}

#endif
