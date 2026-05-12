import SwiftUI

struct LiveEventDetailScreen: View {
    let event: EventCardModel
    @EnvironmentObject private var store: FitFlowStore

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(event.league)
                .font(.system(size: 24, weight: .bold))
            Text(event.statusText)
                .foregroundStyle(FitFlowColors.secondaryText)
            Text("Stage: \(event.stage)")
                .foregroundStyle(FitFlowColors.primaryText)

            if store.isEventFavorite(event.id) {
                Label("In favorites", systemImage: "star.fill")
                    .foregroundStyle(FitFlowColors.primaryBlue)
            }
            if store.eventReminders.contains(event.id) {
                Label("Reminder enabled", systemImage: "bell.fill")
                    .foregroundStyle(FitFlowColors.secondaryText)
            }
            if let oddID = store.selectedOdd(forEvent: event.id),
               let odd = event.odds.first(where: { $0.id == oddID }) {
                Text("Pick: \(odd.title) @ \(odd.value)")
                    .font(.system(size: 14, weight: .semibold))
            }
            Spacer()
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(FitFlowColors.appBackground.ignoresSafeArea())
        .navigationTitle("Event details")
    }
}

struct LiveStreamPlayerSheet: View {
    let event: EventCardModel
    var onStop: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Text("Live")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(FitFlowColors.accentGreen)
            Text(event.league)
                .font(.system(size: 20, weight: .bold))
            Text(event.statusText)
                .font(.system(size: 13))
                .foregroundStyle(FitFlowColors.secondaryText)
            Spacer()
            Button("Stop") {
                onStop()
            }
            .font(.system(size: 16, weight: .bold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(FitFlowColors.accentGreen)
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .padding(20)
        .presentationDetents([.medium])
    }
}

struct PromoDetailScreen: View {
    let promo: PromoBannerItem
    @State private var joined = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                hero
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                statStrip
                    .padding(.horizontal, 16)
                    .padding(.top, 20)

                storyCard
                    .padding(.horizontal, 16)
                    .padding(.top, 16)

                perksSection
                    .padding(.horizontal, 16)
                    .padding(.top, 20)

                joinBlock
                    .padding(.horizontal, 16)
                    .padding(.top, 22)

