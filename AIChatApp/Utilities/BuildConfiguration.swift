//
//  BuildConfiguration.swift
//  AIChatApp
//

import Foundation

/// Which build is running. Comes from the compilation flags set per configuration
/// in Build Settings → Swift Compiler - Custom Flags (MOCK / DEV; Prod has none).
enum BuildConfiguration: String {
    case mock = "Mock"
    case dev = "Dev"
    case prod = "Prod"

    static var current: BuildConfiguration {
        #if MOCK
        return .mock
        #elseif DEV
        return .dev
        #else
        return .prod
        #endif
    }
}
