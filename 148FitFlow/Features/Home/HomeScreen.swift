import SwiftUI

struct HomeScreen: View {
    @EnvironmentObject private var store: FitFlowStore

    @State private var selectedCategory: CategoryItem?
    @State private var showCategoryScreen = false
    @State private var showOnlyFavorites = false
    @State private var showSearch = false
    @State private var selectedEvent: EventCardModel?
    @State private var showEventDetails = false
    @State private var streamEvent: EventCardModel?
    @State private var menuEvent: EventCardModel?
    @State private var showMenuDialog = false
    @State private var showCreateEvent = false

    private let banners: [PromoBannerItem] = [
        PromoBannerItem(
            id: UUID(uuidString: "BBBB1111-1111-1111-1111-111111111111")!,
            title: "Bonus for first workout",
            subtitle: "Run",
            color: FitFlowColors.blueBanner,
            icon: "BonusforFirstWorkout",
            headline: "Your first session pays you back",
            story: [
                "Complete any run or cardio workout from Training Programs and unlock a one-time bonus boost toward your weekly goal.",
                "Track the streak on the home feed and keep the momentum — small wins add up fast."
            ],
            perks: [
                "Bonus counts once on your first completed workout",
                "Works with any program in the Cardio category",
                "Shown in Progress after you finish a session"
            ],
            stats: [("Bonus", "+1 week"), ("Focus", "Running"), ("Level", "Open")],
            accentSymbol: "figure.run",
            heroGradientTop: Color(hex: "#2563EB"),
            heroGradientBottom: Color(hex: "#93C5FD"),
            ctaPrompt: "Pick a run plan, add it to your Coupon, and tap Start when you're ready."
        ),
        PromoBannerItem(
            id: UUID(uuidString: "BBBB2222-2222-2222-2222-222222222222")!,
            title: "30-day yoga challenge",
            subtitle: "Yoga",
            color: FitFlowColors.pinkBanner,
            icon: "30DayYogaChallenge",
            headline: "A calmer streak in thirty days",
            story: [
                "Short daily flows that fit between meetings — balance, breath, and mobility without leaving home.",
                "Swap intensity for consistency: the challenge celebrates showing up, not perfection."
            ],
            perks: [
                "Micro-sessions from 12 to 20 minutes",
                "Gentle progression — no gear required",
                "Mix with Recovery filters in Workouts"
            ],
            stats: [("Days", "30"), ("Session", "~15 min"), ("Style", "Flow")],
            accentSymbol: "figure.yoga",
            heroGradientTop: Color(hex: "#BE185D"),
            heroGradientBottom: Color(hex: "#FBCFE8"),
            ctaPrompt: "Save mobility sessions to your Coupon and log them as you go."
        ),
        PromoBannerItem(
            id: UUID(uuidString: "BBBB3333-3333-3333-3333-333333333333")!,
            title: "Star cyclists league",
            subtitle: "Bike",
            color: FitFlowColors.greenBanner,
            icon: "StarLeagueofCyclists",
            headline: "Ride with the leaderboard energy",
            story: [
                "Structured bike blocks with clear warm-up and cool-down so indoor and outdoor rides both feel race-ready.",
                "Compare your cadence goals week over week — the league vibe is about steady watts, not all-out sprints every day."
            ],
            perks: [
                "Intervals + endurance templates in Cardio",
                "Spots for outdoor distance or indoor trainer",
                "Share progress from the Coupon tab"
            ],
            stats: [("League", "Open"), ("Format", "Mixed"), ("Ride", "Bike")],
            accentSymbol: "bicycle",
            heroGradientTop: Color(hex: "#047857"),
            heroGradientBottom: Color(hex: "#A7F3D0"),
            ctaPrompt: "Stack bike workouts in Coupon and complete them when the weather fits."
        ),
        PromoBannerItem(
            id: UUID(uuidString: "BBBB4444-4444-4444-4444-444444444444")!,
            title: "Great swimmers family",
            subtitle: "Swim",
            color: FitFlowColors.yellowBanner,
            icon: "GreatFamilyofSwimmers",
            headline: "Pool sessions that feel like a team sport",
            story: [
                "Technique-first drills paired with easy volume — perfect if you're back in the water or sharpening turns.",
                "Family-friendly pacing: everyone logs their own lane while sharing the same training theme."
            ],
            perks: [
                "Drill blocks + optional distance targets",
                "Recovery-friendly cooldown built in",
                "Tag Swim in categories to filter fast"
            ],
            stats: [("Pool", "25 m+"), ("Tone", "Tech"), ("Group", "Yes")],
            accentSymbol: "figure.pool.swim",
            heroGradientTop: Color(hex: "#B45309"),
            heroGradientBottom: Color(hex: "#FDE68A"),
            ctaPrompt: "Add swim-oriented plans to Coupon and tick them off after each visit."
        )
    ]