                ctaFooter
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                    .padding(.bottom, 28)
            }
        }
        .background(FitFlowColors.appBackground.ignoresSafeArea())
        .navigationTitle(promo.subtitle)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var hero: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 22)
                .fill(
                    LinearGradient(
                        colors: [promo.heroGradientTop, promo.heroGradientBottom],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 22)
                        .stroke(Color.white.opacity(0.35), lineWidth: 1)
                )

            VStack(spacing: 16) {
                Image(promo.icon)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 120)
                    .padding(18)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(Color.white.opacity(0.95))
                            .shadow(color: Color.black.opacity(0.12), radius: 14, x: 0, y: 8)
                    )

                VStack(spacing: 6) {
                    Text(promo.title)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(Color.white)
                        .multilineTextAlignment(.center)
                        .shadow(color: .black.opacity(0.2), radius: 2, x: 0, y: 1)

                    Text(promo.headline)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Color.white.opacity(0.92))
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 10)
                .padding(.bottom, 18)
            }
            .padding(.top, 22)
        }
    }

    private var statStrip: some View {
        HStack(spacing: 10) {
            ForEach(Array(promo.stats.enumerated()), id: \.offset) { _, pair in
                VStack(spacing: 4) {
                    Text(pair.1)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(FitFlowColors.primaryBlue)
                    Text(pair.0.uppercased())
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(FitFlowColors.secondaryText)
                        .tracking(0.6)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(FitFlowColors.cardWhite)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(FitFlowColors.cardBorder, lineWidth: 0.5)
                )
            }
        }
    }

    private var storyCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Inside the offer", systemImage: "text.book.closed.fill")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(FitFlowColors.primaryBlue)

            ForEach(Array(promo.story.enumerated()), id: \.offset) { _, line in
                Text(line)
                    .font(.system(size: 15))
                    .foregroundStyle(FitFlowColors.primaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(FitFlowColors.cardWhite)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(FitFlowColors.cardBorder, lineWidth: 0.5)
        )
        .shadow(color: Color.black.opacity(0.04), radius: 10, x: 0, y: 4)
    }

    private var perksSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Why it fits you")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(FitFlowColors.primaryText)

            ForEach(Array(promo.perks.enumerated()), id: \.offset) { _, line in
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: promo.accentSymbol)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(FitFlowColors.accentGreen)
                        .frame(width: 24)

                    Text(line)
                        .font(.system(size: 15))
                        .foregroundStyle(FitFlowColors.primaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private var joinBlock: some View {
        VStack(spacing: 12) {
            Button {
                withAnimation(.spring(response: 0.45, dampingFraction: 0.72)) {
                    joined = true
                }
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: joined ? "checkmark.circle.fill" : "hand.thumbsup.fill")
                        .font(.system(size: 18, weight: .semibold))
                    Text(joined ? "You're on the list" : "I'm interested — remind me")
                        .font(.system(size: 16, weight: .bold))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(joined ? FitFlowColors.secondaryText : FitFlowColors.accentGreen)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .buttonStyle(.plain)
            .disabled(joined)

            Text(joined ? "We'll highlight matching plans in your weekly flow." : "Tap to save your intent — your Coupon stays in sync.")
                .font(.system(size: 12))
                .foregroundStyle(FitFlowColors.secondaryText)
                .multilineTextAlignment(.center)
        }
    }

    private var ctaFooter: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "bookmark.fill")
                .font(.system(size: 18))
                .foregroundStyle(FitFlowColors.primaryBlue)
                .padding(.top, 2)

            Text(promo.ctaPrompt)
                .font(.system(size: 14))
                .foregroundStyle(FitFlowColors.secondaryText)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(promo.color.opacity(0.55))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(FitFlowColors.cardBorder.opacity(0.6), lineWidth: 0.5)
        )
    }
}

struct ChampionsSeasonScreen: View {
    var body: some View {
        List {
            Section("Standings") {
                standingsRow(rank: "1", name: "North Balance", pts: "42")
                standingsRow(rank: "2", name: "Urban Motion", pts: "38")
                standingsRow(rank: "3", name: "Pulse United", pts: "35")
            }
        }
        .scrollContentBackground(.hidden)
        .background(FitFlowColors.appBackground.ignoresSafeArea())
        .navigationTitle("Season")
    }

    private func standingsRow(rank: String, name: String, pts: String) -> some View {
        HStack {
            Text(rank).font(.system(size: 16, weight: .bold)).frame(width: 28, alignment: .leading)
            Text(name)
            Spacer()
            Text(pts).foregroundStyle(FitFlowColors.secondaryText)
        }
    }
}

struct WorkoutDetailScreen: View {
    let planId: UUID
    var showAddToCoupon: Bool = false
    @EnvironmentObject private var store: FitFlowStore
    @State private var showEdit = false

    private var plan: WorkoutPlan? {
        store.plans.first(where: { $0.id == planId })
    }

    var body: some View {
        Group {
            if let plan {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text(plan.name)
                            .font(.system(size: 24, weight: .bold))

                        detailRow(title: "Duration", value: plan.duration)
                        detailRow(title: "Calories", value: plan.calories)
                        detailRow(title: "Difficulty", value: plan.level)
                        detailRow(title: "Category", value: plan.category)
                        if !plan.focus.isEmpty {
                            detailRow(title: "Focus", value: plan.focus)
                        }
                        if !plan.equipment.isEmpty {
                            detailRow(title: "Equipment", value: plan.equipment)
                        }
                        if !plan.notes.isEmpty {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Notes")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundStyle(FitFlowColors.secondaryText)
                                Text(plan.notes)
                                    .font(.system(size: 15))
                                    .foregroundStyle(FitFlowColors.primaryText)
                            }
                        }

                        if !plan.exercises.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Exercises")
                                    .font(.system(size: 17, weight: .bold))
                                ForEach(plan.exercises) { ex in
                                    exerciseBlock(ex)
                                }
                            }
                        }

