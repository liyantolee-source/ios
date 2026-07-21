import SwiftUI

struct HomeView: View {
    @EnvironmentObject var apiservices : ApiServices
    let imageurl = "https://sso.transentertainment.com/assets/upload/slides/"
    let banner = "banner1.jpg"
 
    // Timer berdetak setiap 1 detik di main thread
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    let timerSlide = Timer.publish(every: 3, on: .main, in: .common).autoconnect()
    let tzAbbreviation = TimeZone.current.abbreviation() ?? ""
    @State private var currentTime = Date()
    
    @State private var currentIndex = 0
    
    private let primaryColor = Color(
        red: 18/255,
        green: 37/255,
        blue: 120/255
    )
    

    var body: some View {

        
      
        
        ScrollView(showsIndicators: false) {

            VStack(spacing: 0) {

                

                //========================
                // CONTENT
                //========================

                VStack(spacing:18){

                    // Banner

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
                        if apiservices.outYesterday {
                            HStack(alignment: .top, spacing: 6) {
                                Image(systemName: "info.circle.fill")
                                    .foregroundColor(primaryColor)

                                Text(apiservices.messageAlert)
                                    .font(.caption)
                                    .foregroundColor(.red)
                                    .multilineTextAlignment(.leading)

                                Spacer()
                            }
                            .padding(.vertical, 4)
                        }
                    }
                   

                    //====================
                    // Attendance
                    //====================

                    VStack(alignment:.leading,spacing:15){

                      
                        
                        Label {
                            Text("Absensi Hari Ini")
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
                            Image(systemName: "clock.fill")
                                .foregroundColor(Color(red: 253/255, green: 138/255, blue: 2/255))
                        }
                        
                           

                        HStack(spacing:15){

                            
                            AttendanceButton(
                                color: apiservices.outYesterday
                                    ? Color(red: 0/255, green: 22/255, blue: 104/255).opacity(0.4)
                                    : Color(red: 0/255, green: 22/255, blue: 104/255),
                                title:apiservices.outYesterday ? apiservices.timeIN  : "Masuk "
                            )
                            .disabled(apiservices.outYesterday)
                            
                            AttendanceButtonOutline(
                                title:"Keluar"
                            )

                        }

                    }
                    .padding()
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius:20))

                    //====================
                    // Business Trip
                    //====================

                    HStack{

                        Image(systemName:"briefcase.fill")
                            .foregroundColor(.white)
                            .frame(width:45,height:45)
                            .background(Color.purple)
                            .clipShape(RoundedRectangle(cornerRadius:10))

                        VStack(alignment:.leading){

                            Button {
                                apiservices.selectedTab = "TRIP"
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Perjalanan Dinas")
                                        .bold()
                                        .fontWeight(.bold)
                                        .font(.subheadline)
                                        .foregroundColor(
                                            Color(
                                                red: 18/255,
                                                green: 37/255,
                                                blue: 120/255
                                            )
                                        )

                                    Text("Ajukan business trip baru")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                            }
                            .buttonStyle(PlainButtonStyle()) // Menghilangkan efek highlight biru default iOS pada button
                            .disabled(true)
                        }

                        Spacer()

                        Image(systemName:"chevron.right")
                            .foregroundColor(.gray)

                    }
                    .padding()
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius:20))

                    //====================
                    // Leave
                    //====================

                    VStack(alignment:.leading){

              
                        
                        Label {
                            Text("Menu Cuti")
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
                            Image(systemName: "calendar")
                                .foregroundColor(Color(red: 253/255, green: 138/255, blue: 2/255))
                        }
                        
                        
                        

                        HStack(spacing:12){

                            LeaveCard(
                                color:Color(red: 14/255,
                                            green: 35/255,
                                            blue: 120/255),
                                title:"Cuti",
                                icon:"calendar",
                                menu:"CUTI"
                            )

                            LeaveCard(
                                color:.red,
                                title:"Cuti Sakit",
                                icon:"cross.circle.fill",
                                menu:"SAKIT"
                            )

                        }
                        
                        HStack(spacing:12){

                            LeaveCard(
                                color:.orange,
                                title:"Izin",
                                icon:"calendar",
                                menu:"IZIN"
                            )

                            LeaveCard(
                                color:Color(red: 14/255,
                                            green: 35/255,
                                            blue: 120/255),
                                title:"Ganti Hari",
                                icon:"clock.fill",
                                menu:"PH"
                            )

                        }

                    }
                    .padding()
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius:20))
                    
                    // MARK: Attendance History

                    VStack(alignment: .leading, spacing: 16) {

                        HStack {

                            
                            
                            Label {
                                Text("Riwayat Kehadiran")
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
                           
                            apiservices.formType = "ABSEN"
                            apiservices.absen_history()
                            
                        }
                        
                    }
                   
                    .background(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 20))

                    // MARK: Correction Button

                    Button {

                        // Action

                    } label: {

                        HStack {

                            Spacer()

                            Image(systemName: "pencil")

                            Text("Ajukan Koreksi Absensi")
                                .bold()

                           
                            Spacer()

                        }
                        .frame(height: 50)
                        .foregroundColor(Color(red: 18/255,
                                               green: 37/255,
                                               blue: 120/255))
                        .overlay(
                            RoundedRectangle(cornerRadius: 15)
                                .stroke(Color(red: 18/255,
                                              green: 37/255,
                                              blue: 120/255), lineWidth: 1.5)
                        )
                        
                      

                    }
                    

                }
                .padding()
                
               
            } .padding(.bottom,30)

        }
        .background(Color(.systemGroupedBackground))
        
      

        
    }
    
    func getFormattedDate() -> String {
        let formatter = DateFormatter()
        
        // Set locale ke Indonesia agar nama hari dan bulan dalam Bahasa Indonesia
        formatter.locale = Locale(identifier: "id_ID")
        
        // Format: EEEE (Hari), dd (Tgl), MMMM (Bulan), yyyy (Tahun), HH:mm:ss (Jam)
        formatter.dateFormat = "EEEE, dd MMMM yyyy"
        
        return formatter.string(from: Date())
    }
    
    
    func getTimeOffset() -> String {
        let formatter = DateFormatter()
        
        // Set locale ke Indonesia agar nama hari dan bulan dalam Bahasa Indonesia
        formatter.locale = Locale(identifier: "id_ID")
        
        // Format: EEEE (Hari), dd (Tgl), MMMM (Bulan), yyyy (Tahun), HH:mm:ss (Jam)
        formatter.dateFormat = "zzz"
        
        return formatter.string(from: Date())
    }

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




