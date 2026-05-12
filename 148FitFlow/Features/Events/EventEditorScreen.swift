import SwiftUI

struct EventEditorScreen: View {
    @EnvironmentObject private var store: FitFlowStore
    @Environment(\.dismiss) private var dismiss

    @State private var league = ""
    @State private var statusText = ""
    @State private var stage = ""
    @State private var sportIcon = "sportscourt"
    @State private var isLive = true
    @State private var participant1Name = ""
    @State private var participant2Name = ""
    @State private var participant1Score = ""
    @State private var participant2Score = ""
    @State private var oddTitles: [String] = ["P1", "P2", "TOTAL 22.5 O", "TOTAL 22.5 U", "HANDICAP"]
    @State private var oddValues: [String] = ["2.00", "2.00", "1.90", "1.90", "1.75"]

    private let sportIcons = [
        "sportscourt", "soccerball", "figure.run", "figure.strengthtraining.traditional",
        "bicycle", "figure.pool.swim", "calendar", "flame.fill"
    ]

    private static let avatarColors: [Color] = [
        Color(hex: "#F97316"), Color(hex: "#60A5FA"), Color(hex: "#34D399"),
        Color(hex: "#A78BFA"), Color(hex: "#22C55E"), Color(hex: "#FB7185")
    ]

    var body: some View {
        Form {
            Section("Event") {
                TextField("League / title", text: $league)
                TextField("Status", text: $statusText, axis: .vertical)
                    .lineLimit(2...4)
                TextField("Stage", text: $stage)
                Picker("Sport icon", selection: $sportIcon) {
                    ForEach(sportIcons, id: \.self) { name in
                        Label(title(forSymbol: name), systemImage: name).tag(name)
                    }
                }
                Toggle("Live now", isOn: $isLive)
            }
            .onChange(of: isLive) { newValue in
                applyDefaultOddsForMode(live: newValue)
            }

            Section("Participants") {
                TextField("Player / team 1", text: $participant1Name)
                TextField("Player / team 2", text: $participant2Name)
                TextField("Score 1 (optional)", text: $participant1Score)
                TextField("Score 2 (optional)", text: $participant2Score)
            }

            Section("Odds (5 lines)") {
                ForEach(0..<5, id: \.self) { index in
                    HStack(spacing: 8) {
                        TextField("Label", text: oddTitleBinding(index))
                        TextField("Value", text: oddValueBinding(index))
                            .keyboardType(.decimalPad)
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(FitFlowColors.appBackground)
        .navigationTitle("New event")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Create") { save() }
                    .disabled(league.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
    }

    private func title(forSymbol name: String) -> String {
        switch name {
        case "figure.strengthtraining.traditional": return "Strength"
        case "figure.pool.swim": return "Swim"
        default:
            return name.replacingOccurrences(of: ".", with: " ").capitalized
        }
    }

    private func oddTitleBinding(_ index: Int) -> Binding<String> {
        Binding(
            get: { oddTitles[index] },
            set: { oddTitles[index] = $0 }
        )
    }

    private func oddValueBinding(_ index: Int) -> Binding<String> {
        Binding(
            get: { oddValues[index] },
            set: { oddValues[index] = $0 }
        )
    }

    private func applyDefaultOddsForMode(live: Bool) {
        if live {
            oddTitles = ["P1", "P2", "TOTAL 22.5 O", "TOTAL 22.5 U", "HANDICAP"]
        } else {
            oddTitles = ["P1", "DRAW", "P2", "1X", "12"]
        }
        oddValues = ["2.00", "2.00", "1.90", "1.90", "1.75"]
    }

    private func save() {
        let leagueName = league.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !leagueName.isEmpty else { return }

        let n1 = participant1Name.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty ?? "Player 1"
        let n2 = participant2Name.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty ?? "Player 2"
        let s1 = participant1Score.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty
        let s2 = participant2Score.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty

        let colors = Self.avatarColors
        let score1: String? = isLive ? (s1 ?? "0") : s1
        let score2: String? = isLive ? (s2 ?? "0") : s2
        let p1 = MatchParticipant(name: n1, score: score1, avatarColor: colors[0])
        let p2 = MatchParticipant(name: n2, score: score2, avatarColor: colors[1])

        let odds: [OddsItem] = zip(oddTitles, oddValues).map { title, val in
            let t = title.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty ?? "—"
            let v = val.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty ?? "—"
            return OddsItem(title: t, value: v)
        }

        let status = statusText.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty
            ?? (isLive ? "Live" : "Scheduled")
        let stageText = stage.trimmingCharacters(in: .whitespacesAndNewlines).nilIfEmpty ?? "—"

        let event = EventCardModel(
            sportIcon: sportIcon,
            statusText: status,
            league: leagueName,
            stage: stageText,
            participants: [p1, p2],
            odds: odds,
            isLive: isLive
        )
        store.addEvent(event)
        dismiss()
    }
}

private extension String {
    var nilIfEmpty: String? {
        let t = trimmingCharacters(in: .whitespacesAndNewlines)
        return t.isEmpty ? nil : t
    }
}
