import SwiftUI
import PhotosUI

struct AbsensiView: View {
    
    @EnvironmentObject var apiservices : ApiServices
    
    @State private var selectedCompany = ""
    @State private var CompanyValue = ""
    @State private var nik = ""
    @State private var currentTime = Date()
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var selectedImageName: String = "Tidak ada file dipilih"
    @State private var startDate = Date()
    @State private var endDate = Date()
    @State private var showStartCalendar = false
    @State private var showEndCalendar = false
    @State private var keterangan = ""
    @State private var selectedItemFile = ""
    @State private var datefrom = ""
    @State private var dateto = ""
    @State private var imageName = ""
    @State private var imageSelected : UIImage?
    @State private var remarkPhoto = ""
    @State private var absenMethod = ""
    
    
    @StateObject var locationManager = LocationManager()
    
    @State private var showCamera = false
    @State private var isSimulatorError = false
    
    
    // Timer berdetak setiap 1 detik di main thread
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    let timerSlide = Timer.publish(every: 3, on: .main, in: .common).autoconnect()
    let tzAbbreviation = TimeZone.current.abbreviation() ?? ""
     
    
    var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd-MM-yyyy"
        return formatter
    }
    
    
    var body: some View {
        
        
        VStack(spacing: 20) {
            // 1. Profile Header Card
            ProfileHeaderView()
            
            if apiservices.isLoading {
                ProgressView()
            }
            
            if apiservices.isError == true {
                Text(apiservices.responseMessage)
                    .foregroundColor(.red)
                    .font(.footnote)
            }
            
            
            
            if(self.apiservices.formType == "ABSEN"){
                //                HStack {
                //                    Button(action: {}) {
                //                        Label("Camera", systemImage: "camera.shutter.button.fill")
                //                            .font(.headline)
                //                            .foregroundColor(.white)
                //                            .padding(.horizontal, 20)
                //                            .padding(.vertical, 10)
                //                            .background(Color.indigo)
                //                            .cornerRadius(8)
                //                    }
                //                    Text("Tidak ada file dipilih")
                //                        .font(.subheadline)
                //                        .foregroundColor(.gray)
                //                    Spacer()
                //                }
                //                .padding(.horizontal)
                
                //Button IN OUT
                HStack(spacing: 20) {
                    // Button IN
                    VStack {
                        Button(action: {
                            if (self.apiservices.timeIN == "--:--:--") {
                                print("Absen masuk")
//                                if (self.selectedItemFile.isEmpty) {
//                                    self.apiservices.isError = true
//                                    self.apiservices.responseMessage = "File belum dipilih"
//                                    self.apiservices.showAlert = true
//                                    self.apiservices.messageAlert = "File belum dipilih"
//                                } else {
                                self.absenMethod = "IN"
                                self.getWatermark()
                                    if UIImagePickerController.isSourceTypeAvailable(.camera) {
                                        showCamera = true
                                        print("showCamera")
                                    } else {
                                        isSimulatorError = true
                                        print("isSimulatorError")
                                    }
                                    
                                    //self.absenceonline_insert(method: "IN")
//                                }
                                
                            }
                        }){
                            Text("IN")
                                .bold()
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(self.apiservices.colorIN)
                                .cornerRadius(10)
                                .foregroundColor(.white)
                            
                        }
                         
                        .alert("Kamera Bermasalah", isPresented: $isSimulatorError) {
                            Button("Oke", role: .cancel) { }
                        } message: {
                            Text("Kamera depan tidak ditemukan. Pastikan Anda menggunakan perangkat iPhone asli.")
                        }
                         
                        .sheet(isPresented: $showCamera) {
                            CameraPicker { data in
                                    if let decodedImage = UIImage(data: data) {
                                        let markedImage = self.drawTextOnImage(image: decodedImage, topText : self.remarkPhoto, bottomText: "Trans Entertainment                Trans Entertainment                Trans Entertainment")
                                        self.imageSelected = markedImage
                                        self.absenceonline_insert(method: self.absenMethod)
                                    }
                                
                                
                            }
                            .ignoresSafeArea()
                        }
                        Text("Masuk").foregroundColor(.blue)
                        Text(self.apiservices.timeIN).bold()
                    }
                    
                    // Button OUT
                    VStack {
                        Button(action: {
                            if (self.apiservices.timeIN == "--:--:--") {
                                self.apiservices.isError = true
                                self.apiservices.responseMessage = "Belum Absen Masuk"
                                self.apiservices.showAlert = true
                                self.apiservices.messageAlert = "Belum Absen Masuk"
                            } else if (self.apiservices.timeOUT == "--:--:--") {
                                print("Absen Keluar")
//                                if (self.selectedItemFile.isEmpty) {
//                                    self.apiservices.isError = true
//                                    self.apiservices.responseMessage = "File belum dipilih"
//                                    self.apiservices.showAlert = true
//                                    self.apiservices.messageAlert = "File belum dipilih"
//                                } else {
//                                    self.absenceonline_insert(method: "OUT")
//                                }
                                self.absenMethod = "OUT"
                                self.getWatermark()
                                if UIImagePickerController.isSourceTypeAvailable(.camera) {
                                    showCamera = true
                                } else {
                                    isSimulatorError = true
                                }
                                
                            } else {
                                
                            }
                        }){
                            Text("OUT")
                                .bold()
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(self.apiservices.colorOUT)
                                .cornerRadius(10)
                        }
                         
                        .alert("Kamera Bermasalah", isPresented: $isSimulatorError) {
                            Button("Oke", role: .cancel) { }
                        } message: {
                            Text("Kamera depan tidak ditemukan. Pastikan Anda menggunakan perangkat iPhone asli.")
                        }
                         
                        .sheet(isPresented: $showCamera) {
                            CameraPicker { data in
                                 
                                    if let decodedImage = UIImage(data: data) {
                                        let markedImage = self.drawTextOnImage(image: decodedImage, topText : self.remarkPhoto, bottomText: "Trans Entertainment                Trans Entertainment                Trans Entertainment")
                                        self.imageSelected = markedImage
                                        self.absenceonline_insert(method: self.absenMethod)
                                    }
                                
                                
                            }
                            .ignoresSafeArea()
                        }
                        Text("Keluar").foregroundColor(.orange)
                        Text(self.apiservices.timeOUT).bold()
                    }
                }
                .padding(.horizontal)
            } else {
                
                HStack {
                     
                    PhotosPicker(selection: $selectedItem, matching: .images) {
                        Label("Upload Foto", systemImage: "icloud.and.arrow.up")
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(Color.indigo)
                            .cornerRadius(8)
                    }
                    .onChange(of: selectedItem) { newItem in
                        // Aksi saat foto selesai dipilih
                        Task {
                            if let data = try? await newItem?.loadTransferable(type: Data.self) {
                                print("Data gambar siap diupload: \(data.count) bytes")
                                
                                if let uiImage = UIImage(data: data) {
                                    
                                    self.imageSelected = uiImage
                                    
                                     
                                    let fileName = "UPLOAD_\(Int(Date().timeIntervalSince1970))"
                                    selectedImageName = fileName
                                    
                                    
                                    
                                }
                            }
                        }
                        
                        if let _ = newItem {
                            selectedItemFile = "1 file terpilih"
                            selectedImageName = "1 file terpilih" // Update teks
                        }
                    }
                    
                    Text(selectedImageName)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    
                    Spacer()
                }
                .padding(.horizontal)
                
                //Button Tanggal
                
                HStack(spacing: 20) {
                    // Button Tanggal Awal
                    Button(action: { showStartCalendar = true }) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Tanggal Awal").font(.caption).foregroundColor(.white.opacity(0.8))
                            Text(dateFormatter.string(from: startDate))
                                .bold()
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue.opacity(0.8))
                        .cornerRadius(10)
                        .foregroundColor(.white)
                    }
                    .sheet(isPresented: $showStartCalendar) {
                        VStack {
                            DatePicker("Pilih Tanggal Awal", selection: $startDate, displayedComponents: .date)
                                .datePickerStyle(.graphical) // Menampilkan kalender penuh
                                .padding()
                            Button("Selesai") { showStartCalendar = false }
                                .padding()
                        }
                        .presentationDetents([.medium]) // Sheet hanya terbuka setengah layar
                    }
                    
                    // Button Tanggal Akhir
                    Button(action: { showEndCalendar = true }) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Tanggal Akhir").font(.caption).foregroundColor(.white.opacity(0.8))
                            Text(dateFormatter.string(from: endDate))
                                .bold()
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue.opacity(0.8))
                        .cornerRadius(10)
                        .foregroundColor(.white)
                    }
                    .sheet(isPresented: $showEndCalendar) {
                        VStack {
                            DatePicker("Pilih Tanggal Akhir", selection: $endDate, displayedComponents: .date)
                                .datePickerStyle(.graphical)
                                .padding()
                            Button("Selesai") { showEndCalendar = false }
                                .padding()
                        }
                        .presentationDetents([.medium])
                    }
                }
                .padding(.horizontal)
                
                //TanggalView()
            }
            
            
            // 4. Keterangan TextField
            VStack(alignment: .leading) {
                TextField("Keterangan", text : $keterangan)
                    .font(.body)
                    .padding(.leading, 8)
                    .frame(height: 80)
                    .background(Color.white)
                    .foregroundColor(.black)
                    .autocapitalization(.allCharacters) // Untuk iOS lama
                    .textInputAutocapitalization(.characters)
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.gray.opacity(0.5)))
                    .autocorrectionDisabled(true)
            }
            .padding(.horizontal)
            
            if (self.apiservices.formType == "CUTI"){
                HStack(spacing: 20) {
                    VStack {
                        Button(action : {
                            if (self.keterangan.isEmpty){
                                self.apiservices.isError = true
                                self.apiservices.responseMessage = "Keterangan belum diisi"
                                self.apiservices.showAlert = true
                                self.apiservices.messageAlert = "Keterangan belum diisi"
                            } else if (self.selectedItemFile.isEmpty) {
                                self.apiservices.isError = true
                                self.apiservices.responseMessage = "File belum dipilih"
                                self.apiservices.showAlert = true
                                self.apiservices.messageAlert = "File belum dipilih"
                            } else if (startDate > endDate) {
                                self.apiservices.isError = true
                                self.apiservices.responseMessage = "Periksa tanggal awal dan akhir"
                                self.apiservices.showAlert = true
                                self.apiservices.messageAlert = "Periksa tanggal awal dan akhir"
                            } else {
                                absenceonline_insert(method: "CUTI")
                                
                            }
                        }){
                            Text("CUTI")
                                .bold()
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue.opacity(0.8))
                                .cornerRadius(10)
                                .foregroundColor(.white)
                        }
                    }
                    VStack {
                        Button(action : {
                            if (self.keterangan.isEmpty){
                                self.apiservices.isError = true
                                self.apiservices.responseMessage = "Keterangan belum diisi"
                                self.apiservices.showAlert = true
                                self.apiservices.messageAlert = "Keterangan belum diisi"
                            } else if (self.selectedItemFile.isEmpty) {
                                self.apiservices.isError = true
                                self.apiservices.responseMessage = "File belum dipilih"
                                self.apiservices.showAlert = true
                                self.apiservices.messageAlert = "File belum dipilih"
                            } else if (startDate > endDate) {
                                self.apiservices.isError = true
                                self.apiservices.responseMessage = "Periksa tanggal awal dan akhir"
                                self.apiservices.showAlert = true
                                self.apiservices.messageAlert = "Periksa tanggal awal dan akhir"
                            } else {
                                absenceonline_insert(method: "PH")
                            }
                        }){
                            Text("PENGGANTI HARI")
                                .bold()
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.orange)
                                .cornerRadius(10)
                                .foregroundColor(.white)
                        }
                    }
                }
                .padding(.horizontal)
            } else if (self.apiservices.formType == "SAKIT") {
                HStack(spacing: 20) {
                    VStack {
                        Button(action : {
                            if (self.keterangan.isEmpty){
                                self.apiservices.isError = true
                                self.apiservices.responseMessage = "Keterangan belum diisi"
                                self.apiservices.showAlert = true
                                self.apiservices.messageAlert = "Keterangan belum diisi"
                            } else if (self.selectedItemFile.isEmpty) {
                                self.apiservices.isError = true
                                self.apiservices.responseMessage = "File belum dipilih"
                                self.apiservices.showAlert = true
                                self.apiservices.messageAlert = "File belum dipilih"
                            } else if (startDate > endDate) {
                                self.apiservices.isError = true
                                self.apiservices.responseMessage = "Periksa tanggal awal dan akhir"
                                self.apiservices.showAlert = true
                                self.apiservices.messageAlert = "Periksa tanggal awal dan akhir"
                            } else {
                                absenceonline_insert(method: "SAKIT")
//                                getWatermark()
                            }
                        }){
                            Text("SAKIT")
                                .bold()
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue.opacity(0.8))
                                .cornerRadius(10)
                                .foregroundColor(.white)
                        }
                    }
                    VStack {
                        Button(action : {
                            if (self.keterangan.isEmpty){
                                self.apiservices.isError = true
                                self.apiservices.responseMessage = "Keterangan belum diisi"
                                self.apiservices.showAlert = true
                                self.apiservices.messageAlert = "Keterangan belum diisi"
                            } else if (self.selectedItemFile.isEmpty) {
                                self.apiservices.isError = true
                                self.apiservices.responseMessage = "File belum dipilih"
                                self.apiservices.showAlert = true
                                self.apiservices.messageAlert = "File belum dipilih"
                            } else if (startDate > endDate) {
                                self.apiservices.isError = true
                                self.apiservices.responseMessage = "Periksa tanggal awal dan akhir"
                                self.apiservices.showAlert = true
                                self.apiservices.messageAlert = "Periksa tanggal awal dan akhir"
                            } else {
                                absenceonline_insert(method: "IZIN")
                            }
                        }){
                            Text("IZIN")
                                .bold()
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.orange)
                                .cornerRadius(10)
                                .foregroundColor(.white)
                        }
                    }
                }
                .padding(.horizontal)
            }
            // 5. History List
            VStack(alignment: .leading, spacing: 10) {
                Label("Riwayat Absensi 7 hari terakhir", systemImage: "clock.arrow.circlepath")
                    .font(.headline)
                
                Divider()
                ForEach(self.apiservices.dataHistory, id: \.id) { item in
                    HistoryRowView(
                        date: formatShortDate(item.tanggal),    // Ambil tanggal dari API
                        time: item.jam,        // Ambil jam dari API
                        type: item.method,       // Misal: IN/OUT
                        status: item.status,   // Misal: Hadir Terlambat
                        color: getStatusColor(code: item.method),
                        imageURL: item.image,
                        reason: item.reason
                    )
                }
                
            }
            .padding()
        }.padding(.top, 20).padding(.bottom, 20)
        
        
    }
    
    func drawTextOnImage(image: UIImage, topText: String, bottomText: String) -> UIImage {
        let scale = UIScreen.main.scale
        UIGraphicsBeginImageContextWithOptions(image.size, false, scale)
        
         
        image.draw(in: CGRect(origin: .zero, size: image.size))
        
         
        let fontSize = image.size.height * 0.02
        let font = UIFont.boldSystemFont(ofSize: fontSize)
        let padding: CGFloat = 20
        let maxWidth = image.size.width - (padding * 2)
        
        let style = NSMutableParagraphStyle()
        style.lineBreakMode = .byWordWrapping
        
        let attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: UIColor.white,
            .backgroundColor: UIColor.black.withAlphaComponent(0.5),
            .paragraphStyle: style
        ]

         
        style.alignment = .left
        let topRectSize = topText.boundingRect(
            with: CGSize(width: maxWidth, height: image.size.height),
            options: .usesLineFragmentOrigin,
            attributes: attributes,
            context: nil
        )
        let topDrawRect = CGRect(x: padding, y: 40, width: maxWidth, height: topRectSize.height)
        topText.draw(in: topDrawRect, withAttributes: attributes)

         
        let bottomStyle = NSMutableParagraphStyle()
        bottomStyle.alignment = .center // Rata tengah
        bottomStyle.lineBreakMode = .byWordWrapping
        
        var bottomAttributes = attributes
        bottomAttributes[.paragraphStyle] = bottomStyle
        
        let bottomRectSize = bottomText.boundingRect(
            with: CGSize(width: maxWidth, height: image.size.height),
            options: .usesLineFragmentOrigin,
            attributes: bottomAttributes,
            context: nil
        )
        
         
        let bottomY = image.size.height - bottomRectSize.height - 40
        let bottomDrawRect = CGRect(x: padding, y: bottomY, width: maxWidth, height: bottomRectSize.height)
        
        bottomText.draw(in: bottomDrawRect, withAttributes: bottomAttributes)
        
        let newImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return newImage ?? image
    }



    
    func getWatermark(){
        if let lat = locationManager.location?.latitude {
            self.apiservices.latitude = String(format: "%.6f", lat)
        }
        if let long = locationManager.location?.longitude {
            self.apiservices.longitude = String(format: "%.6f", long)
        }
        
        let timestamp = getFormattedDate()
        
        var descr = " Absen Online - IOS Mobile Apps. \n \(self.apiservices.employee_personalid) - \(self.apiservices.employee_name) \n \(timestamp) \n Lat: \(self.apiservices.latitude), Long: \(self.apiservices.longitude)"
        self.remarkPhoto = descr
        
        print(descr)
        
    }
    
    func getFormattedDate() -> String {
        let formatter = DateFormatter()
        
         
        formatter.locale = Locale(identifier: "id_ID")
        
         
        formatter.dateFormat = "EEEE, dd MMMM yyyy HH:mm:ss zzz"
        
        return formatter.string(from: Date())
    }
    
    func getStatusColor(code: String) -> Color {
        switch code {
        case "IN":
            return .green
        case "OUT":
            return .red
        case "CUTI","SAKIT":
            return .blue
        case "IZIN", "PH":
            return .orange
        default:
            return .gray // Warna jika status tidak dikenal
        }
    }
    
    func formatShortDate(_ dateString: String) -> String {
        let formatter = DateFormatter()
         
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss.SSS"
        
        if let date = formatter.date(from: dateString) {
             
            formatter.dateFormat = "dd-MM-yyyy"
            return formatter.string(from: date)
        }
        return dateString
    }
    
    func formatDateToYMD(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
    
    func getFullTimestamp(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMddHHmmss"
        return formatter.string(from: date)
    }
    
    func absenceonline_insert(method : String){
        if let lat = locationManager.location?.latitude {
            self.apiservices.latitude = String(format: "%.6f", lat)
        }
        if let long = locationManager.location?.longitude {
            self.apiservices.longitude = String(format: "%.6f", long)
        }
        
        self.apiservices.isError = false
        self.apiservices.responseMessage = ""
        self.datefrom = formatDateToYMD(self.startDate)
        self.dateto = formatDateToYMD(self.endDate)
        self.imageName =  self.apiservices.employee_id + "_" + getFullTimestamp(from: Date());
        
        //        self.apiservices.uploadImage(image: self.imageSelected!, fileName: self.imageName)
        print("method : \(method)")
        self.apiservices.absen_insert(imagename: self.imageName, method: method, remark: self.keterangan, datefrom: self.datefrom, dateto: self.dateto, image: self.imageSelected!)
        self.selectedImageName = ""
        self.keterangan = ""
        self.selectedItemFile = ""
        
        
    }
    
    
}

 

