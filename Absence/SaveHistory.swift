import SwiftUI

struct HistorySuggestionView: View {
    @State private var inputText: String = ""
    @AppStorage("input_history") private var savedHistory: String = ""
    @FocusState private var isFocused: Bool
    
     
    var historyArray: [String] {
        savedHistory.split(separator: "||").map(String.init)
    }
    
     
    var filteredHistory: [String] {
        if inputText.isEmpty {
            return historyArray
        } else {
            return historyArray.filter {
                $0.lowercased().contains(inputText.lowercased()) && $0 != inputText
            }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
             
            TextField("Ketik sesuatu...", text: $inputText)
                .textFieldStyle(.roundedBorder)
                .focused($isFocused)
                .onSubmit {
//                    saveToHistory(inputText)
                }
            
             
            if isFocused && !filteredHistory.isEmpty {
                VStack(alignment: .leading, spacing: 0) {
                    ScrollView {
                        ForEach(filteredHistory, id: \.self) { item in
                            Button(action: {
                                inputText = item // Isi textfield dengan saran
                                isFocused = false // Tutup saran
                            }) {
                                HStack {
                                    Image(systemName: "clock.arrow.circlepath")
                                        .foregroundColor(.gray)
                                    Text(item)
                                        .foregroundColor(.primary)
                                    Spacer()
                                    Button(action:{savedHistory = "" }){
                                        Image(systemName: "trash").foregroundColor(.red)
                                    }
                                    
                                }
                                .padding()
                            }
                            Divider()
                             
                        }
                    }
                    .frame(maxHeight: 200) // Batasi tinggi pop-up
                    .background(Color(.systemBackground))
                    .cornerRadius(8)
                    .shadow(radius: 4)
                }
                .transition(.opacity)
                .zIndex(1) // Pastikan muncul di atas elemen lain
            }
            Button(action: {}){
                Text("TEST")
            }
            Spacer()
        }
        .padding()
    }

     
    func saveToHistory2(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        
        var current = historyArray
         
        if let index = current.firstIndex(of: trimmed) {
            current.remove(at: index)
        }
        
        current.insert(trimmed, at: 0)
        
         
        savedHistory = current.prefix(10).joined(separator: "||")
        inputText = "" // Reset field setelah simpan
    }
}
