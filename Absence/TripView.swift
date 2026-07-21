import SwiftUI

struct TripView: View {

    @State private var employeeID = "TE-00452"
    @State private var employeeName = "Donny Handito"
    @State private var birthDate = "12 Mar 1981"
    @State private var gender = "Laki-laki"
    @State private var office = "Jakarta - HQ"

    @State private var subject = "Kunjungan client & audit cabang"
    @State private var allowance = "2500000"
    @State private var isHotelSelected: Bool = true
    @State private var isBoardingHouseSelected: Bool = false
    @State private var selectedTransportation: String = "Pesawat"
    
    @State private var kotaTujuan: String = "Surabaya"
    @State private var tglBerangkat: String = "07 / 08 / 2026"
    @State private var tglKembali: String = "07 / 10 / 2026"
    let primaryColor = Color(red: 18/255, green: 37/255, blue: 120/255)

    var body: some View {

        ZStack {

            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            VStack(spacing: 0) {

                // MARK: Header

                ScrollView(showsIndicators: false) {

                    VStack(spacing: 18) {

                        EmployeeProfilesView().padding(.horizontal)

                        TripDetailCard().padding(.horizontal)
                        TujuanCard().padding(.horizontal)
                        AlurPersetujuanCard().padding(.horizontal)

                    }
//                    .padding()
//                    .navigationTitle("Perjalanan Dinas")
//        .navigationBarTitleDisplayMode(.inline)
//        .foregroundColor(.white)
                    .toolbar(.hidden, for: .navigationBar)

                }

            }

        }

    }

   
    // MARK: Trip Card

    @ViewBuilder
    func TripDetailCard() -> some View {
       
        
        VStack(alignment: .leading, spacing: 18) {
            
            // Header
         
            
        
        Label {
            // Bagian Teks (Warna Biru Gelap)
            Text("Detail Perjalanan Dinas")
                .font(.subheadline)
                .foregroundColor(Color(red: 18/255, green: 37/255, blue: 120/255))
        } icon: {
            // Bagian Ikon (Warna Jingga Kustom)
            Image(systemName: "briefcase.fill")
                .font(.headline) // Menyamakan ukuran ikon dengan ukuran teks headline
                .foregroundColor(Color(red: 253/255, green: 138/255, blue: 2/255))
        }
        
        
        
            // Subjek
            VStack(alignment: .leading, spacing: 6) {
                Text("Subjek")
                    .font(.footnote)
                    .bold()
                    .foregroundColor(primaryColor)
                
                TextField("", text: $subject)
                    .padding()
                    .background(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(.systemGray4), lineWidth: 1)
                    )
                    .foregroundColor(.gray)
                    .font(.caption)
                    .fontWeight(.semibold)
            }
            
            // Allowance
            VStack(alignment: .leading, spacing: 6) {
                Text("Allowance (IDR)")
                    .font(.footnote)
                    .bold()
                    .foregroundColor(primaryColor)
                
                HStack {
                    TextField("", text: $allowance)
                        .keyboardType(.numberPad)
                        .foregroundColor(.gray)
                    
                    Spacer()
                    
                    // Indikator up/down stepper kecil di kanan sesuai gambar
                    VStack(spacing: 2) {
                        Image(systemName: "chevron.up")
                        Image(systemName: "chevron.down")
                    }
                    .font(.caption2)
                    .foregroundColor(.gray)
                    .padding(4)
                    .background(Color(.systemGray5))
                    .clipShape(RoundedRectangle(cornerRadius: 4))
                }
                .padding()
                .background(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(.systemGray4), lineWidth: 1)
                )
                .font(.caption)
                .fontWeight(.semibold)
            }
            
            // SECTION: Akomodasi
            VStack(alignment: .leading, spacing: 12) {
                Text("Akomodasi")
                    .font(.footnote)
                    .bold()
                    .foregroundColor(primaryColor)
                
                // Checkbox Hotel
                Button(action: { isHotelSelected.toggle() }) {
                    HStack(spacing: 12) {
                        Image(systemName: isHotelSelected ? "checkmark.square.fill" : "square")
                            .foregroundColor(isHotelSelected ? primaryColor : .gray)
                            .font(.title3)
                        Text("Hotel")
                            .foregroundColor(.primary)
                            .font(.footnote)
                    }
                }
                
                // Checkbox Boarding House
                Button(action: { isBoardingHouseSelected.toggle() }) {
                    HStack(spacing: 12) {
                        Image(systemName: isBoardingHouseSelected ? "checkmark.square.fill" : "square")
                            .foregroundColor(isBoardingHouseSelected ? primaryColor : .gray)
                            .font(.title3)
                        Text("Boarding House")
                            .foregroundColor(.primary)
                            .font(.footnote)
                    }
                }
            }
            
