import SwiftUI

struct LeaveView: View {
    @EnvironmentObject var apiservices : ApiServices

    
 
    @State private var subject: String = ""
    @State private var iscutitahunanSelected: Bool = true
    @State private var iscutimelahirkanSelected: Bool = false
    @State private var iscutisakitSelected: Bool = false
    @State private var iscutimasakerjapanjangSelected: Bool = false
    @State private var iscutibersamaSelected: Bool = false
    @StateObject var locationManager = LocationManager()
    @State private var remarkPhoto = ""
    @State private var imageName = ""
    @State private var selectedImageName: String = "Tidak ada file dipilih"
    
 
    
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
    
    
    @State private var nokontak : String = ""
    @State private var alamatkontak : String = ""
    
    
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

                        Leaverequest()
                       

                    }

                    .toolbar(.hidden, for: .navigationBar)

                }

            }

        }
      
    }

    //detail pengajuan
    

    func Leaverequest()->some View {
       
        VStack(spacing: 18) {

                       // MARK: Detail Pengajuan Izin
                       VStack(alignment: .leading, spacing: 15) {

                           SectionTitle(
                               icon: "doc.text.fill",
                               title: "Detail Pengajuan Cuti"
                           
                               
                           )

                           FormField(
                               title: "Subjek Cuti",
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
                           
                           
               
                           
                           VStack(alignment: .leading, spacing: 12) {
                               Text("Jenis Cuti")
                                   .font(.footnote)
                                   .bold()
                                   .foregroundColor(primaryColor)
                               Divider()

                                  LeaveTypeRow(
                                      title: "Cuti Tahunan",
                                      isSelected: $iscutitahunanSelected,
                                      color: primaryColor
                                  )

                             
                               LeaveTypeRow(
                                   title: "Cuti Melahirkan",
                                   isSelected: $iscutimelahirkanSelected,
                                   color: primaryColor
                               )
                               
                               
                               LeaveTypeRow(
                                   title: "Cuti Sakit",
                                   isSelected: $iscutisakitSelected,
                                   color: primaryColor
                               )
                               
                               LeaveTypeRow(
                                   title: "Cuti Masa Kerja Panjang",
                                   isSelected: $iscutimasakerjapanjangSelected,
                                   color: primaryColor
                               )
                              
                               
                               LeaveTypeRow(
                                   title: "Cuti Bersama",
                                   isSelected: $iscutibersamaSelected,
                                   color: primaryColor
                               )
                              
        
                               
                           }
                           
                           FormField(
                               title: "Nomor Kontak",
                               value: $nokontak
                           )
                           
                           FormField(
                               title: "Alamat Kontak",
                               value: $alamatkontak
                           )

                       }
                       .padding()
                       .background(.white)
                       .clipShape(RoundedRectangle(cornerRadius: 20))
                       .shadow(color: .black.opacity(0.05),
                               radius: 8,
                               x: 0,
                               y: 4)

      
            
                                HStack{

                                    Spacer()

                                    Image(systemName:"checkmark.circle.fill")

                          
                                    
                                    Button(action : {
                                        
                                        if let location = locationManager.location {

                                            let lat = location.latitude
                                            let long = location.longitude

                                            self.apiservices.latitude = String(format: "%.6f", lat)
                                            self.apiservices.longitude = String(format: "%.6f", long)

                                            print("Latitude : \(lat)")
                                            print("Longitude: \(long)")

                                        } else {

                                            
                                           
                                            
                                            self.apiservices.isError = true
                                            self.apiservices.responseMessage = "Tidak dapat lokasi"
                                            self.apiservices.showAlert = true
                                            self.apiservices.messageAlert = "Tidak dapat lokasi"

                                            return
                                        }
                                        
                                        
                                        if (self.subject.isEmpty){
                                            self.apiservices.isError = true
                                            self.apiservices.responseMessage = "Keterangan belum diisi"
                                            self.apiservices.showAlert = true
                                            self.apiservices.messageAlert = "Keterangan belum diisi"
                                        }  else if (tglmulai > tglselesai) {
                                            self.apiservices.isError = true
                                            self.apiservices.responseMessage = "Periksa tanggal awal dan akhir"
                                            self.apiservices.showAlert = true
                                            self.apiservices.messageAlert = "Periksa tanggal awal dan akhir"
                                        } else {
                                            
                                           
                                         
                                            
                                            self.apiservices.absen_insert(
                                                imagename: self.imageName,
                                                method: "CUTI",
                                                remark: self.subject,
                                                datefrom: self.tglmulai,
                                                dateto: self.tglselesai
                                            ) { success, message in

                                                if success {
                                                    self.apiservices.messageAlert = message
                                                    
                                                    
                                                    apiservices.formType = "CUTI"
                                                    apiservices.getAPIKey()
                                                    self.subject=""
                                                } else {
                                                    self.apiservices.messageAlert = message
                                                }

                                                self.apiservices.showAlert = true
                                                
                                                // Tampilkan alert kecuali jika pesan berasal dari OUT kemarin
                                                if !self.apiservices.isOutYesterdayMessage {
                                                    self.apiservices.showAlert = true
                                                }

                                                // Reset flag
                                                self.apiservices.isOutYesterdayMessage = false
                                            }
                                            
                                        }
                                    }){
                                        Text("Ajukan Cuti")
                                         
                                    }.alert("Warning", isPresented: $apiservices.showAlert) {
                                        Button("Oke", role: .cancel) {}
                                         
                                    } message: {
                                        Text(self.apiservices.messageAlert).font(.title).bold()
                                    }
                                    
                                    

                                    Spacer()

                                }
                                .foregroundColor(.white)
                                .frame(height:50)
                                .background(Color.orange)
                                .clipShape(RoundedRectangle(cornerRadius:14))
                                
            
            
                                // MARK: Cuti History

                                VStack(alignment: .leading, spacing: 16) {

                                    HStack {

                                        
                                        
                                        Label {
                                            Text("Riwayat Cuti")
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

                                        ForEach(apiservices.dataHistory, id: \.id) { item in
                                            HistoryRowViewCuti(
                                                date: formatShortDate(item.tanggal),
                                                reason: item.reason
                                            )
                                        }
                                    }
                                    .onAppear {
                                        apiservices.formType = "CUTI"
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
    
    
    
    struct HistoryRowViewCuti: View {

        var date: String
        var reason: String

        var body: some View {

            VStack(alignment: .leading, spacing: 6) {

                Text(date)
                    .font(.footnote)
                    .fontWeight(.medium)
                    .foregroundColor(.black)

                Text(reason)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
           .padding(.horizontal, 16)
          .padding(.vertical, 7)

            Divider()
                .padding(.horizontal, 16)
        }
    }
    
    
    struct LeaveTypeRow: View {

        let title: String
        @Binding var isSelected: Bool
        var color: Color

        var body: some View {

            Button {
                isSelected.toggle()
            } label: {

                HStack(spacing: 12) {

                    Image(systemName: isSelected ? "checkmark.square.fill" : "square")
                        .font(.title3)
                        .foregroundColor(isSelected ? color : .gray)

                    Text(title)
                        .font(.footnote)
                        .foregroundColor(.primary)

                    Spacer()
                }
                .padding(.vertical, 2)
            }
            .buttonStyle(.plain)
        }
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
    
    
   
    struct UploadBox: View {

        let text: String

        var body: some View {

            Button {

                print("Upload")

            } label: {

                VStack(spacing: 8) {

                    Image(systemName: "arrow.up")
                        .font(.title2)
                        .foregroundColor(
                            Color(
                                red: 18/255,
                                green: 37/255,
                                blue: 120/255
                            )
                        )

                    Text(text)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 90)
                .background(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(style: StrokeStyle(lineWidth: 1,
                                                   dash: [5]))
                        .foregroundColor(.gray.opacity(0.5))
                )
            }
        }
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
       
        self.imageName =  self.apiservices.employee_id + "_" + getFullTimestamp(from: Date());
        
        //        self.apiservices.uploadImage(image: self.imageSelected!, fileName: self.imageName)
        print("method : \(method)")
        self.apiservices.absen_insert(imagename: self.imageName, method: method, remark: self.subject, datefrom: self.tglmulai, dateto: self.tglselesai)
        self.selectedImageName = ""
        self.subject = ""
        
        
        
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
     

}


#Preview {

    LeaveView()
        .environmentObject(ApiServices())
}
