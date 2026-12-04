//
//  ContentView.swift
//  Hype
//
//  Created by Cato Mayberry on 12/4/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            FeedView()
                .tabItem {
                    Label("Feed", systemImage: "house")
                }
            
            Text("Map coming soon")
                .tabItem {
                    Label("Map", systemImage: "map")
                }
            
            Text("My Events coming soon")
                .tabItem {
                    Label("My Events", systemImage: "calendar")
                }
            
            Text("Profile coming soon")
                .tabItem {
                    Label("Profile", systemImage: "person")
                }
        }
    }
}

#Preview {
    ContentView()
}
