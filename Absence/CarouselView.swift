import SwiftUI

struct CarouselView: View {
   
    let images = [
        "https://ssodev.transentertainment.com/assets/upload/slides/banner1.jpg",
        "https://ssodev.transentertainment.com/assets/upload/slides/banner2.jpg",
        "https://ssodev.transentertainment.com/assets/upload/slides/banner3.jpg"
    ]
   
    @State private var currentIndex = 0
    
    
    let timer = Timer.publish(every: 3, on: .main, in: .common).autoconnect()

   
    var body: some View {
            VStack {
                TabView(selection: $currentIndex) {
                    ForEach(0..<images.count, id: \.self) { index in
                        AsyncImage(url: URL(string: images[index])) { image in
                            image
                                .resizable()
                                .scaledToFill()
                        } placeholder: {
                            Color.gray.opacity(0.3)
                        }
                        .tag(index) // Sangat penting agar TabView tahu index-nya
                    }
                }
                .frame(height: 200)
                .tabViewStyle(.page(indexDisplayMode: .always)) 
                // 4. Logika pindah halaman otomatis
                .onReceive(timer) { _ in
                    withAnimation(.default) {
                        currentIndex = (currentIndex + 1) % images.count
                    }
                }
            }
        }
}
