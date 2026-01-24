//
//  simpleweatherApp.swift
//  simpleweather
//
//  Created by Nguyen Hoang Nam on 10/1/26.
//

import SwiftUI

@main
struct simpleweatherApp: App {
    @StateObject private var store = WeatherStore()

    var body: some Scene {
        WindowGroup {
            ContentView(store: store)
        }

        MenuBarExtra(store.menuBarTitle, systemImage: store.menuBarSymbolName) {
            MenuBarPopoverView(store: store)
        }
    }
}


