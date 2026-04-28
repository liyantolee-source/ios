//
//  AbsenceApp.swift
//  Absence
//
//  Created by user on 15/04/26.
//

import SwiftUI

@main
struct AbsenceApp: App {
    @StateObject private var apiservices = ApiServices()
    var body: some Scene {
        WindowGroup {
            ContentView().environmentObject(apiservices)
        }
    }
}
