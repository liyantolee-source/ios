import SwiftUI

struct ContentView: View {
    
    @EnvironmentObject var apiservices : ApiServices
    
    @State private var selectedCompany = ""
    @State private var CompanyValue = ""
    @State private var nik = ""
    @State private var currentTime = Date()
    
    // Timer berdetak setiap 1 detik di main thread
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    let timerSlide = Timer.publish(every: 3, on: .main, in: .common).autoconnect()
    let tzAbbreviation = TimeZone.current.abbreviation() ?? ""
     
    
    
    
    let imageurl = "https://sso.transentertainment.com/assets/upload/slides/"
    
    @State private var currentIndex = 0
    
    
    var body: some View {
        ZStack {
            Color(.systemGray6).ignoresSafeArea()
            
            VStack(spacing: 0) {
                
                
                ZStack(alignment: .bottomLeading) {
                    //                    CarouselView()
                    VStack {
                        
                        TabView(selection: $currentIndex) {
                            ForEach(0..<self.apiservices.dataImage.count, id: \.self) { index in
                                AsyncImage(url: URL(string: imageurl + self.apiservices.dataImage[index].value)) { image in
                                    image
                                        .resizable()
                                        .scaledToFill()
                                } placeholder: {
                                    ProgressView() // Lebih baik pakai ProgressView daripada sekadar warna
                                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                                }
                                .tag(index)
                            }
                        }
                        .frame(height: 200)
                        .tabViewStyle(.page(indexDisplayMode: .always))
                        .onReceive(timerSlide) { _ in
                            let count = self.apiservices.dataImage.count
                            // Pastikan count > 0 agar tidak terjadi division by zero
                            if count > 0 {
                                withAnimation(.easeInOut) {
                                    currentIndex = (currentIndex + 1) % count
                                }
                            }
                        }
                    }.task {
                        await apiservices.listCompany(apiname: "company/slider")
                    }
                    
                    VStack(alignment: .leading) {
                        Text(currentTime.formatted(date: .omitted, time: .standard) + " " + self.getTimeOffset())
                            .onReceive(timer) { input in
                                // Update state saat timer berdetak
                                currentTime = input
                            }
                            .foregroundColor(.white)
                        
                        Text(self.getFormattedDate())
                            .font(.headline)
                            .foregroundColor(.white)
                    }
                    .padding()
                    .background(Color.black.opacity(0.5))
                }
                VStack{
                    if (self.apiservices.isDebugON == true){
                        Text(self.apiservices.debugstr).foregroundColor(.red)
                            .font(.caption)
                    }
                }.padding()
                
                ScrollView{
                    if(self.apiservices.isLoggedIn == false) {
                        return AnyView(LoginView())
                    } else {
                        return AnyView(AbsensiView())
                    }
                     
                }
                .alert("Warning", isPresented: $apiservices.showAlert) {
                            Button("Oke", role: .cancel) {}
                             
                        } message: {
                            Text(self.apiservices.messageAlert).font(.title).bold()
                        }

                Spacer()
            }.padding(.bottom, 50)
            
            // FAB
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Button(action: {
                        if self.apiservices.isLoggedIn == false {
                            self.apiservices.listCompany(apiname: "company/slider")
                            self.apiservices.listCompany(apiname: "company/show")
                        } else {
                            self.apiservices.isLoggedIn = false
                            self.apiservices.isError = false
                            self.apiservices.isLoading = false
                        }
                        // Tambahkan aksi kamu di sini
                    }) {
                        if self.apiservices.isLoggedIn == false {
                            Image(systemName: "arrow.clockwise")
                                .font(.title.bold())
                                .foregroundColor(.white)
                                .frame(width: 60, height: 60)
                                .background(Color.red) // Ganti warna sesuai tema
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
                        } else {
                            Image(systemName: "arrow.backward")
                                .font(.title.bold())
                                .foregroundColor(.white)
                                .frame(width: 60, height: 60)
                                .background(Color.red) // Ganti warna sesuai tema
                                .clipShape(Circle())
                                .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
                        }
                        
                    }
                    .padding(.trailing, 20)
                    .padding(.bottom, 20)
                    .padding(.top, 20)
                }
            }
            
        }
        .preferredColorScheme(.light)
    }
    func getTimeOffset() -> String {
        let formatter = DateFormatter()
        
        // Set locale ke Indonesia agar nama hari dan bulan dalam Bahasa Indonesia
        formatter.locale = Locale(identifier: "id_ID")
        
        // Format: EEEE (Hari), dd (Tgl), MMMM (Bulan), yyyy (Tahun), HH:mm:ss (Jam)
        formatter.dateFormat = "zzz"
        
        return formatter.string(from: Date())
    }
    func getFormattedDate() -> String {
        let formatter = DateFormatter()
        
        // Set locale ke Indonesia agar nama hari dan bulan dalam Bahasa Indonesia
        formatter.locale = Locale(identifier: "id_ID")
        
        // Format: EEEE (Hari), dd (Tgl), MMMM (Bulan), yyyy (Tahun), HH:mm:ss (Jam)
        formatter.dateFormat = "EEEE, dd MMMM yyyy"
        
        return formatter.string(from: Date())
    }
    
}

