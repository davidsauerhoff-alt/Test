import Foundation
import AppKit

enum SpaceType: String, CaseIterable, Identifiable {
    case walkInCloset = "Walk-in Closet"
    case reachInCloset = "Reach-in Closet"
    case laundryRoom = "Laundry Room"
    case pantry = "Pantry"
    case mudroom = "Mudroom / Entryway"
    case homeOffice = "Home Office"
    case garage = "Garage"
    case kitchen = "Kitchen"
    case bedroom = "Bedroom"
    case livingRoom = "Living Room"
    case bathroom = "Bathroom"
    case wholeHouse = "Whole House Layout"
    case other = "Other Space"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .walkInCloset, .reachInCloset: return "tshirt"
        case .laundryRoom: return "washer"
        case .pantry: return "cabinet"
        case .mudroom: return "shoe"
        case .homeOffice: return "desktopcomputer"
        case .garage: return "car"
        case .kitchen: return "fork.knife"
        case .bedroom: return "bed.double"
        case .livingRoom: return "sofa"
        case .bathroom: return "shower"
        case .wholeHouse: return "house"
        case .other: return "square.grid.2x2"
        }
    }
}

enum DesignGoal: String, CaseIterable, Identifiable {
    case maximizeStorage = "Maximize storage capacity"
    case shelvingLayout = "Plan shelving and drawers for a carpenter"
    case organizationFlow = "Improve organization and daily flow"
    case aestheticRefresh = "Aesthetic refresh / mood and style"
    case smallSpaceTricks = "Small-space optimization tricks"
    case budgetFriendly = "Budget-friendly improvements"
    case fullRedesign = "Full redesign concepts"

    var id: String { rawValue }
}

struct ChatMessage: Identifiable, Equatable {
    let id = UUID()
    let role: Role
    var text: String
    var images: [NSImage]
    let timestamp: Date

    enum Role: String { case user, assistant }

    static func == (lhs: ChatMessage, rhs: ChatMessage) -> Bool { lhs.id == rhs.id }
}

struct DesignBrief {
    var spaceType: SpaceType = .walkInCloset
    var goals: Set<DesignGoal> = [.shelvingLayout, .maximizeStorage]
    var dimensions: String = ""
    var notes: String = ""
    var images: [NSImage] = []

    func compose() -> String {
        var parts: [String] = []
        parts.append("**Space type:** \(spaceType.rawValue)")
        if !goals.isEmpty {
            parts.append("**Goals:** " + goals.map(\.rawValue).joined(separator: "; "))
        }
        if !dimensions.trimmingCharacters(in: .whitespaces).isEmpty {
            parts.append("**Dimensions / measurements:** \(dimensions)")
        }
        if !notes.trimmingCharacters(in: .whitespaces).isEmpty {
            parts.append("**Additional context:** \(notes)")
        }
        if !images.isEmpty {
            parts.append("I have attached \(images.count) photo(s) of the space.")
        }
        parts.append("Please give me a thorough, fluid analysis and concrete design strategies I can act on.")
        return parts.joined(separator: "\n\n")
    }
}
