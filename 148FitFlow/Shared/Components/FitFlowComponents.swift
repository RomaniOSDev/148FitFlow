import SwiftUI

struct SectionHeaderView: View {
    let title: String
    let count: String
    let trailing: String
    let showsGreenDot: Bool

    var body: some View {
        HStack {
            HStack(spacing: 6) {
                if showsGreenDot {
                    Circle()
                        .fill(FitFlowColors.accentGreen)
                        .frame(width: 8, height: 8)
                }
                Text(title)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(FitFlowColors.primaryText)
                Text(count)
                    .font(.system(size: 13))
                    .foregroundStyle(FitFlowColors.secondaryText)
            }
            Spacer()
            Text(trailing)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(FitFlowColors.primaryBlue)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(FitFlowColors.appBackground)
    }
}

struct OddsButtonView: View {
    let item: OddsItem
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 3) {
            Text(item.title)
                .font(.system(size: 10))
                .foregroundStyle(FitFlowColors.hintText)
            Text(item.value)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(FitFlowColors.primaryText)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(isSelected ? FitFlowColors.primaryBlue.opacity(0.14) : FitFlowColors.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct EventCardView: View {
    let model: EventCardModel
    var selectedOddID: UUID?
    var onCardTap: (() -> Void)?
    var onPlayTap: (() -> Void)?
    var onMenuTap: (() -> Void)?
    var onOddTap: ((OddsItem) -> Void)?

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Circle()
                    .fill(FitFlowColors.primaryBlue)
                    .frame(width: 22, height: 22)
                    .overlay(
                        Image(systemName: model.sportIcon)
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(.white)
                    )

                Text(model.statusText)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Color(hex: "#4A4A4A"))
                Spacer()
                if model.isLive {
                    Button {
                        onPlayTap?()
                    } label: {
                        Circle()
                            .fill(FitFlowColors.accentGreen)
                            .frame(width: 30, height: 30)
                            .overlay(
                                Image(systemName: "play.fill")
                                    .font(.system(size: 12))
                                    .foregroundStyle(.white)
                            )
                    }
                    .buttonStyle(.plain)
                }
                Button {
                    onMenuTap?()
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color(hex: "#B0B8C4"))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(FitFlowColors.cardHeader)

            Divider().overlay(Color(hex: "#E8ECF0"))

            VStack(alignment: .leading, spacing: 10) {
                Text(model.league)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(FitFlowColors.primaryBlue)

                ForEach(model.participants) { participant in
                    HStack(spacing: 8) {
                        Circle()
                            .fill(participant.avatarColor)
                            .frame(width: 24, height: 24)
                        Text(participant.name)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(FitFlowColors.primaryText)
                        Spacer()
                        if let score = participant.score {
                            Text(score)
                                .font(.system(size: 17, weight: .bold))
                                .foregroundStyle(FitFlowColors.primaryText)
                        }
                    }
                }

                Text(model.stage)
                    .font(.system(size: 12))
                    .foregroundStyle(FitFlowColors.hintText)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)

            HStack(spacing: 5) {
                ForEach(model.odds) { item in
                    Button {
                        onOddTap?(item)
                    } label: {
                        OddsButtonView(item: item, isSelected: selectedOddID == item.id)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 10)
        }
        .background(FitFlowColors.cardWhite)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(FitFlowColors.cardBorder, lineWidth: 0.5)
        )
        .padding(.horizontal, 10)
        .onTapGesture {
            onCardTap?()
        }
    }
}

enum RootTab: CaseIterable {
    case sport
    case workouts
    case coupon
    case menu

    var title: String {
        switch self {
        case .sport: return "Sport"
        case .workouts: return "Workouts"
        case .coupon: return "Coupon"
        case .menu: return "Menu"
        }
    }

    var icon: String {
        switch self {
        case .sport: return "house.fill"
        case .workouts: return "dumbbell.fill"
        case .coupon: return "doc.text.fill"
        case .menu: return "line.3.horizontal"
        }
    }
}

struct AppTabBar: View {
    @Binding var selectedTab: RootTab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(RootTab.allCases, id: \.self) { tab in
                Button {
                    selectedTab = tab
                } label: {
                    VStack(spacing: 6) {
                        if tab == .coupon && selectedTab == .coupon {
                            Circle()
                                .fill(FitFlowColors.primaryBlue)
                                .frame(width: 34, height: 34)
                                .overlay(
                                    Image(systemName: tab.icon)
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundStyle(.white)
                                )
                        } else {
                            Image(systemName: tab.icon)
                                .font(.system(size: 16))
                                .foregroundStyle(
                                    selectedTab == tab
                                    ? FitFlowColors.primaryBlue
                                    : FitFlowColors.hintText
                                )
                        }

                        Text(tab.title)
                            .font(.system(size: 10))
                            .foregroundStyle(
                                selectedTab == tab
                                ? FitFlowColors.primaryBlue
                                : FitFlowColors.hintText
                            )
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.top, 8)
        .padding(.bottom, 6)
        .background(FitFlowColors.cardWhite)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color(hex: "#DDE2EA"))
                .frame(height: 0.5)
        }
        .shadow(color: .black.opacity(0.03), radius: 2, y: -1)
    }
}
