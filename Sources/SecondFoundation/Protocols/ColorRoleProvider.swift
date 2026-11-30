//
//  Copyright © 2024 Hidden Spectrum, LLC.
//

import Foundation


/// Raw values index into the color storage, so keep them small and dense (a plain `Int` enum).
public protocol ColorRoleProvider: RawRepresentable, Hashable, Sendable where RawValue == Int {
}