    private let categories: [CategoryItem] = [
        .init(title: "Run", color: Color(hex: "#FF6B35"), icon: "run"),
        .init(title: "Yoga", color: Color(hex: "#8B5CF6"), icon: "yoga"),
        .init(title: "Strength", color: Color(hex: "#0891B2"), icon: "strenght"),
        .init(title: "Bike", color: Color(hex: "#DC2626"), icon: "bike"),
        .init(title: "Swim", color: Color(hex: "#D97706"), icon: "swim"),
        .init(title: "Goals", color: Color(hex: "#6B7280"), icon: "goals")
    ]

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    navHeader
                    promoSection
                    categoriesSection
                    championsBanner
                    filterRow
                    SectionHeaderView(title: "LIVE", count: "(\(filteredEvents.count))", trailing: "MORE LIVE »", showsGreenDot: true)
                    if filteredEvents.isEmpty {
                        Text("No events match filters. Turn off ★ or add favorites from the event menu.")
                            .font(.system(size: 13))
                            .foregroundStyle(FitFlowColors.secondaryText)
                            .multilineTextAlignment(.center)
                            .padding(16)
                    }
                    VStack(spacing: 8) {
                        ForEach(filteredEvents) { event in
                            EventCardView(
                                model: event,
                                selectedOddID: store.selectedOdd(forEvent: event.id),
                                onCardTap: {
                                    selectedEvent = event
                                    showEventDetails = true
                                },
                                onPlayTap: {
                                    store.setPlayingEvent(event.id)
                                    streamEvent = event
                                },
                                onMenuTap: {
                                    menuEvent = event
                                    showMenuDialog = true
                                },
                                onOddTap: { odd in
                                    store.selectOdd(eventID: event.id, oddID: odd.id)
                                }
                            )
                        }
                    }
                    .padding(.top, 10)
                    .padding(.bottom, 12)
                }
            }
            .navigationDestination(isPresented: $showEventDetails) {
                if let selectedEvent {
                    LiveEventDetailScreen(event: selectedEvent)
                }
            }
            .navigationDestination(isPresented: $showCategoryScreen) {
                if let selectedCategory {
                    SportCategoryScreen(category: selectedCategory)
                }
            }
            .navigationDestination(for: PromoBannerItem.self) { promo in
                PromoDetailScreen(promo: promo)
            }
            .sheet(isPresented: $showCreateEvent) {
                NavigationStack {
                    EventEditorScreen()
                        .environmentObject(store)
                }
            }
            .sheet(isPresented: $showSearch) {
                SearchScreen(events: store.events, plans: store.plans) { picked in
                    selectedEvent = picked
                    showSearch = false
                    showEventDetails = true
                }
            }
            .sheet(item: $streamEvent) { event in
                LiveStreamPlayerSheet(event: event) {
                    store.setPlayingEvent(nil)
                    streamEvent = nil
                }
            }
            .confirmationDialog("Event options", isPresented: $showMenuDialog, titleVisibility: .visible) {
                if let e = menuEvent {
                    Button(store.isEventFavorite(e.id) ? "Remove from favorites" : "Add to favorites") {
                        store.toggleEventFavorite(e.id)
                    }
                    Button(store.eventReminders.contains(e.id) ? "Remove reminder" : "Remind me") {
                        store.toggleEventReminder(e.id)
                    }
                    ShareLink(item: e.league + " — " + e.statusText) {
                        Text("Share")
                    }
                    Button("Delete event", role: .destructive) {
                        store.removeEvent(id: e.id)
                    }
                    Button("Cancel", role: .cancel) {}
                }
            }
        }
        .background(FitFlowColors.appBackground.ignoresSafeArea())
    }

    private var navHeader: some View {
        HStack {
            Text("Today")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.white)
            Spacer()
            Text("Plan")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.white.opacity(0.85))
        }
        .padding(.horizontal, 12)
        .padding(.top, 10)
        .padding(.bottom, 12)
        .background(FitFlowColors.primaryBlue)
    }

    private var promoSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(banners) { item in
                    NavigationLink(value: item) {
                        VStack(spacing: 8) {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(item.color.opacity(0.9))
                                .frame(height: 70)
                                .overlay(
                                    Image(item.icon)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(height: 54)
                                )
                            Text(item.title)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(Color(hex: "#2A4A7F"))
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                        }
                        .frame(width: 96)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 8)
                        .background(item.color)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
        }
    }

    private var categoriesSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(categories) { item in
                    Button {
                        selectedCategory = item
                        showCategoryScreen = true
                    } label: {
                        VStack(spacing: 6) {
                            Circle()
                                .fill(item.color)
                                .frame(width: 52, height: 52)
                                .overlay(
                                    Group {
                                        if ["run", "strenght", "bike", "goals", "swim", "yoga"].contains(item.icon) {
                                            Image(item.icon)
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: 28, height: 28)
                                        } else {
                                            Image(systemName: item.icon)
                                                .font(.system(size: 20))
                                                .foregroundStyle(.white)
                                        }
                                    }
                                )
                            Text(item.title)
                                .font(.system(size: 10))
                                .foregroundStyle(FitFlowColors.primaryText)
                        }
                    }
                    .buttonStyle(.plain)
                    .frame(width: 60)
                }
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 10)
        }
    }

    private var championsBanner: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("❮ SEASON")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.white.opacity(0.6))
                Text("FITCHAMPIONS")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.white)
            }
            Spacer()
            NavigationLink {
                ChampionsSeasonScreen()
            } label: {
                Circle()
                    .fill(.white.opacity(0.15))
                    .frame(width: 44, height: 44)
                    .overlay(
                        Image(systemName: "soccerball")
                            .foregroundStyle(.white)
                    )
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12)
        .frame(height: 52)
        .background(FitFlowColors.primaryBlue)
    }

    private var filterRow: some View {
        HStack(spacing: 8) {
            NavigationLink {
                LivePlanScreen()
            } label: {
                Text("● LIVE")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(FitFlowColors.primaryBlue)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            .buttonStyle(.plain)

            NavigationLink {
                LivePlanScreen()
            } label: {
                Text("PLAN")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(FitFlowColors.primaryText)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(FitFlowColors.cardSurface)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            .buttonStyle(.plain)

            Spacer()

            Button("★") {
                showOnlyFavorites.toggle()
            }
            .font(.system(size: 18, weight: .semibold))
            .foregroundStyle(showOnlyFavorites ? FitFlowColors.accentGreen : FitFlowColors.hintText)
            Button {
                showSearch = true
            } label: {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(FitFlowColors.primaryBlue)
            }
            Button {
                showCreateEvent = true
            } label: {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(FitFlowColors.accentGreen)
            }
        }
        .padding(.horizontal, 12)
        .frame(height: 44)
        .background(.white)
    }

    private var filteredEvents: [EventCardModel] {
        let live = store.events.filter(\.isLive)
        if showOnlyFavorites {
            return live.filter { store.favoriteEventIDs.contains($0.id) }
        }
        return live
    }
}

private struct SportCategoryScreen: View {
    @EnvironmentObject private var store: FitFlowStore
    let category: CategoryItem

    var body: some View {
        List {
            if category.title == "Goals" {
                Section("Weekly targets") {
                    Stepper("Workouts / week: \(store.workoutTargetPerWeek)", value: $store.workoutTargetPerWeek, in: 1...14)
                    Stepper("Calories / day: \(store.caloriesTargetPerDay)", value: $store.caloriesTargetPerDay, in: 1200...6000, step: 50)
                }
            } else {
                Section("Programs") {
                    ForEach(plansForCategory) { plan in
                        NavigationLink {
                            WorkoutDetailScreen(planId: plan.id, showAddToCoupon: true)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(plan.name).font(.system(size: 16, weight: .semibold))
                                Text(programSubtitle(plan))
                                    .font(.system(size: 12))
                                    .foregroundStyle(FitFlowColors.secondaryText)
                            }
                        }
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(FitFlowColors.appBackground.ignoresSafeArea())
        .navigationTitle(category.title)
    }

    private var plansForCategory: [WorkoutPlan] {
        guard let tag = workoutCategoryTag else { return [] }
        return store.plans.filter { $0.category == tag }
    }

    private func programSubtitle(_ plan: WorkoutPlan) -> String {
        var parts = ["\(plan.duration)", "\(plan.calories)", "\(plan.level)"]
        if !plan.exercises.isEmpty {
            parts.append("\(plan.exercises.count) exercises")
        }
        return parts.joined(separator: " • ")
    }

    private var workoutCategoryTag: String? {
        switch category.title {
        case "Run", "Bike": return "Cardio"
        case "Yoga", "Swim": return "Recovery"
        case "Strength": return "Strength"
        default: return nil
        }
    }
}

private struct SearchScreen: View {
    @Environment(\.dismiss) private var dismiss
    let events: [EventCardModel]
    let plans: [WorkoutPlan]
    var onPickEvent: (EventCardModel) -> Void

    @State private var query = ""

    var body: some View {
        NavigationStack {
            List {
                if !filteredEvents.isEmpty {
                    Section("Events") {
                        ForEach(filteredEvents) { e in
                            Button {
                                onPickEvent(e)
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(e.league).font(.system(size: 15, weight: .semibold))
                                    Text(e.statusText).font(.system(size: 12)).foregroundStyle(FitFlowColors.secondaryText)
                                }
                            }
                        }
                    }
                }
                if !filteredPlans.isEmpty {
                    Section("Workouts") {
                        ForEach(filteredPlans) { p in
                            NavigationLink {
                                WorkoutDetailScreen(planId: p.id, showAddToCoupon: true)
                            } label: {
                                Text(p.name)
                            }
                        }
                    }
                }
                if query.count >= 2 && filteredEvents.isEmpty && filteredPlans.isEmpty {
                    Text("No results.")
                        .foregroundStyle(FitFlowColors.secondaryText)
                }
            }
            .scrollContentBackground(.hidden)
            .background(FitFlowColors.appBackground.ignoresSafeArea())
            .searchable(text: $query, prompt: "Events and workouts")
            .navigationTitle("Search")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private var q: String { query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }

    private var filteredEvents: [EventCardModel] {
        guard q.count >= 2 else { return [] }
        return events.filter {
            $0.league.lowercased().contains(q) || $0.statusText.lowercased().contains(q)
        }
    }

    private var filteredPlans: [WorkoutPlan] {
        guard q.count >= 2 else { return [] }
        return plans.filter { p in
            p.name.lowercased().contains(q)
                || p.category.lowercased().contains(q)
                || p.focus.lowercased().contains(q)
                || p.equipment.lowercased().contains(q)
                || p.notes.lowercased().contains(q)
                || p.exercises.contains {
                    $0.name.lowercased().contains(q) || $0.notes.lowercased().contains(q)
                }
        }
    }
}
