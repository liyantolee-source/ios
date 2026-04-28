//
//  FloatingView.swift
//  Absence
//
//  Created by user on 18/04/26.
//

import Foundation
import SwiftUI

struct FabWithOverlay: View {
    var body: some View {
        NavigationStack {
            List(0..<30) { i in
                Text("Data Perusahaan \(i)")
            }
            .navigationTitle("Dashboard")
            .overlay(alignment: .bottomTrailing) {
                Button(action: {
                }) {
                    HStack {
                        Image(systemName: "plus")
                        Text("Tambah")  
                    }
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(30)
                    .shadow(radius: 5)
                }
                .padding()
            }
        }
    }
}

#Preview {
    FabWithOverlay()
}