            // SECTION: Transportasi
            VStack(alignment: .leading, spacing: 12) {
                Text("Transportasi")
                    .font(.footnote)
                    .bold()
                    .foregroundColor(primaryColor)
                
                let transportOptions = [
                    ("Pesawat", "airplane"),
                    ("Kereta", "train.side.front.car"),
                    ("Bus", "bus"),
                    ("Mobil", "car.fill")
                ]
                
                ForEach(transportOptions, id: \.0) { name, icon in
                    let isSelected = selectedTransportation == name
                    
                    Button(action: { selectedTransportation = name }) {
                        HStack(spacing: 15) {
                            // Ikon Transportasi Box Kotak
                            Image(systemName: icon)
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.white)
                                .frame(width: 25, height: 25)
                                .background(isSelected ? primaryColor : Color(.systemGray3))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                            
                            Text(name)
                                .foregroundColor(.primary)
                                .font(.footnote)
                            
                            Spacer()
                            
                            // Checkbox di sebelah kanan (Style Radio/Checkbox lingkaran/kotak sesuai gambar)
                            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                                .foregroundColor(isSelected ? primaryColor : .gray)
                                .font(.title3)
                        }
                    }
                }
            }
            
            // Jika tombol submit masih dibutuhkan, letakkan di sini (di gambar tidak terlihat, tapi ada di kodemu)
          
            
        }
        .padding(20)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .shadow(color: .black.opacity(0.06), radius: 8)
        
    }
        
        @ViewBuilder
            func TujuanCard() -> some View {
                VStack(alignment: .leading, spacing: 16) {
                    // Header Kartu
                 
                    
                    Label {
                        // Bagian Teks (Warna Biru Gelap)
                        Text("Tujuan")
                            .font(.headline)
                            .foregroundColor(Color(red: 18/255, green: 37/255, blue: 120/255))
                    } icon: {
                        // Bagian Ikon (Warna Jingga Kustom)
                        Image(systemName: "calendar.badge.clock")
                            .font(.headline) // Menyamakan ukuran ikon dengan ukuran teks headline
                            .foregroundColor(Color(red: 253/255, green: 138/255, blue: 2/255))
                    }
                    
                    
                    
                    // Input: Kota Tujuan
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Kota Tujuan")
                            .font(.footnote)
                            .bold()
                            .foregroundColor(primaryColor)
                        
                        TextField("", text: $kotaTujuan)
                            .padding()
                            .background(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(.systemGray4), lineWidth: 1)
                            )
                            .foregroundColor(.gray)
                            .font(.caption)
                            .fontWeight(.semibold)
                    }
                    
                    
                    HStack{
                    
                        FormField(
                            title: "Tanggal Berangkat",
                            value: "07 / 05 / 2026",
                            systemImage: "calendar"
                        )

                        FormField(
                            title: "Tanggal Kembali",
                            value: "07 / 05 / 2026",
                            systemImage: "calendar"
                        )

                    }
                    .padding(.bottom,60)
                  
                    
              
                }
                .padding(10)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 22))
                .shadow(color: .black.opacity(0.04), radius: 8)
            }
    
    
    struct FormField: View {

        let title: String
        let value: String
        var systemImage: String? = nil

        var body: some View {

            VStack(alignment: .leading, spacing: 6) {

                Text(title)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(
                        Color(
                            red: 18/255,
                            green: 37/255,
                            blue: 120/255
                        )
                    )

                HStack {

                    Text(value)
                        .foregroundColor(.gray)
                        .font(.caption)
                        .fontWeight(.semibold)

                    Spacer()

                    if let systemImage {

                        Image(systemName: systemImage)
                            .foregroundColor(.gray)
                    }
                }
                .padding(.horizontal,12)
                .frame(height:46)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color(red: 245/255,
                                    green: 246/255,
                                    blue: 250/255))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.gray.opacity(0.2))
                )
            }
        }
    }
    
    
    @ViewBuilder
    func AlurPersetujuanCard() -> some View {
        VStack(alignment: .leading, spacing: 20) {
            // Header Kartu
          
            
            
            Label {
                // Bagian Teks (Warna Biru Gelap)
                Text("Alur Persetujuan")
                    .font(.headline)
                    .foregroundColor(Color(red: 18/255, green: 37/255, blue: 120/255))
            } icon: {
                // Bagian Ikon (Warna Jingga Kustom)
                Image(systemName: "checkmark.circle.fill")
                    .font(.headline) // Menyamakan ukuran ikon dengan ukuran teks headline
                    .foregroundColor(Color(red: 253/255, green: 138/255, blue: 2/255))
            }
            
            
            VStack(alignment: .leading, spacing: 0) {
                // Baris 1: Atasan Langsung (Selesai/Disetujui)
                HStack(alignment: .top, spacing: 14) {
                    VStack(spacing: 4) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                            .font(.title3)
                        
                        // Garis penghubung vertikal timeline
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color(.systemGray4))
                            .frame(width: 2, height: 30)
                    }
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Atasan Langsung")
                            .font(.subheadline)
                            .bold()
                            .foregroundColor(primaryColor)
                        Text("Disetujui · 1 Jul 2026, 10.12")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                
                // Baris 2: Human Resources (Sedang Menunggu)
                HStack(alignment: .top, spacing: 14) {
                    VStack(spacing: 4) {
                        Image(systemName: "clock.fill")
                            .foregroundColor(.orange)
                            .font(.title3)
                        
                        // Garis penghubung vertikal timeline
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color(.systemGray4))
                            .frame(width: 2, height: 30)
                    }
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Human Resources")
                            .font(.subheadline)
                            .bold()
                            .foregroundColor(primaryColor)
                        Text("Menunggu persetujuan")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                
                // Baris 3: Board of Directors (Tahap Selanjutnya)
                HStack(alignment: .top, spacing: 14) {
                    Image(systemName: "clock.fill")
                        .foregroundColor(Color(.systemGray3))
                        .font(.title3)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Board of Directors")
                            .font(.subheadline)
                            .bold()
                            .foregroundColor(.gray) // Di-gray out karena belum gilirannya
                        Text("Menunggu tahap sebelumnya")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                
                
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading) // <-- Menyamakan ekspansi lebar kartu
            .padding(20) // <-- Diubah dari 10 menjadi 20 agar padding dalamnya pas
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 22))
            .shadow(color: .black.opacity(0.04), radius: 8)
        
        Button {
            // Submit action
        } label: {
            Text("Ajukan Perjalanan Dinas")
                .bold()
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(Color.orange)
                .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .padding(.top, 10)
    }
    
     

}

#Preview {

    TripView()

}