struct ProfileHeaderView: View {
    @EnvironmentObject var apiservices : ApiServices
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("\(self.apiservices.employee_name)")
                .font(.title2.bold())
            Text("\(self.apiservices.company_name)")
            Text("\(self.apiservices.office_name) - \(self.apiservices.division_name) (\(self.apiservices.department_name)")
            Text("\(self.apiservices.employee_personalid)")
            Text("\(self.apiservices.employee_gender.capitalized)")
            Text(formatBirthday(String(self.apiservices.employee_dateofbirth.prefix(10))))
        }
        .foregroundColor(.white)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.indigo)
        .cornerRadius(15)
        .padding(.horizontal)
    }
    
    func formatBirthday(_ dateString: String) -> String {
        let formatter = DateFormatter()
         
        formatter.dateFormat = "yyyy-MM-dd"
        
        guard let date = formatter.date(from: dateString) else {
            return dateString  
        }
        
         
        formatter.locale = Locale(identifier: "id_ID")
        formatter.dateFormat = "dd MMMM yyyy"
        
        return formatter.string(from: date)
    }
}

struct AttendanceActionView: View {
    @EnvironmentObject var apiservices : ApiServices
    
    
    var body: some View {
        
        
    }
}


struct TombolCutiIzinView: View {
    var body: some View {
        
    }
}

