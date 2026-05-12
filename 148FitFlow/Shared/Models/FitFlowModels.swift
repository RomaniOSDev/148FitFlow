import SwiftUI

struct PromoBannerItem: Identifiable, Hashable {
    let id: UUID
    let title: String
    let subtitle: String
    let color: Color
    let icon: String
    /// One-line hook on the detail screen.
    let headline: String
    /// Short paragraphs for the story card.
    let story: [String]
    /// Bullet points with checkmarks.
    let perks: [String]
    /// Small stat tiles: (label, value).
    let stats: [(String, String)]
    /// Leading SF Symbol for perk rows.
    let accentSymbol: String
    let heroGradientTop: Color
    let heroGradientBottom: Color
    let ctaPrompt: String

    init(
        id: UUID = UUID(),
        title: String,
        subtitle: String,
        color: Color,
        icon: String,
        headline: String,
        story: [String],
        perks: [String],
        stats: [(String, String)],
        accentSymbol: String,
        heroGradientTop: Color,
        heroGradientBottom: Color,
        ctaPrompt: String
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.color = color
        self.icon = icon
        self.headline = headline
        self.story = story
        self.perks = perks
        self.stats = stats
        self.accentSymbol = accentSymbol
        self.heroGradientTop = heroGradientTop
        self.heroGradientBottom = heroGradientBottom
        self.ctaPrompt = ctaPrompt
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: PromoBannerItem, rhs: PromoBannerItem) -> Bool {
        lhs.id == rhs.id
    }
}

struct CategoryItem: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let color: Color
    let icon: String

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: CategoryItem, rhs: CategoryItem) -> Bool {
        lhs.id == rhs.id
    }
}

struct OddsItem: Identifiable, Hashable {
    let id: UUID
    let title: String
    let value: String

    init(id: UUID = UUID(), title: String, value: String) {
        self.id = id
        self.title = title
        self.value = value
    }
}

struct MatchParticipant: Identifiable, Hashable {
    let id: UUID
    let name: String
    let score: String?
    let avatarColor: Color

    init(id: UUID = UUID(), name: String, score: String?, avatarColor: Color) {
        self.id = id
        self.name = name
        self.score = score
        self.avatarColor = avatarColor
    }
}

struct EventCardModel: Identifiable, Hashable {
    let id: UUID
    let sportIcon: String
    let statusText: String
    let league: String
    let stage: String
    let participants: [MatchParticipant]
    let odds: [OddsItem]
    let isLive: Bool

    init(
        id: UUID = UUID(),
        sportIcon: String,
        statusText: String,
        league: String,
        stage: String,
        participants: [MatchParticipant],
        odds: [OddsItem],
        isLive: Bool
    ) {
        self.id = id
        self.sportIcon = sportIcon
        self.statusText = statusText
        self.league = league
        self.stage = stage
        self.participants = participants
        self.odds = odds
        self.isLive = isLive
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: EventCardModel, rhs: EventCardModel) -> Bool {
        lhs.id == rhs.id
    }
}

