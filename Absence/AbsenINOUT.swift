import SwiftUI

struct AbsenINOUT : View {
    @EnvironmentObject var apiservices : ApiServices
    @State private var remarkPhoto = ""
    @State private var absenMethod = ""
    @StateObject var locationManager = LocationManager()
    @State private var imageSelected : UIImage?
    @State private var showCamera = false
    @State private var isSimulatorError = false
    @State private var startDate = Date()
    @State private var endDate = Date()
    @State private var imageName = ""
    @State private var selectedImageName: String = "Tidak ada file dipilih"
    @State private var keterangan = ""
    @State private var selectedItemFile = ""
    
    @State private var datefrom = ""
    @State private var dateto = ""
    @State private var hasOpenedCamera = false
 
    
    
    var body: some View {
        VStack {
            
            VStack {

               
            }
            .onAppear {

             
                if apiservices.absenMethod=="IN"
                {
                    
                    guard !hasOpenedCamera else { return }

                    hasOpenedCamera = true

                    self.absenMethod = apiservices.absenMethod
                    self.getWatermark()

                    if UIImagePickerController.isSourceTypeAvailable(.camera) {
                        showCamera = true
                    } else {
                        isSimulatorError = true
                    }
                    
                }
                else
                {
                 
                    print("ggggggg")
                    print("keluar\(self.apiservices.timeIN)")
                    
                    
                    if (self.apiservices.timeIN == "--:--:--") {
                        self.apiservices.isError = true
                        self.apiservices.responseMessage = "Belum Absen Masuk"
                        self.apiservices.showAlert = true
                        self.apiservices.messageAlert = "Belum Absen Masuk"
                        
                        
                        
                    } else if (self.apiservices.timeOUT == "--:--:--") {
                      
                        guard !hasOpenedCamera else { return }

                        hasOpenedCamera = true

                        self.absenMethod = apiservices.absenMethod
                        self.getWatermark()

                        if UIImagePickerController.isSourceTypeAvailable(.camera) {
                            showCamera = true
                        } else {
                            isSimulatorError = true
                        }
                        
                    }
                    
                    
                }
 
               
            }
            .sheet(
                
                isPresented: $showCamera,
                    onDismiss: {
                        apiservices.selectedTab = "HOME"
                    }
            ) {

                CameraPicker { data in

                    if let decodedImage = UIImage(data: data) {

                        let markedImage = drawTextOnImage(
                            image: decodedImage,
                            topText: remarkPhoto,
                            bottomText: "Trans Entertainment                Trans Entertainment                Trans Entertainment"
                        )

                        imageSelected = markedImage
                        absenceonline_insert(method: absenMethod)
                        
                        apiservices.selectedTab="HOME"
                        
                    }
                }
                
                .ignoresSafeArea()
            }
        }
        .alert("Informasi", isPresented: $apiservices.showAlert) {
            Button("OK") {
                apiservices.selectedTab = "HOME"
            }
        } message: {
            Text(apiservices.messageAlert)
        }
        
        
       
        
        
        
        //akhir
        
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
}

#Preview {
    AbsenINOUT()
        .environmentObject(ApiServices())
}