struct HistoryRowView: View {
    var date: String
    var time: String
    var type: String
    var status: String
    var color: Color
    var imageURL: String
    var reason : String
    
     
    @State private var isShowingImage = false
    
    var body: some View {
        HStack {
            Text(date).font(.caption).padding(.leading, 10).frame(width: 90)
            if (type == "IN" || type == "OUT"){
                Text(time).font(.caption).bold().padding(.leading, 10).frame(width: 70)
            } else {
                HStack(){
                    Text(reason).font(.caption).bold().padding(.leading, 10).frame(width: 130)
                    Spacer()
                }
                
            }
            
            Text(type)
                .font(.caption2.bold())
                .foregroundColor(.white)
                .frame(width: 50, height: 30)
                .background(color)
                .cornerRadius(4)
                .padding(.leading, 10)
            
            VStack(alignment: .leading) {
                if (type == "IN" || type == "OUT"){
                    Text(status).font(.caption)
                } else {
                    Text("   ").font(.caption)
                }
            }.padding(.leading, 10)
            
            Spacer()
            
             
            Button(action: {
                print(imageURL)
                if !imageURL.isEmpty {
                    isShowingImage = true
                }
            }){
                Image(systemName: "photo.fill")
                    .foregroundColor(imageURL.isEmpty ? .gray.opacity(0.3) : .gray)
            }
            .padding(.trailing, 10)
        }
        .padding(.vertical, 4)
        
        
        .sheet(isPresented: $isShowingImage) {
            ImageView(imageUrl: imageURL)
        }
    }
}