extension EventCardModel {
    /// Built-in sample events (stable ids for store seed).
    static var seedEvents: [EventCardModel] {
        let e1 = UUID(uuidString: "E1111111-1111-1111-1111-111111111111")!
        let e2 = UUID(uuidString: "E2222222-2222-2222-2222-222222222222")!
        let e3 = UUID(uuidString: "E3333333-3333-3333-3333-333333333333")!
        let e4 = UUID(uuidString: "E4444444-4444-4444-4444-444444444444")!
        let e5 = UUID(uuidString: "E5555555-5555-5555-5555-555555555555")!

        return [
            EventCardModel(
                id: e1,
                sportIcon: "sportscourt",
                statusText: "Event in progress / 1st set",
                league: "ATP. Madrid",
                stage: "Round of 32",
                participants: [
                    MatchParticipant(name: "R. Nadal", score: "4", avatarColor: Color(hex: "#F97316")),
                    MatchParticipant(name: "C. Ruud", score: "3", avatarColor: Color(hex: "#60A5FA"))
                ],
                odds: defaultOddsLive(),
                isLive: true
            ),
            EventCardModel(
                id: e2,
                sportIcon: "soccerball",
                statusText: "Event in progress / 2nd half",
                league: "Premier Fitness League",
                stage: "Week 9",
                participants: [
                    MatchParticipant(name: "Pulse United", score: "2", avatarColor: Color(hex: "#34D399")),
                    MatchParticipant(name: "Move City", score: "1", avatarColor: Color(hex: "#A78BFA"))
                ],
                odds: [
                    OddsItem(title: "P1", value: "1.80"),
                    OddsItem(title: "P2", value: "2.31"),
                    OddsItem(title: "TOTAL 22.5 O", value: "1.97"),
                    OddsItem(title: "TOTAL 22.5 U", value: "1.79"),
                    OddsItem(title: "HANDICAP", value: "1.66")
                ],
                isLive: true
            ),
            EventCardModel(
                id: e3,
                sportIcon: "figure.run",
                statusText: "Event in progress / 1st set",
                league: "Pro Endurance Tour",
                stage: "Stage 3",
                participants: [
                    MatchParticipant(name: "Cardio Storm", score: "1", avatarColor: Color(hex: "#F97316")),
                    MatchParticipant(name: "Sprint Lab", score: "0", avatarColor: Color(hex: "#22C55E"))
                ],
                odds: [
                    OddsItem(title: "P1", value: "1.76"),
                    OddsItem(title: "P2", value: "2.22"),
                    OddsItem(title: "TOTAL 22.5 O", value: "1.84"),
                    OddsItem(title: "TOTAL 22.5 U", value: "1.90"),
                    OddsItem(title: "HANDICAP", value: "1.70")
                ],
                isLive: true
            ),
            EventCardModel(
                id: e4,
                sportIcon: "figure.strengthtraining.traditional",
                statusText: "Event in progress / round 2",
                league: "Strength Battle Cup",
                stage: "Quarterfinal",
                participants: [
                    MatchParticipant(name: "Iron Core", score: "3", avatarColor: Color(hex: "#60A5FA")),
                    MatchParticipant(name: "Power Crew", score: "2", avatarColor: Color(hex: "#A78BFA"))
                ],
                odds: [
                    OddsItem(title: "P1", value: "1.58"),
                    OddsItem(title: "P2", value: "2.48"),
                    OddsItem(title: "TOTAL 22.5 O", value: "1.99"),
                    OddsItem(title: "TOTAL 22.5 U", value: "1.74"),
                    OddsItem(title: "HANDICAP", value: "1.69")
                ],
                isLive: true
            ),
            EventCardModel(
                id: e5,
                sportIcon: "calendar",
                statusText: "24.04 · 22:00",
                league: "Global Fitness League",
                stage: "Final stage",
                participants: [
                    MatchParticipant(name: "North Balance", score: nil, avatarColor: Color(hex: "#06B6D4")),
                    MatchParticipant(name: "Urban Motion", score: nil, avatarColor: Color(hex: "#FB7185"))
                ],
                odds: [
                    OddsItem(title: "P1", value: "1.94"),
                    OddsItem(title: "DRAW", value: "3.20"),
                    OddsItem(title: "P2", value: "2.08"),
                    OddsItem(title: "1X", value: "1.33"),
                    OddsItem(title: "12", value: "1.41")
                ],
                isLive: false
            )
        ]
    }

    private static func defaultOddsLive() -> [OddsItem] {
        [
            OddsItem(title: "P1", value: "1.65"),
            OddsItem(title: "P2", value: "2.12"),
            OddsItem(title: "TOTAL 22.5 O", value: "1.92"),
            OddsItem(title: "TOTAL 22.5 U", value: "1.88"),
            OddsItem(title: "HANDICAP", value: "1.73")
        ]
    }
}
