import SwiftUI
import UniformTypeIdentifiers
import PhotosUI


struct SakitView: View {
    @EnvironmentObject var apiservices : ApiServices
    @State private var showFilePicker = false
    @State private var selectedFileURL: URL?
    @State private var subject: String = ""

    @State private var nokontak : String = ""
    @StateObject var locationManager = LocationManager()
    @State private var showSourceSheet = false
    @State private var showCamera = false
    @State private var showGallery = false

    
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImage: UIImage?
    @State private var imageData: Data?
    @State private var selectedImageName = "Unggah Dokumen Pendukung"
    
    
    @State private var tglmulai: String = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }()

    @State private var tglselesai: String = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }()
  


    
    
    let primaryColor = Color(red: 18/255, green: 37/255, blue: 120/255)

    var body: some View {

        ZStack {

            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            VStack(spacing: 0) {

                // MARK: Header

                ScrollView(showsIndicators: false) {

                    VStack(spacing: 18) {

                        EmployeeProfilesView() .padding(.horizontal)

                        Izinrequest()
                       

                    }

                    .toolbar(.hidden, for: .navigationBar)

                }

            }

        }
        .sheet(isPresented: $showSourceSheet) {
            DocumentSourceSheet(
                showCamera: $showCamera,
                showGallery: $showGallery
            )
            .presentationDetents([.height(240)])
            .presentationDragIndicator(.visible)
        }

        .fullScreenCover(isPresented: $showCamera) {

//            CameraPickerfile { imageData in
//
//                self.imageData = imageData
//
//                if let image = UIImage(data: imageData) {
//                    self.selectedImage = image
//                }
//            }
            
            
            CameraPickerfile { data in

                if let decodedImage = UIImage(data: data) {

                    let markedImage = drawTextOnImage(
                        image: decodedImage,
                        topText: "",
                        bottomText: "Trans Entertainment                Trans Entertainment                Trans Entertainment"
                    )

                    self.selectedImage =  markedImage
                    self.selectedImageName = "Camera_\(Int(Date().timeIntervalSince1970)).jpg"
                    
                }
            }
            
            
            
            
            
        }

        .sheet(isPresented: $showGallery) {

            GalleryPicker { imageData in

                self.imageData = imageData

                if let image = UIImage(data: imageData) {
                    self.selectedImage = image
                }

                self.selectedImageName = "GALLERY_\(Int(Date().timeIntervalSince1970)).jpg"
            }
            
            
            
        }
      
    }
    
    

    
    

    //detail pengajuan
    

    func Izinrequest()->some View {
        
        VStack(spacing: 18) {

                       // MARK: Detail Pengajuan Izin
                       VStack(alignment: .leading, spacing: 15) {

                           SectionTitle(
                               icon: "doc.text.fill",
                               title: "Detail Cuti Sakit"
                           
                               
                           )

                   
                           
                           FormField(
                               title: "Subjek",
                               value: $subject
                           )

                   
                               
                           VStack{
                           
                               FormField(
                                title: "Tanggal Awal",
                                value: $tglmulai,
                                mode: .date,
                                systemImage: "calendar"
                               )

                               FormField(
                                   title: "Tanggal Akhir",
                                   value: $tglselesai,
                                   mode: .date,
                                   systemImage: "calendar"
                               )


                           }
                           
                        
                               
                               FormField(
                                   title: "Nomor Kontak",
                                   value: $nokontak
                               )

                               

                       }
                       .padding()
                       .background(.white)
                       .clipShape(RoundedRectangle(cornerRadius: 20))
                       .shadow(color: .black.opacity(0.05),
                               radius: 8,
                               x: 0,
                               y: 4)
            
            
            
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {

                    Image(systemName: "doc.fill")
                        .foregroundColor(.orange)

                    Text("Dokumen Pendukung")
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(primaryColor)

                    Text("(opsional)")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                Button {
                    showSourceSheet = true
                } label: {
                    
                    VStack(spacing: 10) {
                        
                        if let image = selectedImage {
                            
                            
                            
                            Text("Berhasil diunggah")
                                .font(.footnote)
                                .fontWeight(.bold)
                                .foregroundColor(.green)
                            
                            Text("(Ketuk untuk ubah)")
                                .font(.caption2)
                                .foregroundColor(.gray)
                            
                        } else {
                            
                            
                            
                            Text("Unggah Dokumen Pendukung")
                                .font(.footnote)
                                .fontWeight(.semibold)
                                .foregroundColor(.gray)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 110)
                    .background(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(
                                selectedImage == nil ? Color.gray.opacity(0.4) : Color.green,
                                style: StrokeStyle(
                                    lineWidth: 2,
                                    dash: selectedImage == nil ? [5] : []
                                )
                            )
                    )
                }
                .buttonStyle(.plain)
            } .padding()
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .shadow(color: .black.opacity(0.05),
                        radius: 8,
                        x: 0,
                        y: 4)
            
                       // MARK: Alur Persetujuan

            
            
                                HStack{

                                    Spacer()

                                    Image(systemName:"checkmark.circle.fill")
                                    
                                    Button(action: {

                                        locationManager.onLocationReceived = { location in

                                            DispatchQueue.main.async {

                                                let lat = location.latitude
                                                let long = location.longitude

                                                self.apiservices.latitude = String(format: "%.6f", lat)
                                                self.apiservices.longitude = String(format: "%.6f", long)

                                                print("Latitude : \(lat)")
                                                print("Longitude: \(long)")

                                                // =====================
                                                // Validasi
                                                // =====================

                                                if self.subject.isEmpty {

                                                    self.apiservices.isError = true
                                                    self.apiservices.responseMessage = "Subject belum diisi"
                                                    self.apiservices.showAlert = true
                                                    self.apiservices.messageAlert = "Subject belum diisi"

                                                }
                                                else if self.tglmulai > self.tglselesai {

                                                    self.apiservices.isError = true
                                                    self.apiservices.responseMessage = "Periksa tanggal awal dan akhir"
                                                    self.apiservices.showAlert = true
                                                    self.apiservices.messageAlert = "Periksa tanggal awal dan akhir"

                                                }
                                                else {

                                                    self.apiservices.absen_insert(
                                                        imagename: self.selectedImageName,
                                                        method: "SAKIT",
                                                        remark: self.subject,
                                                        datefrom: self.tglmulai,
                                                        dateto: self.tglselesai,
                                                        image: self.selectedImage!
                                                    ) { success, message in

                                                        self.apiservices.messageAlert = message

                                                        if success {
                                                            self.apiservices.formType = "SAKIT"
                                                            apiservices.absen_history()
                                                            self.subject = ""
                                                        }

                                                        if !self.apiservices.isOutYesterdayMessage {
                                                            self.apiservices.showAlert = true
                                                        }

                                                        self.apiservices.isOutYesterdayMessage = false
                                                    }
                                                }
                                            }
                                        }

                                        // Baru meminta izin/lokasi
                                        locationManager.requestLocation()

                                    }) {
                                        Text("Ajukan Cuti Sakit")
                                    }
                                    .alert("Warning", isPresented: $apiservices.showAlert) {
                                        Button("Oke", role: .cancel) { }
                                    } message: {
                                        Text(self.apiservices.messageAlert)
                                    }
                                    
                                    
                         
                                    Spacer()

                                }
                                .foregroundColor(.white)
                                .frame(height:50)
                                .background(Color.orange)
                                .clipShape(RoundedRectangle(cornerRadius:14))
                                
                                
            
                            // MARK: Sakit/Izin History

                            VStack(alignment: .leading, spacing: 16) {

                                HStack {

                                    
                                    
                                    Label {
                                        Text("Riwayat Sakit/Izin")
                                            .font(.subheadline)
                                            .fontWeight(.bold)
                                            .foregroundColor(
                                                Color(
                                                    red: 18/255,
                                                    green: 37/255,
                                                    blue: 120/255
                                                )
                                            )
                                    } icon: {
                                        Image(systemName: "clock")
                                            .foregroundColor(Color(red: 253/255, green: 138/255, blue: 2/255))
                                    }
                                    
                                    
                                    

                                    Spacer()
                                }.padding(.top)
                                    .padding(.leading)
                                
                                VStack {
                                    
                                    Divider()

                                    ForEach(apiservices.dataHistory.filter { $0.method == "SAKIT"}, id: \.id) { item in
                                        HistoryRowView(
                                            date: formatShortDate(item.tanggal),
                                            time: item.jam,
                                            type: item.method,
                                            status: item.status,
                                            color: getStatusColor(code: item.method),
                                            imageURL: item.image,
                                            reason: item.reason
                                            
                                        
                                        )
                                    }
                                }
                                .onAppear {
                                    apiservices.formType = "SAKIT"
                                    apiservices.absen_history()
                                }
                                
                            }
                         
                            .background(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                            .padding(.bottom,80)
                                          
                            
                                
                                
                   }
        .padding(.horizontal)
                   .background(Color(.systemGroupedBackground))
    }
    

    
    struct ApprovalStep: View {

        var icon: String
        var title: String
        var subtitle: String
        var color: Color
        var isCompleted: Bool
        var showLine: Bool = true

        var body: some View {

            HStack(alignment: .top, spacing: 12) {

                VStack(spacing: 0) {

                    ZStack {
                        Circle()
                            .fill(color)
                            .frame(width: 24, height: 24)

                        Image(systemName: icon)
                            .font(.system(size: 10))
                            .foregroundColor(isCompleted ? .white : .gray)
                    }

                  
             }

                VStack(alignment: .leading, spacing: 2) {

                    Text(title)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(isCompleted ? .black : .gray)

                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.gray)
                }

                Spacer()
            }
        }
    }
    
    
    struct SectionTitle: View {

        let icon: String
        let title: String

        var body: some View {

            HStack(spacing: 8) {

                Image(systemName: icon)
                    .foregroundColor(.orange)

                Text(title)
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(
                        Color(
                            red: 18/255,
                            green: 37/255,
                            blue: 120/255
                        )
                    )
            }
        }
    }
    
    



}

struct SourceButton: View {

    let icon: String
    let title: String
    let color: Color
    let action: () -> Void

    var body: some View {

        Button(action: action) {

            VStack(spacing: 12) {

                Image(systemName: icon)
                    .font(.system(size: 28))
                    .foregroundColor(color)

                Text(title)
                    .font(.headline)
                    .foregroundColor(.primary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 120)
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 18))
        }
        .buttonStyle(.plain)
    }
}








#Preview {

    SakitView()
        .environmentObject(ApiServices())
}