struct AttendanceButton: View {
    @EnvironmentObject var apiservices : ApiServices
    @StateObject private var locationManager = LocationManager()
    
    var color: Color
    var title: String

    var body: some View {

        VStack(spacing:10){

            Image(systemName:"camera.fill")
                .foregroundColor(.white)

            Button {
                
                locationManager.requestLocation()
                if let location = locationManager.location {

                    let lat = location.latitude
                    let long = location.longitude

                    self.apiservices.latitude = String(format: "%.6f", lat)
                    self.apiservices.longitude = String(format: "%.6f", long)


                } else {

                    self.apiservices.isError = true
                    self.apiservices.responseMessage = "Tidak dapat lokasi"
                    self.apiservices.showAlert = true
                    self.apiservices.messageAlert = "Tidak dapat lokasi"

                    return
                }
                
                
                self.apiservices.selectedTab = "ABSEN"
                self.apiservices.formType = "ABSEN"
                self.apiservices.absenMethod="IN"
              
                
            } label: {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .bold()
                        .font(.subheadline)
                        .foregroundColor(.white) // Menjaga warna teks tetap hitam/putih sesuai tema (tidak jadi biru tombol)

                   
                }
            }
            .buttonStyle(PlainButtonStyle()) // Menghilangkan efek highlight biru default iOS pada button

            

        }
        .frame(maxWidth:.infinity)
        .frame(height:95)
        .background(color)
        .clipShape(RoundedRectangle(cornerRadius:15))

    }

}

struct LeaveCard: View {
    @EnvironmentObject var apiservices : ApiServices
    
    var color:Color
    var title:String
    var icon:String
    var menu:String
  

    var body: some View{

        VStack(spacing:10){

            Image(systemName:icon)
                .foregroundColor(.white)
                .frame(width:42,height:42)
                .background(color)
                .clipShape(RoundedRectangle(cornerRadius:10))
            
          
            Text(title)
                .font(.caption)
                .fontWeight(.bold)

        }
        .frame(maxWidth:.infinity)
        .frame(height:95)
        .background(.white)
        .overlay(
            RoundedRectangle(cornerRadius:15)
                .stroke(Color.gray.opacity(0.2))
        )
        .onTapGesture {
            print(menu)
            apiservices.selectedTab = menu
        }

    }

}

struct AttendanceButtonOutline: View {
    @EnvironmentObject var apiservices : ApiServices
    @StateObject private var locationManager = LocationManager()
    var title: String

    var body: some View {

        VStack(spacing: 10) {

            Image(systemName: "camera.fill")
                .foregroundColor(.white)

          
            
            
            Button {
                
                locationManager.requestLocation()
                if let location = locationManager.location {

                    let lat = location.latitude
                    let long = location.longitude

                    self.apiservices.latitude = String(format: "%.6f", lat)
                    self.apiservices.longitude = String(format: "%.6f", long)


                } else {

                    self.apiservices.isError = true
                    self.apiservices.responseMessage = "Tidak dapat lokasi"
                    self.apiservices.showAlert = true
                    self.apiservices.messageAlert = "Tidak dapat lokasi"

                    return
                }
                
                
                self.apiservices.selectedTab = "ABSEN"
                self.apiservices.formType = "ABSEN"
                self.apiservices.absenMethod="OUT"
                
                
                
            } label: {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .bold()
                        .font(.subheadline)
                        .foregroundColor(.white) // Menjaga warna teks tetap hitam/putih sesuai tema (tidak jadi biru tombol)

                   
                }
            }
            .buttonStyle(PlainButtonStyle()) // Menghilangkan efek highlight biru default iOS pada button

            
            

        }
        .frame(maxWidth: .infinity)
        .frame(height: 95)
        .background(
               Color(red: 253/255, green: 138/255, blue: 2/255)
           )
        .overlay(
            RoundedRectangle(cornerRadius: 15)
                .stroke(Color.orange, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 15))

    }
}

#Preview {

    HomeView()
        .environmentObject(ApiServices())

}
