import SwiftUI

struct LoginView : View {
    @EnvironmentObject var apiservices : ApiServices
    
    @State private var selectedCompany = ""
    @State private var CompanyValue = ""
    @State private var nik = ""
    @State private var pwd = ""
    @State private var showPassword = false
    @State private var password = ""
    
    
    @State private var inputText: String = ""
    @AppStorage("input_history") private var savedHistory: String = ""
    @FocusState private var isFocused: Bool
    
    @State private var selectedTab: String = "HOME"
    @State private var showLogoutAlert: Bool = false
    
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
        VStack {

        
            ZStack(alignment: .bottom) {

                Color(red: 20/255,
                      green: 35/255,
                      blue: 130/255)
                    .frame(height: 300)

                VStack(spacing: 18) {

                   

                    Image("logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 120)

                    // Banner
                    ZStack {

                        LinearGradient(
                            colors: [
                                Color(red: 120/255, green: 0, blue: 120/255),
                                Color(red: 180/255, green: 60/255, blue: 140/255)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )

                        HStack {

                            VStack(alignment: .leading, spacing: 6) {

                                Spacer()

                                Text("Selamat Datang Kembali!")
                                    .font(.headline)
                                    .foregroundColor(.white)

                                Text("Kelola kehadiran dan cuti dalam satu aplikasi")
                                    .font(.caption2)
                                    .foregroundColor(.white.opacity(0.9))

                            }

                            Spacer()

                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 70))
                                .foregroundColor(.white.opacity(0.18))

                        }
                        .padding()

                    }
                    .frame(height: 110)
                    .clipShape(RoundedRectangle(cornerRadius: 20))

                    HStack(spacing: 6) {

                        Capsule()
                            .fill(.orange)
                            .frame(width: 20,height:6)

                        Circle()
                            .fill(.white.opacity(0.5))
                            .frame(width:6,height:6)

                        Circle()
                            .fill(.white.opacity(0.5))
                            .frame(width:6,height:6)

                    }

                    Spacer()

                }
                .padding(.horizontal,24)

            }
            .frame(height:300)
            Spacer()

            VStack(alignment:.leading,spacing:18){

                HStack{

                    Image(systemName:"person.fill")
                        .foregroundColor(.orange)

                    Text("Masuk ke Akun Anda")
                        .font(.headline)
                        .foregroundColor(Color(red:20/255,
                                               green:35/255,
                                               blue:130/255))

                }

                VStack(alignment:.leading){

                    Text("Username")
                        .font(.caption)
                        .bold()

                    HStack{

                        Image(systemName:"person.fill")
                            .foregroundColor(.gray)

                        TextField("Username",
                                  text:$nik)

                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius:14))

                }

                VStack(alignment: .leading) {

                    Text("Password")
                        .font(.caption)
                        .bold()

                    HStack {

                        Image(systemName: "lock.fill")
                            .foregroundColor(.gray)

                        if showPassword {

                            TextField("Password", text: $password)

                        } else {

                            SecureField("Password", text: $password)

                        }

                        Spacer()

                        Button {

                            showPassword.toggle()

                        } label: {

                            Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                                .foregroundColor(.gray)

                        }

                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                
                if apiservices.isLoading {
                    ProgressView()
                }

                Button {
                    
                    self.nik="01.290517-157"
                    self.password="08051992"
                    //self.nik="01.250215-122"
                    //self.CompanyValue="transsnow"
                  //  apiservices.isLoggedIn=true
                  //  apiservices.isLoggedIn=true
                    

                    
                    
                    if (self.nik.isEmpty || self.password.isEmpty){
                        self.apiservices.isError = true
                        self.apiservices.responseMessage = "Company dan NIK tidak boleh kosong"
                        self.apiservices.showAlert = true
                        self.apiservices.messageAlert = "Company dan NIK tidak boleh kosong"

//                    }   else if (self.nik == "Debug On" || self.nik == "debug on") {
//                        self.apiservices.isDebugON = true
//                        self.apiservices.url_api = self.apiservices.url_api_dev
//                        self.apiservices.imageurlabsen = self.apiservices.imageurl_dev
//                        self.apiservices.debugstr = "DEBUG ON : \(self.apiservices.url_api)"
//                        self.apiservices.showAlert = true
//                        self.apiservices.messageAlert = "DEBUG ON : \(self.apiservices.url_api)"
//                        self.nik = ""
//                    } else if (self.nik == "Debug Off" || self.nik == "debug off") {
//                        self.apiservices.isDebugON = false
//                        self.apiservices.url_api = self.apiservices.url_api_prod
//                        self.apiservices.imageurlabsen = self.apiservices.imageurl_prod
//                        self.apiservices.debugstr = ""
//                        self.apiservices.showAlert = true
//                        self.apiservices.messageAlert = "DEBUG OFF : \(self.apiservices.url_api)"
//                        self.nik = ""
                    }else {
                        self.apiservices.isDebugON = true
                        self.apiservices.url_api = self.apiservices.url_api_dev
                        self.apiservices.imageurlabsen = self.apiservices.imageurl_dev
                        self.apiservices.debugstr = "DEBUG ON : \(self.apiservices.url_api)"
//                        self.apiservices.showAlert = true
//                        self.apiservices.messageAlert = "DEBUG ON : \(self.apiservices.url_api)"


                        
                       
                        self.apiservices.formType = "ABSEN"
                        self.apiservices.nik = self.nik
//                        self.apiservices.companyId = self.CompanyValue
                        apiservices.password=self.password

                        proses()
                        
//                        print("setelah proces")
                        
//                        print(apiservices.isLoggedIn)

                    }

                } label: {

                    HStack{

                        Spacer()

                        Image(systemName:"checkmark.circle.fill")

                        Text("Login")
                            .bold()

                        Spacer()

                    }
                    .foregroundColor(.white)
                    .frame(height:50)
                    .background(Color.orange)
                    .clipShape(RoundedRectangle(cornerRadius:14))

                }

                Button("Lupa Password?"){

                }
                .frame(maxWidth:.infinity)
                .foregroundColor(.blue)

            }
            .padding(22)
            .background(.white)
            .clipShape(RoundedRectangle(cornerRadius:22))
            .shadow(color:.black.opacity(0.15),radius:12)
            .padding(.horizontal,24)
            .offset(y:-15)

            Spacer()

        }
    }
    
    func proses(){
        
//        print(nik)
        if (self.nik.isEmpty || self.password.isEmpty){
            self.apiservices.isError = true
            self.apiservices.responseMessage = "Silahkan cek kembali NIK dan Company Anda"
            
            
        } else {
            
            
           
            self.apiservices.isError = false
            self.apiservices.isLoading = true
            self.apiservices.employeeId = self.nik
            apiservices.getAPIKey()
            
            
            
//            self.apiservices.getLoginv1 { valid in
//                print("===== Callback getLoginv1 =====")
//                print("valid:", valid)
//                print("companyId:", self.apiservices.companyId)
//                print("apiKey:", self.apiservices.apiKey)
//                self.apiservices.getTokenv1 { success in
//
//                self.apiservices.getEmployee()
//
//                   }
//            }
            
            
            
           //  saveToHistory(nik)

             
            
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
       // nik = "" // Reset field setelah simpan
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
    LoginView()
        .environmentObject(ApiServices())
}