struct ImageView: View {
    @Environment(\.dismiss) var dismiss
    var imageUrl: String
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            // 1. Gambar sebagai layer paling bawah
            AsyncImage(url: URL(string: imageUrl)) { phase in
                if let image = phase.image {
                    image
                        .resizable()
                    //                        .scaledToFill()
                        .scaledToFit()
                        .frame(minWidth: 0, maxWidth: .infinity)
                } else {
                    Color.black
                        .overlay(Image(systemName: "photo.fill").foregroundColor(.white))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipped()
            
            
            Button(action: {
                dismiss()
            }) {
                Image(systemName: "xmark")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                    .padding(12)
                    .background(Color.red)
                    .clipShape(Circle())
                    .shadow(radius: 4)
            }
            .padding(.top, 20)
            .padding(.trailing, 20)
            .zIndex(1)
        }
        .ignoresSafeArea()
    }
}

struct LocationView: View {
    @StateObject var locationManager = LocationManager()
    
    var body: some View {
        VStack(spacing: 10) {
            if let loc = locationManager.location {
                Text("Latitude: \(loc.latitude)")
                Text("Longitude: \(loc.longitude)")
            } else {
                Text("Mencari lokasi...")
                ProgressView()
            }
        }
        .padding()
    }
}


#Preview {
    AbsensiView().environmentObject(ApiServices())
}

