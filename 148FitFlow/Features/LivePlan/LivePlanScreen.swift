import SwiftUI

struct LivePlanScreen: View {
    @EnvironmentObject private var store: FitFlowStore

    @State private var detailEvent: EventCardModel?
    @State private var showDetail = false
    @State private var streamEvent: EventCardModel?
    @State private var menuEvent: EventCardModel?
    @State private var showMenuDialog = false
    @State private var showCreateEvent = false

    private var liveEvents: [EventCardModel] {
        store.events.filter(\.isLive)
    }

    private var plannedEvents: [EventCardModel] {
        store.events.filter { !$0.isLive }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 8) {
                ForEach(liveEvents) { event in
                    EventCardView(
                        model: event,
                        selectedOddID: store.selectedOdd(forEvent: event.id),
                        onCardTap: {
                            detailEvent = event
                            showDetail = true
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

                NavigationLink {
                    RecommendedLiveListScreen()
                } label: {
                    HStack {
                        Text("Recommended Live")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(FitFlowColors.primaryBlue)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundStyle(FitFlowColors.hintText)
                    }
                }
                .buttonStyle(.plain)
                .padding(14)
                .background(FitFlowColors.cardWhite)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(FitFlowColors.cardBorder, lineWidth: 0.5)
                )
                .padding(.horizontal, 10)
                .padding(.top, 2)

                SectionHeaderView(
                    title: "LINE",
                    count: "(\(plannedEvents.count))",
                    trailing: "MORE LINE »",
                    showsGreenDot: false
                )
                ForEach(plannedEvents) { plannedEvent in
                    EventCardView(
                        model: plannedEvent,
                        selectedOddID: store.selectedOdd(forEvent: plannedEvent.id),
                        onCardTap: {
                            detailEvent = plannedEvent
                            showDetail = true
                        },
                        onMenuTap: {
                            menuEvent = plannedEvent
                            showMenuDialog = true
                        },
                        onOddTap: { odd in
                            store.selectOdd(eventID: plannedEvent.id, oddID: odd.id)
                        }
                    )
                }
                .padding(.bottom, 10)
            }
            .padding(.top, 2)
        }
        .background(FitFlowColors.appBackground.ignoresSafeArea())
        .navigationTitle("Live / Plan")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showCreateEvent = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .symbolRenderingMode(.hierarchical)
                }
            }
        }
        .sheet(isPresented: $showCreateEvent) {
            NavigationStack {
                EventEditorScreen()
                    .environmentObject(store)
            }
        }
        .navigationDestination(isPresented: $showDetail) {
            if let detailEvent {
                LiveEventDetailScreen(event: detailEvent)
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
}