struct LoginView : View {
    @EnvironmentObject var apiservices : ApiServices
    
    @State private var selectedCompany = ""
    @State private var CompanyValue = ""
    @State private var nik = ""
    
    @State private var inputText: String = ""
    @AppStorage("input_history") private var savedHistory: String = ""
    @FocusState private var isFocused: Bool
    
    // Ubah string AppStorage menjadi Array
    var historyArray: [String] {
        savedHistory.split(separator: "||").map(String.init)
    }
    
    // Filter history berdasarkan apa yang sedang diketik
    var filteredHistory: [String] {
        if nik.isEmpty {
            return historyArray // Tampilkan semua jika kosong (optional)
        } else {
            return historyArray.filter {
                $0.lowercased().contains(nik.lowercased()) && $0 != nik
            }
        }
    }
    
    var body: some View {
        VStack(spacing: 20) {
            
             
            VStack(alignment: .leading) {
                Label("Company*", systemImage: "building.2")
                
                Menu {
                    // 1. Loop melalui dataCompany menggunakan name sebagai ID unik
                    ForEach(self.apiservices.dataCompany, id: \.name) { item in
                        Button {
                            // Update state saat user memilih company
                            CompanyValue = item.value
                            selectedCompany = item.name
                            self.apiservices.companyId = item.value
                            print(CompanyValue)
                        } label: {
                            Text(item.name)
                        }
                    }
                } label: {
                    HStack {
                        // 2. Tampilkan 'selectedCompany' yang sudah diisi saat Button diklik
                        Text(selectedCompany.isEmpty ? "Search Company" : selectedCompany)
                            .foregroundColor(selectedCompany.isEmpty ? .gray : .black) // Warna berubah jika sudah dipilih
                        
                        Spacer()
                        
                        Image(systemName: "chevron.down")
                            .foregroundColor(.gray)
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                    )
                }
            }.task {
                await apiservices.listCompany(apiname: "company/show")
            }
            
            
            VStack(alignment: .leading) {
                Label("NIK", systemImage: "person")
                
                TextField("Masukkan NIK Anda", text: $nik)
                    .padding()
                    .background(Color.white)
                    .foregroundColor(.black)
                    .cornerRadius(10)
                    .focused($isFocused)
                    .textInputAutocapitalization(.never)
                        .keyboardType(.asciiCapable) // Opsional: Memastikan keyboard standar
                        .autocorrectionDisabled(true)
                        .autocapitalization(.allCharacters)
                if isFocused && !filteredHistory.isEmpty {
                    VStack(alignment: .leading, spacing: 0) {
                        ScrollView {
                            ForEach(filteredHistory, id: \.self) { item in
                                Button(action: {
                                    nik = item // Isi textfield dengan saran
                                    isFocused = false // Tutup saran
                                }) {
                                    HStack {
                                        Image(systemName: "clock.arrow.circlepath")
                                            .foregroundColor(.gray)
                                        Text(item)
                                            .foregroundColor(.primary)
                                        Spacer()
                                        Button(action:{deleteSingleHistory(item) }){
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
            }
            
            
            
            if apiservices.isLoading {
                ProgressView()
            }
            
            if apiservices.isError == true {
                Text(apiservices.responseMessage)
                    .foregroundColor(.red)
                    .font(.footnote)
            }
            
            Button {
                if (self.nik.isEmpty || self.CompanyValue.isEmpty){
                    self.apiservices.isError = true
                    self.apiservices.responseMessage = "Company dan NIK tidak boleh kosong"
                    
                    self.apiservices.showAlert = true
                    self.apiservices.messageAlert = "Company dan NIK tidak boleh kosong"
                    
                
                } else {
                    self.apiservices.formType = "ABSEN"
                    proses()
                    
                }
                
                
            } label: {
                Text("ABSEN")
                    .bold()
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        LinearGradient(colors: [.blue, .purple],
                                       startPoint: .leading,
                                       endPoint: .trailing)
                    )
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
            
            Button {
                if (self.nik.isEmpty || self.CompanyValue.isEmpty){
                    self.apiservices.isError = true
                    self.apiservices.responseMessage = "Company dan NIK tidak boleh kosong"
                    self.apiservices.showAlert = true
                    self.apiservices.messageAlert = "Company dan NIK tidak boleh kosong"
                } else {
                    self.apiservices.formType = "CUTI"
                    proses()
                    
                }
            } label: {
                Text("CUTI / PENGGANTI HARI")
                    .bold()
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
            
            Button {
                if (self.nik.isEmpty || self.CompanyValue.isEmpty){
                    self.apiservices.isError = true
                    self.apiservices.responseMessage = "Company dan NIK tidak boleh kosong"
                    self.apiservices.showAlert = true
                    self.apiservices.messageAlert = "Company dan NIK tidak boleh kosong"
                } else if (self.nik == "Debug On" || self.nik == "debug on") {
                    self.apiservices.isDebugON = true
                    self.apiservices.url_api = self.apiservices.url_api_dev
                    self.apiservices.imageurlabsen = self.apiservices.imageurl_dev
                    self.apiservices.debugstr = "DEBUG ON : \(self.apiservices.url_api)"
                    self.apiservices.showAlert = true
                    self.apiservices.messageAlert = "DEBUG ON : \(self.apiservices.url_api)"
                    self.nik = ""
                } else if (self.nik == "Debug Off" || self.nik == "debug off") {
                    self.apiservices.isDebugON = false
                    self.apiservices.url_api = self.apiservices.url_api_prod
                    self.apiservices.imageurlabsen = self.apiservices.imageurl_prod
                    self.apiservices.debugstr = ""
                    self.apiservices.showAlert = true
                    self.apiservices.messageAlert = "DEBUG OFF : \(self.apiservices.url_api)"
                    self.nik = ""
                } else {
                    self.apiservices.formType = "SAKIT"
                    proses()
                    
                }
            } label: {
                Text("SAKIT / IZIN")
                    .bold()
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.orange)
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }
            
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "info.circle.fill")
                    .foregroundColor(.white)
                Text("Petunjuk : Pilih Company dan masukkan NIK untuk melanjutkan proses absensi")
                    .font(.footnote)
                    .foregroundColor(.white)
                    .lineSpacing(4)
            }
            .padding()
            .frame(height: 70)
            
            .background(Color.cyan)
            .cornerRadius(10)
            
            
            VStack(spacing: 5) {
                Text("Version : \(self.apiservices.apkversion)")
                Text("(C) 2025 HUMAN CAPITAL TRANS ENTERTAINMENT")
                    .multilineTextAlignment(.center)
            }
            .font(.caption)
            .foregroundColor(.gray)
            .frame(maxWidth: .infinity)
            .padding(.top, 30)
        }
        .padding()
    }
    
    func proses(){
        if (self.nik.isEmpty || self.CompanyValue.isEmpty){
            self.apiservices.isError = true
            self.apiservices.responseMessage = "Silahkan cek kembali NIK dan Company Anda"
        } else {
            
            self.apiservices.isError = false
            self.apiservices.isLoading = true
            self.apiservices.employeeId = self.nik
            apiservices.getAPIKey()
            saveToHistory(nik)
             
            
        }
    }
    func saveToHistory(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        
        var current = historyArray
        // Hapus jika sudah ada (agar bisa dipindah ke paling atas)
        if let index = current.firstIndex(of: trimmed) {
            current.remove(at: index)
        }
        
        current.insert(trimmed, at: 0) // Tambahkan ke daftar terbaru
        
        // Simpan maksimal 5 history saja
        savedHistory = current.prefix(10).joined(separator: "||")
        nik = "" // Reset field setelah simpan
    }
    
    func deleteSingleHistory(_ item: String) {
        var current = historyArray
        // Hapus item yang dipilih dari array
        current.removeAll { $0 == item }
        // Simpan kembali ke AppStorage
        savedHistory = current.joined(separator: "||")
    }
    
    
}
#Preview {
    ContentView().environmentObject(ApiServices())
}
