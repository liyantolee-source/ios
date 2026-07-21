import SwiftUI



struct DocumentSourceSheet: View {

    @Environment(\.dismiss) private var dismiss

    @Binding var showCamera: Bool
    @Binding var showGallery: Bool

    var body: some View {

        VStack(alignment: .leading, spacing: 24) {

            Text("Pilih Sumber Dokumen")
                .font(.title3)
                .fontWeight(.bold)

            HStack(spacing: 20) {

                SourceButton(
                    icon: "camera.fill",
                    title: "Kamera",
                    color: .blue
                ) {

                    dismiss()

                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {

                        if UIImagePickerController.isSourceTypeAvailable(.camera) {
                            showCamera = true
                        } else {
                            print("Camera tidak tersedia")
                        }
                    }
                }

                SourceButton(
                    icon: "photo.fill",
                    title: "Galeri",
                    color: .orange
                ) {

                    dismiss()

                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        showGallery = true
                    }
                }
            }

            Spacer()
        }
        .padding(24)
    }
}


struct EmployeeProfilesView: View {
    @EnvironmentObject var apiservices: ApiServices

    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {

            Label {
                // Bagian Teks (Warna Biru Gelap)
                Text("Informasi Pegawai")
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
                // Bagian Ikon (Warna Jingga Kustom)
                Image(systemName: "person.text.rectangle.fill")
                    .font(.headline) // Menyamakan ukuran ikon dengan ukuran teks headline
                    .foregroundColor(Color(red: 253/255, green: 138/255, blue: 2/255))
            }
            

            
            FormField(
                title: "Employee ID",
                value: .constant(apiservices.employee_id),
                mode: .readOnly
            )
            

            FormField(
                title: "Nama Lengkap",
                value: .constant(apiservices.employee_id),
                mode: .readOnly
            )
           

         

            HStack {
              
   
                FormField(
                    title: "Tanggal Lahir",
                    value: .constant(formatShortDate(apiservices.employee_dateofbirth)),
                    mode: .readOnly
                )
                
                
                FormField(
                    title: "Jenis Kelamin",
                    value: .constant(apiservices.employee_gender),
                    mode: .readOnly
                )

              

            }

           
            FormField(
                title: "Kantor / Cabang",
                value: .constant(apiservices.office_name),
                mode: .readOnly
            )
            

        }
        .padding()
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.05),
                radius: 8,
                x: 0,
                y: 4)

       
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


enum FormFieldMode {
    case readOnly
    case text
    case date
}


struct FormField: View {

    let title: String
    @Binding var value: String

    var mode: FormFieldMode = .text
    var systemImage: String? = nil

    @State private var showDatePicker = false
    @State private var selectedDate = Date()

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

                switch mode {

                case .readOnly:

                    Text(value)
                        .foregroundColor(.gray)
                        .font(.caption)
                        .frame(maxWidth: .infinity,
                               alignment: .leading)

                case .text:

                    TextField("", text: $value)
                        .font(.caption)
                        .autocorrectionDisabled(true)
                              .textInputAutocapitalization(.never)

                case .date:

                    Button {

                        if let date = stringToDate(value) {
                            selectedDate = date
                        } else {
                            selectedDate = Date()
                        }

                        showDatePicker = true

                    } label: {

                        Text(value.isEmpty ? "Pilih Tanggal" : value)
                            .foregroundColor(value.isEmpty ? .gray : .primary)
                            .font(.caption)
                            .frame(maxWidth: .infinity,
                                   alignment: .leading)

                    }
                    .buttonStyle(.plain)

                }

                if let systemImage {

                    Image(systemName: systemImage)
                        .foregroundColor(.gray)

                }

            }
            .padding(.horizontal,12)
            .frame(height:46)
            .background(
                RoundedRectangle(cornerRadius:10)
                    .fill(Color(red:245/255,
                                green:246/255,
                                blue:250/255))
            )
            .overlay(
                RoundedRectangle(cornerRadius:10)
                    .stroke(Color.gray.opacity(0.2))
            )

        }
        .sheet(isPresented: $showDatePicker) {

            NavigationStack {

                VStack {

                    DatePicker(
                        "Pilih Tanggal",
                        selection: $selectedDate,
                        displayedComponents: .date
                    )
                    .datePickerStyle(.graphical)
                    .padding()

                    Spacer()

                }
                .navigationTitle(title)
                .toolbar {

                    ToolbarItem(placement: .confirmationAction) {

                        Button("Selesai") {

                            value = dateToString(selectedDate)
                            showDatePicker = false

                        }

                    }

                }

            }

        }
    }

    func dateToString(_ date: Date) -> String {

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)

    }

    func stringToDate(_ text: String) -> Date? {

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.date(from: text)

    }
    
   
    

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


