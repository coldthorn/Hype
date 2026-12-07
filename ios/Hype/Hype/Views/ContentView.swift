//
//  ContentView.swift
//  Hype
//
//  Created by Cato Mayberry on 12/6/26.
//


import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            FeedView()
                .tabItem { Label("Feed", systemImage: "house") }

            Text("Map coming soon")
                .tabItem { Label("Map", systemImage: "map") }

            MyEventsView()
                .tabItem { Label("My Events", systemImage: "calendar") }

            ProfileView()
                .tabItem { Label("Profile", systemImage: "person") }
        }
    }
}

#Preview {
    ContentView()
}