                        if showAddToCoupon {
                            Button(store.isSaved(plan) ? "Remove from Coupon" : "Add to Coupon") {
                                store.toggleSaved(plan)
                            }
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(store.isSaved(plan) ? FitFlowColors.hintText : FitFlowColors.accentGreen)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .padding(.top, 4)
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Edit") {
                            showEdit = true
                        }
                    }
                }
                .sheet(isPresented: $showEdit) {
                    NavigationStack {
                        WorkoutEditorScreen(editingPlanId: planId)
                            .environmentObject(store)
                    }
                }
            } else {
                Text("This workout was removed.")
                    .foregroundStyle(FitFlowColors.secondaryText)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background(FitFlowColors.appBackground.ignoresSafeArea())
        .navigationTitle("Workout details")
    }

    private func detailRow(title: String, value: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(FitFlowColors.secondaryText)
            Spacer(minLength: 12)
            Text(value)
                .font(.system(size: 15, weight: .medium))
                .multilineTextAlignment(.trailing)
        }
    }

    private func exerciseBlock(_ ex: WorkoutExercise) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(ex.name)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(FitFlowColors.primaryText)
            HStack(spacing: 12) {
                if !ex.sets.isEmpty, !ex.reps.isEmpty {
                    Text("\(ex.sets)×\(ex.reps)")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(FitFlowColors.primaryBlue)
                } else if !ex.reps.isEmpty {
                    Text(ex.reps)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(FitFlowColors.primaryBlue)
                } else if !ex.sets.isEmpty {
                    Text("\(ex.sets) sets")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(FitFlowColors.primaryBlue)
                }
                if !ex.weight.isEmpty {
                    Text(ex.weight)
                        .font(.system(size: 13))
                        .foregroundStyle(FitFlowColors.secondaryText)
                }
                if !ex.restSeconds.isEmpty {
                    Text("Rest \(ex.restSeconds)s")
                        .font(.system(size: 13))
                        .foregroundStyle(FitFlowColors.secondaryText)
                }
            }
            if !ex.notes.isEmpty {
                Text(ex.notes)
                    .font(.system(size: 13))
                    .foregroundStyle(FitFlowColors.secondaryText)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(FitFlowColors.cardWhite)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(FitFlowColors.cardBorder, lineWidth: 0.5)
        )
    }
}

struct AppProgressScreen: View {
    @EnvironmentObject private var store: FitFlowStore

    var body: some View {
        List {
            Section("Summary") {
                LabeledContent("Workouts completed", value: "\(store.completedPlans.count)")
                LabeledContent("Saved in coupon", value: "\(store.savedPlans.count)")
                LabeledContent("Weekly goal", value: "\(store.workoutTargetPerWeek) workouts")
                LabeledContent("Calories target", value: "\(store.caloriesTargetPerDay) kcal / day")
            }
            Section("Live picks") {
                LabeledContent("Events in favorites", value: "\(store.favoriteEventIDs.count)")
            }
        }
        .scrollContentBackground(.hidden)
        .background(FitFlowColors.appBackground.ignoresSafeArea())
        .navigationTitle("Progress")
    }
}

struct RecommendedLiveListScreen: View {
    private let sample: [String] = [
        "City Night Run Cup",
        "Open Water Sprint",
        "Indoor Bike Race — Heat 2"
    ]

    var body: some View {
        List(sample, id: \.self) { name in
            Text(name)
        }
        .scrollContentBackground(.hidden)
        .background(FitFlowColors.appBackground.ignoresSafeArea())
        .navigationTitle("Recommended Live")
    }
}
