//
//  ContentView.swift
//  148FitFlow
//
//  Created by Roman on 5/6/26.
//

import SwiftUI

struct ContentView: View {
    @State private var selectedTab: RootTab = .sport
    @StateObject private var store = FitFlowStore()

    var body: some View {
        VStack(spacing: 0) {
            Group {
                switch selectedTab {
                case .sport:
                    HomeScreen()
                case .workouts:
                    WorkoutsScreen()
                case .coupon:
                    CouponScreen()
                case .menu:
                    MenuScreen()
                }
            }
            AppTabBar(selectedTab: $selectedTab)
        }
        .environmentObject(store)
        .preferredColorScheme(store.darkThemeEnabled ? .dark : .light)
    }
}

#Preview {
    ContentView()
}
