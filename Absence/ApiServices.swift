import Foundation
import SwiftUICore
import UIKit
import SwiftyJSON

class ApiServices: ObservableObject {
    //model
    @Published var dataCompany : [DataCompany] = []
    @Published var dataImage : [DataImage] = []
    @Published var dataAbsen : [DataAbsen] = []
    @Published var dataHistory : [DataHistory] = []
    
   
    @Published var isLoggedIn = false {
        didSet {
            print("===== isLoggedIn berubah menjadi \(isLoggedIn)")
        }
    }
    
    @Published var isLoading = false
    @Published var LoadingDesc = ""
    @Published var responseMessage = ""
    @Published var secretKey : String = ""
    @Published var apiKey : String = ""
    @Published var token : String = ""
    @Published var companyId = ""
    @Published var password = ""
    @Published var isError = false
    @Published var apkversion = "1.0.1"
    @Published var ibosversion = ""
    @Published var employeeId = ""
    @Published var nik = ""
    //18042303168
    @Published var formType = ""
    @Published var isDebugON = false
    @Published var debugstr = ""
    @Published var isOutYesterdayMessage = false

    @Published var selectedTab = "HOME"
    
    //employe
    @Published var  office_name  = ""
    @Published var  company_name  = ""
    @Published var  employee_type  = ""
    @Published var  company_id  = ""
    @Published var  office_id  = ""
    @Published var  employee_personalid   = ""
    @Published var  employee_name  = ""
    @Published var  employee_dateofbirth   = ""
    @Published var  department_name   = ""
    @Published var  division_name   = ""
    @Published var  employee_id   = ""
    @Published var  employee_gender  = ""
    @Published var  employee_fingerid  = ""
    @Published var year = ""
    @Published var month = ""
    @Published var day = ""
    @Published var absenMethod=""
    
    @Published var latitude = ""
    @Published var longitude = ""
    
    @Published var colorIN : Color = Color.green
    @Published var colorOUT : Color = Color.orange
    
    @Published var timeIN = "--:--:--"
    @Published var timeOUT = "--:--:--"
    @Published var dateNow = ""
    
    @Published var showAlert = false
    @Published var messageAlert = ""
    
    @Published var outYesterday = false
    @Published var shift_samedateout = 0
    @Published var absendateYesterday = ""
    
    @Published var url_api_prod = "https://api-hcm.transentertainment.com/index.php/api/v1/"
    @Published var url_api_dev = "https://api-hcmdev.transentertainment.com/index.php/api/v1/"
    //@Published var url_api_dev = "http://172.16.5.157/api-ci3-dev/index.php/api/v1/"
    
    @Published var url_api = "https://api-hcm.transentertainment.com/index.php/api/v1/"
    
    @Published var imageurl_prod = "https://sso.transentertainment.com/assets/upload/absen/"
    @Published var imageurl_dev = "https://ssodev.transentertainment.com/assets/upload/absen/"
    
    @Published var imageurlabsen = "https://sso.transentertainment.com/assets/upload/absen/"
    
    
    func listCompany(apiname : String) {
        guard let url = URL(string: self.url_api + apiname) else { return }
      
        let timestampWithZ = ISO8601DateFormatter().string(from: Date())
        
        
      
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let body: [String: Any] = ["":""]
        
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        request.setValue(timestampWithZ, forHTTPHeaderField: "TIMESTAMP")
        
        isLoading = true
        
        URLSession.shared.dataTask(with: request) { data, response, error in
             
            
            if let error = error {
               
                return
            }
            
            guard let data = data else { return }
            
            let json = JSON(data)
            let message = json["message"].stringValue
          
            DispatchQueue.main.async {
                self.responseMessage = message
                self.isLoading = false
                if(apiname == "company/show"){
                    self.dataCompany.removeAll()
                } else {
                    self.dataImage.removeAll()
                }
                for (_, subJson):(String, JSON) in json["data"] {
                    let id = subJson["id"].stringValue
                    let name = subJson["name"].stringValue
                    let value = subJson["value"].stringValue
                    if(apiname == "company/show"){
                        self.dataCompany.append(DataCompany(id: id, name: name, value: value))
                    } else {
                        self.dataImage.append(DataImage(id: id, name: name, value: value))
                    }
                    
                }
            }
        }.resume()
        
        
    }
    func getAPIKey() {
        let timestampWithZ = ISO8601DateFormatter().string(from: Date())
        let apiname = "apikey/show"
        print(self.url_api + apiname)
        self.secretKey = generateSignature(secretKey:"transsnow", timestamp: timestampWithZ)
          
        guard let url = URL(string: self.url_api + apiname) else { return }
       
       
        print("apikey\(self.secretKey)")
        print("url lagi\(url)")
        
        
        
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let body: [String: Any] = ["":""]
        
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        request.setValue(self.secretKey, forHTTPHeaderField: "SECRETKEY")
        
        
     
        
        URLSession.shared.dataTask(with: request) { data, response, error in
             
            
            if let error = error {
                print("Error:", error.localizedDescription)
                return
            }
            
            guard let data = data else { return }
            
//            var fetchedPosts: [DataCompany] = []
            
            let json = JSON(data)
            let message = json["message"].stringValue
         
            
       
            DispatchQueue.main.async {
                self.responseMessage = message
                if (json["state"] == true){
                    
                    print("berhasil")
                    self.apiKey = json["data"].stringValue
                
                    self.isError = false
                    self.getToken()
                } else {
                    print("tidak berhasil")
                    self.isError = true
                    self.responseMessage = message
                    self.showAlert = true
                    self.messageAlert = message
                }
            }
        }.resume()
        
        print(  "status masuk\(self.isLoggedIn)" )
    }
    func getToken() {
        let timestampWithZ = ISO8601DateFormatter().string(from: Date())
        let apiname = "token/show"
        
        
        
        guard let url = URL(string: self.url_api + apiname) else { return }
     
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let body: [String: Any] = ["":""]
        
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        request.setValue(self.apiKey, forHTTPHeaderField: "APIKEY")
        request.setValue(timestampWithZ, forHTTPHeaderField: "TIMESTAMP")
        
         
        URLSession.shared.dataTask(with: request) { data, response, error in
             
            
            if let error = error {
                print("Error:", error.localizedDescription)
                return
            }
            
            guard let data = data else { return }
            
//            var fetchedPosts: [DataCompany] = []
            
            let json = JSON(data)
            let message = json["message"].stringValue
          
            
            DispatchQueue.main.async {
                self.responseMessage = message
                if (json["state"] == true){
                    self.token = json["data"].stringValue
                  
                    self.isError = false
                    self.getSetting(setting_id: "apk_version")
                } else {
                    self.isError = true
                    self.responseMessage = message
                    self.isLoading = false
                    self.isLoggedIn = false
                }
            }
        }.resume()
    }
    
    func getTokenv1(completion: @escaping (Bool) -> Void) {

        let timestampWithZ = ISO8601DateFormatter().string(from: Date())
        let apiname = "token/show"

        guard let url = URL(string: self.url_api + apiname) else {
            completion(false)
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        let body: [String: Any] = ["": ""]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        request.setValue(self.apiKey, forHTTPHeaderField: "APIKEY")
        request.setValue(timestampWithZ, forHTTPHeaderField: "TIMESTAMP")

        URLSession.shared.dataTask(with: request) { data, response, error in

            if let error = error {
                print("Error:", error.localizedDescription)
                DispatchQueue.main.async {
                    completion(false)
                }
                return
            }

            guard let data = data else {
                DispatchQueue.main.async {
                    completion(false)
                }
                return
            }

            let json = JSON(data)
            let message = json["message"].stringValue

            print("hasil json token \(json)")
            print("apiKey:", self.apiKey)

            DispatchQueue.main.async {

                self.responseMessage = message

                if json["state"].boolValue {

                    self.token = json["data"].stringValue
                    self.isError = false

                    completion(true)

                } else {

                    self.isError = true
                    self.responseMessage = message
                    self.isLoading = false
                    self.isLoggedIn = false

                    completion(false)
                }
            }

        }.resume()
    }
    
    func getSetting(setting_id: String) {
        let apiname = "setting/show"
        guard let url = URL(string: self.url_api + apiname) else { return }
        
        
        let timestampWithZ = ISO8601DateFormatter().string(from: Date())
        
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        
        request.setValue(timestampWithZ, forHTTPHeaderField: "TIMESTAMP")
        request.setValue(self.apiKey, forHTTPHeaderField: "APIKEY")
        request.setValue(self.token, forHTTPHeaderField: "TOKEN")
        
       
        var components = URLComponents()
        components.queryItems = [URLQueryItem(name: "setting_id", value: setting_id)]
        request.httpBody = components.query?.data(using: .utf8)
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            
            if let error = error {
                print("Error: \(error.localizedDescription)")
                return
            }
            
            guard let data = data else { return }
            
            let json = JSON(data)
            let message = json["message"].stringValue
            let status = json["state"].stringValue
            DispatchQueue.main.async {
                self.responseMessage = message
                //self.ibosversion = json["data"]["setting_value"].stringValue
                
                if (status == "true"){
                    for (_, subJson):(String, JSON) in json["data"] {
                        self.ibosversion = subJson["setting_value"].stringValue
                        //                        print(subJson["setting_value"].stringValue)
                        
                    }
                    
                    
                    if self.ibosversion == self.apkversion {
                        
                        self.getLogin { valid in
                            
                            if valid {
                                print("validd\(self.companyId)")
                                self.isError = false
                                self.getEmployee()
                                
                            
                            }
                        }
                        
                    } else {
                        
                        self.isError = true
                        self.isLoggedIn = false
                        self.responseMessage = "Update Aplikasi Anda"
                        self.isLoading = false
                        self.showAlert = true
                        self.messageAlert = "Update Aplikasi Anda"
                    }
                    
                    
                }
            }
        }.resume()
    }
    
    func getLoginv1(completion: @escaping (Bool) -> Void) {

        let apiname = "absen/loginv1"

        guard let url = URL(string: self.url_api + apiname) else {
            completion(false)
            return
        }
        
        print(url)

        let timestampWithZ = ISO8601DateFormatter().string(from: Date())
        let tsBase64 = timestampWithZ.data(using: .utf8)?.base64EncodedString() ?? ""
        
        let secret = getSecretKeyNoLog()
        print(secret)
        
        print("waktu\(secret)")

        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        request.setValue(secret, forHTTPHeaderField: "SecretKey")


        var components = URLComponents()
        components.queryItems = [
            URLQueryItem(name: "employee_personalid", value: self.employeeId),
            URLQueryItem(name: "password", value: self.password)
        ]

        request.httpBody = components.query?.data(using: .utf8)
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        
        print(self.employeeId)
        print(self.password)
        
        URLSession.shared.dataTask(with: request) { data, response, error in

            DispatchQueue.main.async {
                self.isLoading = false
            }

            if let error = error {
                print(error.localizedDescription)
                DispatchQueue.main.async {
                    completion(false)
                }
                return
            }

            guard let data = data else {
                DispatchQueue.main.async {
                    completion(false)
                }
                return
            }

            let json = JSON(data)
            let status = json["state"].stringValue
            
            print(String(decoding: data, as: UTF8.self))
            
            DispatchQueue.main.async {

                if status == "true" {
                    
                    print("login\(JSON(data))")

                    // Jika data kosong -> login gagal
                    if json["data"].isEmpty {

                        self.isError = true
                        self.isLoggedIn = false
                        self.responseMessage = json["message"].stringValue
                        self.showAlert = true
                        self.messageAlert = json["message"].stringValue

                        completion(false)

                    } else {

                      
                        self.companyId = json["message"].stringValue
                        self.apiKey=json["data"]["api"].stringValue
                        print(self.company_id)   // transsnow

                        completion(true)
                    }

                } else {
                    
                   
                    self.isError = true
                    self.isLoggedIn = false
                    self.responseMessage = "Data Pegawai tidak ditemukan"
                    self.showAlert = true
                    self.messageAlert = "Data Pegawai tidak ditemukan"

                    completion(false)
                }
            }

        }.resume()
    }
    
    
    
    func getLogin(completion: @escaping (Bool) -> Void) {

        let apiname = "absen/login"

        guard let url = URL(string: self.url_api + apiname) else {
            completion(false)
            return
        }

        let timestampWithZ = ISO8601DateFormatter().string(from: Date())
      
        

        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        request.setValue(timestampWithZ, forHTTPHeaderField: "TIMESTAMP")
        request.setValue(self.apiKey, forHTTPHeaderField: "APIKEY")
        request.setValue(self.token, forHTTPHeaderField: "TOKEN")

        var components = URLComponents()
        components.queryItems = [
            URLQueryItem(name: "employee_personalid", value: self.employeeId),
            URLQueryItem(name: "password", value: self.password)
        ]

        request.httpBody = components.query?.data(using: .utf8)
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")

        
        print(self.employeeId)
        print(self.password)
        
        URLSession.shared.dataTask(with: request) { data, response, error in

            DispatchQueue.main.async {
                self.isLoading = false
            }

            if let error = error {
                print(error.localizedDescription)
                DispatchQueue.main.async {
                    completion(false)
                }
                return
            }

            guard let data = data else {
                DispatchQueue.main.async {
                    completion(false)
                }
                return
            }

            let json = JSON(data)
            let status = json["state"].stringValue

            DispatchQueue.main.async {

                if status == "true" {
                    
                    print("login\(JSON(data))")

                    // Jika data kosong -> login gagal
                    if json["data"].isEmpty {

                        self.isError = true
                        self.isLoggedIn = false
                        self.responseMessage = "Salah Password"
                        self.showAlert = true
                        self.messageAlert = "Salah Password"

                        completion(false)

                    } else {

                      
                        self.companyId = json["data"]["company"].stringValue
                            
                        print(self.company_id)   // transsnow

                        completion(true)
                    }

                } else {

                    self.isError = true
                    self.isLoggedIn = false
                    self.responseMessage = "Data Pegawai tidak ditemukan"
                    self.showAlert = true
                    self.messageAlert = "Data Pegawai tidak ditemukan"

                    completion(false)
                }
            }

        }.resume()
    }
    
    
    func getEmployee() {
        let apiname = "employee/show"
        guard let url = URL(string: self.url_api + apiname) else { return }
      
         
        let timestampWithZ = ISO8601DateFormatter().string(from: Date())
         
        let thisYear = Date.now.formatted(Date.FormatStyle().year(.defaultDigits))
        let thisMonth = Date.now.formatted(Date.FormatStyle().month(.defaultDigits))
        let thisDay = Date.now.formatted(Date.FormatStyle().day(.defaultDigits))
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
         
        request.setValue(timestampWithZ, forHTTPHeaderField: "TIMESTAMP")
        request.setValue(self.apiKey, forHTTPHeaderField: "APIKEY")
        request.setValue(self.token, forHTTPHeaderField: "TOKEN")
        
         
        print("nik\(self.self.companyId)")
        
        var components = URLComponents()
        components.queryItems = [URLQueryItem(name: "employee_personalid", value: self.employeeId),URLQueryItem(name: "database_name", value: self.companyId)]
        request.httpBody = components.query?.data(using: .utf8)
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
 

        
        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                self.isLoading = false
            }
            
            if let error = error {
                print("Error: \(error.localizedDescription)")
                return
            }
            
            guard let data = data else { return }
            
             
           
            
            
            let json = JSON(data)
    
            let status = json["state"].stringValue
            DispatchQueue.main.async {
                
                if (status == "true"){
                    for (_, subJson):(String, JSON) in json["data"] {
                        self.office_name = subJson["office_name"].stringValue
                        self.company_name = subJson["company_name"].stringValue
                        self.employee_type = subJson["employee_type"].stringValue
                        self.company_id = subJson["company_id"].stringValue
                        self.office_id = subJson["office_id"].stringValue
                        self.employee_personalid = subJson["employee_personalid"].stringValue
                        self.employee_name = subJson["employee_name"].stringValue
                        self.employee_dateofbirth = subJson["employee_dateofbirth"].stringValue
                        self.department_name = subJson["department_name"].stringValue
                        self.division_name = subJson["division_name"].stringValue
                        self.employee_id = subJson["employee_id"].stringValue
                        self.employee_gender = subJson["employee_gender"].stringValue
                        self.employee_fingerid = subJson["employee_fingerid"].stringValue
//                        print("employee_name : " + self.employee_name) 
                        if (self.employee_type == "EMP"){
//                            print("status login3\(self.isLoggedIn)")
                            self.getEmployeeShift(thisYear : thisYear, thisMonth: thisMonth, thisDay: thisDay)
//                            print("status login2\(self.isLoggedIn)")
                        } else {
                            
                            if (self.formType == "ABSEN") {
                                self.isError = false
                                self.isLoggedIn = true
                                self.isLoading = false
                            } else {
//                                print("status login kesini1\(self.isLoggedIn)")
                                self.isError = true
                                self.isLoggedIn = false
                                self.responseMessage = "Hubungi atasan anda"
                                self.isLoading = false
                                self.showAlert = true
                                self.messageAlert = "Hubungi atasan anda"
                            }
                                
                        }
//                        print("status login kesini\(self.isLoggedIn)")
                        
                    }
                } else {
                  
                    self.isError = true
                    self.isLoggedIn = false
                    self.responseMessage = "Data Pegawai tidak ditemukan"
                    self.isLoading = false
                    self.showAlert = true
                    self.messageAlert = "Data Pegawai tidak ditemukan"
                }
                
               
              
                if !json["data"].isEmpty {
//                    print("mulai process employee")
//                    print("status login1\(self.isLoggedIn)")
                    // self.dataCompany = json["data"].arrayValue.map { DataCompany(json: $0) }
//                    print("Data berhasil didapat: \(json["data"])")
                }
                
                
            }
        }.resume()
    }
    func getEmployeeShift(thisYear : String, thisMonth : String, thisDay : String) {
        let apiname = "employeeshift/show"
        guard let url = URL(string: self.url_api + apiname) else { return }
       
        
        var shift_id = ""
        let timestampWithZ = ISO8601DateFormatter().string(from: Date())
         
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
         
        request.setValue(timestampWithZ, forHTTPHeaderField: "TIMESTAMP")
        request.setValue(self.apiKey, forHTTPHeaderField: "APIKEY")
        request.setValue(self.token, forHTTPHeaderField: "TOKEN")
        
         
        var components = URLComponents()
        components.queryItems = [URLQueryItem(name: "employee_id", value: self.employee_id),URLQueryItem(name: "database_name", value: self.companyId),URLQueryItem(name: "employeeshift_year", value: thisYear),URLQueryItem(name: "employeeshift_month", value: thisMonth)]
        request.httpBody = components.query?.data(using: .utf8)
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
    
        URLSession.shared.dataTask(with: request) { data, response, error in
             
            
            if let error = error {
                print("Error: \(error.localizedDescription)")
                return
            }
            
            guard let data = data else { return }
            
             
            let json = JSON(data)
//            print("Response JSON employee: \(json)")
            
             
            let status = json["state"].stringValue
            DispatchQueue.main.async {
       
                if (status == "true"){
                    self.isError = false
                    self.isLoggedIn = true
                    for (_, subJson):(String, JSON) in json["data"] {
                        shift_id = subJson["employeeshift_\(thisDay)"].stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
                        if (self.outYesterday == false){
                            if (shift_id == "") {
                                print("Anda Belum Memiliki Jadwal Shift Hari ini")
                                self.responseMessage = "Anda Belum Memiliki Jadwal Shift Hari ini"
                                self.isError = true
                                self.isLoggedIn = false
                                self.isLoading = false
                                self.showAlert = true
                                self.messageAlert = "Anda Belum Memiliki Jadwal Shift Hari ini"
                                
                            } else {
                                
                                self.isError = false
                                self.isLoggedIn = true
                                self.isLoading = false
                                self.absen_history()
//                                print("status login4\(self.isLoggedIn)")
                                
                            }
                        } else {
                            if (shift_id == "") {
                                self.isError = true
                                self.responseMessage = "Shift hari sebelum nya (\(thisDay)-\(thisMonth)-\(thisYear)) kosong"
                                self.showAlert = true
                                self.messageAlert = "Shift hari sebelum nya (\(thisDay)-\(thisMonth)-\(thisYear)) kosong"
                                self.colorIN = Color.gray
                                self.colorOUT = Color.gray
                                self.timeIN = "00:00:00"
                                self.timeOUT = "00:00:00"
                            } else {
                                self.getShift(shift_id: shift_id)
                            }
                        }
                        
//                        print("status login5\(self.isLoggedIn)")
                        
                        
                    }
                } else {
                    self.isError = true
                    self.isLoggedIn = false
                    self.responseMessage = "Anda Belum Memiliki Jadwal Shift"
                    self.isLoading = false
                    self.showAlert = true
                    self.messageAlert = "Anda Belum Memiliki Jadwal Shift"
                    self.outYesterday = false
                }
                
                 
                if !json["data"].isEmpty {
                   
                    // self.dataCompany = json["data"].arrayValue.map { DataCompany(json: $0) }
                    //print("Data berhasil didapat: \(json["data"])")
                }
            }
        }.resume()
    }
    
    func getShift(shift_id : String) {
        let apiname = "shift/show"
        guard let url = URL(string: self.url_api + apiname) else { return }
     
        
        var shift_id = ""
        let timestampWithZ = ISO8601DateFormatter().string(from: Date())
         
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
         
        request.setValue(timestampWithZ, forHTTPHeaderField: "TIMESTAMP")
        request.setValue(self.apiKey, forHTTPHeaderField: "APIKEY")
        request.setValue(self.token, forHTTPHeaderField: "TOKEN")
        
         
        var components = URLComponents()
        components.queryItems = [URLQueryItem(name: "employee_id", value: self.employee_id),URLQueryItem(name: "database_name", value: self.companyId),URLQueryItem(name: "shift_id", value: shift_id)]
        request.httpBody = components.query?.data(using: .utf8)
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
         
        
        URLSession.shared.dataTask(with: request) { data, response, error in
             
            
            if let error = error {
                print("Error: \(error.localizedDescription)")
                return
            }
            
            guard let data = data else { return }
            
             
            let json = JSON(data)
   
            
             
            let status = json["state"].stringValue
            DispatchQueue.main.async {
                
                if (status == "true"){
                    self.isError = false
                    for (_, subJson):(String, JSON) in json["data"] {
                        self.shift_samedateout = subJson["shift_samedateout"].intValue
                    }
                } else {
                    self.shift_samedateout = 0
                }
                
                 
                if !json["data"].isEmpty {
                    // self.dataCompany = json["data"].arrayValue.map { DataCompany(json: $0) }
                    //print("Data berhasil didapat: \(json["data"])")
                }
            }
        }.resume()
    }

    func absen_history() {
        var apiname = ""
        self.isLoading = true
        if(self.formType == "ABSEN") {
            apiname = "absen/showabsen"
        } else if(self.formType == "CUTI"){
            apiname = "absen/showcuti"
        } else if(self.formType=="SAKIT"){
            apiname = "absen/showsakit_izin"
        }
        guard let url = URL(string: self.url_api + apiname) else { return }
      
     
        
         
        let timestampWithZ = ISO8601DateFormatter().string(from: Date())
        
        let dateformatter = DateFormatter()
        dateformatter.dateFormat = "yyyy-MM-dd"
        self.dateNow = dateformatter.string(from: Date())
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        var irow : Int = 0
        
         
        request.setValue(timestampWithZ, forHTTPHeaderField: "TIMESTAMP")
        request.setValue(self.apiKey, forHTTPHeaderField: "APIKEY")
        request.setValue(self.token, forHTTPHeaderField: "TOKEN")
        
         
        var components = URLComponents()
        components.queryItems = [URLQueryItem(name: "employee_fingerid", value: self.employee_fingerid),URLQueryItem(name: "database_name", value: self.companyId)]
        request.httpBody = components.query?.data(using: .utf8)
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
         
        URLSession.shared.dataTask(with: request) { data, response, error in
              
            if let error = error {
                print("Error: \(error.localizedDescription)")
                return
            }
            
            guard let data = data else { return }
            
             
            let json = JSON(data)
     
          
          
            
            let status = json["state"].stringValue
            let message = json["message"].stringValue
            
            
            DispatchQueue.main.async {
                
                self.dataAbsen.removeAll()
                self.dataHistory.removeAll()
                
                if (status == "true"){
                    self.isError = false
                    self.isLoading = false
                    for (_, subJson):(String, JSON) in json["data"] {
                        irow += 1
                        let absence_id = subJson["absence_id"].stringValue
                        let absence_date = subJson["absence_date"].stringValue
                        let absence_imagein = subJson["absence_imagein"].stringValue
                        let absence_imageout = subJson["absence_imageout"].stringValue
                        let absence_longin = subJson["absence_longin"].stringValue
                        let absence_latin = subJson["absence_latin"].stringValue
                        let absence_longout = subJson["absence_longout"].stringValue
                        let absence_latout = subJson["absence_latout"].stringValue
                        let absence_deviceinfo = subJson["absence_deviceinfo"].stringValue
                        let absence_method = subJson["absence_method"].stringValue
                        let absence_dateend = subJson["absence_dateend"].stringValue
                        let absence_description = subJson["absence_description"].stringValue
                        let absence_remark = subJson["absence_remark"].stringValue
                        let absence_reason = subJson["absence_reason"].stringValue
                        let absence_code = subJson["absence_code"].stringValue
                        let absence_oin = subJson["absence_oin"].stringValue
                        let absence_oout = subJson["absence_oout"].stringValue
                        let dateabsen = subJson["dateabsen"].stringValue
                        var absence_status = ""
                        var absence_time = ""
                        var absence_image = ""
                        if (absence_code == "H") {
                            if (absence_method == "OUT"){
                                absence_status = ""
                            } else {
                                absence_status = "Hadir"
                            }
                            
                        } else if (absence_code == "HL") {
                            if (absence_method == "OUT"){
                                absence_status = ""
                            } else {
                                absence_status = "Hadir Terlambat"
                            }
                            
                        } else if (absence_code == "C") {
                            absence_status = "CUTI"
                        } else if (absence_code == "S") {
                            absence_status = "SAKIT"
                        } else if (absence_code == "PH") {
                            absence_status = "Pengganti Hari"
                        } else {
                            absence_status = absence_code
                        }
                        if (absence_method=="IN"){
                            absence_time = absence_oin
                            absence_image = self.imageurlabsen+absence_imagein
                        } else if (absence_method=="OUT") {
                            absence_time = absence_oout
                            absence_image = self.imageurlabsen+absence_imageout
                        } else {
                            absence_time = "00:00:00"
                            absence_image = self.imageurlabsen+absence_imagein
                        }
                        
                  
                        self.dataAbsen.append(DataAbsen(absence_id: absence_id, absence_date: absence_date, absence_time: absence_time, absence_imagein: absence_imagein, absence_imageout: absence_imageout, absence_longin: absence_longin, absence_latin: absence_latin, absence_longout: absence_longout, absence_latout: absence_latout, absence_deviceinfo: absence_deviceinfo, absence_method: absence_method, absence_dateend: absence_dateend, absence_description: absence_description, absence_remark: absence_remark,absence_reason: absence_reason,absence_code: absence_code,absence_status: absence_status,absence_oin: absence_oin,absence_oout: absence_oout,absence_image: absence_image,dateabsen: dateabsen))
                        
                        self.dataHistory.append(DataHistory(tanggal: absence_date, jam : absence_time, method: absence_method, code: absence_code, status: absence_status, image: absence_image, reason: absence_reason,dateabsen : dateabsen))
                        
                        
                        if(irow==1){
                            if (self.formType=="ABSEN") {
                                
//                                print("line 707\(absence_oin)")
                                
                                self.cekAbsenceNow(absenceDate: String(absence_date.prefix(10)), timeIn: absence_oin, timeOut: absence_oout, method: absence_method)
                            }
                        }
                        
                    }
                } else {
                    self.isError = true
                    self.responseMessage = message
                    self.isLoading = false
                }
                
                 
                if !json["data"].isEmpty {
                    // self.dataCompany = json["data"].arrayValue.map { DataCompany(json: $0) }
                    //print("Data berhasil didapat: \(json["data"])")
                }
            }
        }.resume()
    }
    
    
    func absen_insert(imagename : String, method : String, remark : String, datefrom : String, dateto : String, image: UIImage? = nil,completion: ((Bool, String) -> Void)? = nil) {
        let apiname = "absen/insert"
        self.isLoading = true
        guard let url = URL(string: self.url_api + apiname) else { return }
     
        
        var absen_datefrom = datefrom
        var absen_dateto = dateto
        
        let timestampWithZ = ISO8601DateFormatter().string(from: Date())
        
        let timeformatter = DateFormatter()
        timeformatter.dateFormat = "HH:mm:ss"
        var times = timeformatter.string(from: Date())
        
        let dateformatter = DateFormatter()
        dateformatter.dateFormat = "yyyy-MM-dd"
        let dates = dateformatter.string(from: Date())
        
        let device_name = UIDevice.current.name + " " + UIDevice.current.systemName
        let listcompany_id = ""
        
        if (self.formType == "ABSEN"){
            absen_datefrom = dates
            absen_dateto = dates
        }
        if (method == "OUT"){
            if (self.outYesterday == true){
                absen_datefrom = self.absendateYesterday
                absen_dateto = self.absendateYesterday
                if(self.shift_samedateout == 0){
                    times = "23:59:59"
                }
            }
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
         
        request.setValue(timestampWithZ, forHTTPHeaderField: "TIMESTAMP")
        request.setValue(self.apiKey, forHTTPHeaderField: "APIKEY")
        request.setValue(self.token, forHTTPHeaderField: "TOKEN")
        
         
        var components = URLComponents()
        components.queryItems = [URLQueryItem(name: "employee_id", value: self.employee_id),
                                 URLQueryItem(name: "database_name", value: self.companyId),
                                 URLQueryItem(name: "listcompany_id", value: listcompany_id),
                                 URLQueryItem(name: "company_id", value: self.company_id),
                                 URLQueryItem(name: "office_id", value: self.office_id),
                                 URLQueryItem(name: "employee_personalid", value: self.employee_personalid),
                                 URLQueryItem(name: "employee_fingerid", value: self.employee_fingerid),
                                 URLQueryItem(name: "employee_name", value: self.employee_name),
                                 URLQueryItem(name: "absence_method", value: method),
                                 URLQueryItem(name: "absence_time", value: times),
                                 URLQueryItem(name: "absence_date", value: absen_datefrom),
                                 URLQueryItem(name: "absence_image", value: imagename + ".jpg"),
                                 URLQueryItem(name: "absence_description", value: "ONLINE - Absence from IOS Mobile Application"),
                                 URLQueryItem(name: "employee_type", value: self.employee_type),
                                 URLQueryItem(name: "absence_remark", value: remark),
                                 URLQueryItem(name: "absence_dateend", value: absen_dateto),
                                 URLQueryItem(name: "absence_long", value: self.longitude),
                                 URLQueryItem(name: "absence_lat", value: self.latitude),
                                 URLQueryItem(name: "absence_deviceinfo", value: device_name),
                                 URLQueryItem(name: "created_by", value: "IOS MOBILE APPS")
                                 
        ]
        
        request.httpBody = components.query?.data(using: .utf8)
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
         
        URLSession.shared.dataTask(with: request) { data, response, error in
              
            if let error = error {
                print("Error: \(error.localizedDescription)")
                return
            }
            
            guard let data = data else { return }
            
            
            if let response = response as? HTTPURLResponse {
                print("Status Code:", response.statusCode)
            }

          
            
            
             
            let json = JSON(data)
         
            
            let status = json["state"].stringValue
            let message = json["message"].stringValue
            
            DispatchQueue.main.async {

                if status == "true" {
//                    print("status simpan: \(status)")
                    

                    if self.formType != "CUTI" {

                        if let image = image {
                            self.responseMessage = "Upload Photo.."
                            self.uploadImage(image: image, fileName: imagename)
                        } else {
                            self.isLoading = false
                        }

                    } else {
                        // CUTI, tidak upload foto
                        self.isLoading = false
                    }

                    completion?(true, message)

                } else {

                    self.isLoading = false
                    self.responseMessage = message
                    completion?(false, message)

                }
            }
        }.resume()
    }
    
     
    func uploadImage(image: UIImage, fileName: String) {
        let apiname = "uploadgambar/upload"
         
        guard let url = URL(string: self.url_api + apiname) else { return }
       
        let timestampWithZ = ISO8601DateFormatter().string(from: Date())
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
         
        
        request.setValue(timestampWithZ, forHTTPHeaderField: "TIMESTAMP")
        request.setValue(self.apiKey, forHTTPHeaderField: "APIKEY")
        request.setValue(self.token, forHTTPHeaderField: "TOKEN")
        
        // 2. Setup Multipart Boundary
        let boundary = "Boundary-\(UUID().uuidString)"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        // 3. Create Body
        let imageData = image.jpegData(compressionQuality: 0.2)!
        var body = Data()
        
        // Form field "file"
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"\(fileName).jpg\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        body.append(imageData)
        body.append("\r\n".data(using: .utf8)!)
        
        // Form field "filename"
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"filename\"\r\n\r\n".data(using: .utf8)!)
        body.append("\(fileName)\r\n".data(using: .utf8)!)
        
        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        
        // 4. Send Request
        URLSession.shared.uploadTask(with: request, from: body) { data, response, error in
            
            guard let data = data else { return }
            
            // 5. SwiftyJSON Parsing
            let json = JSON(data)
       
            
            let status = json["status"].stringValue
            let message = json["message"].stringValue
            
            DispatchQueue.main.async {
                // Sembunyikan Loading / Handle Response mirip whenComplete & catchError
                if let error = error {
                    print("Error: \(error.localizedDescription)")
                    return
                }
                if (status == "success"){
//                    print("Upload Berhasil")
                    self.isError = true
                    self.responseMessage = "Load History..."
                } else {
                    self.isError = true
                    self.responseMessage = message
                }
                
                self.absen_history()
                
                //self.getdata()
            }
        }.resume()
    }
    func cekAbsenceNow(absenceDate : String, timeIn : String, timeOut : String, method : String){
        let dateformatter = DateFormatter()
        dateformatter.dateFormat = "yyyy-MM-dd"
        let dateNow = dateformatter.string(from: Date())
        let dateYesterday = reformatDate(input: absenceDate)
        //let shortDate = String(absenceDate.prefix(10))
        
        var absenyear = absenceDate.prefix(4)          // "2026"
        var absenmonth = absenceDate.prefix(7).suffix(2) // "01"
        
    
        
        var absenday = absenceDate.suffix(2)           // "23"
        var formatted = "\(absenday)-\(absenmonth)-\(absenyear)" // "23-01-2026"
        
        self.timeIN = "--:--:--"
        self.colorIN = Color.green
        self.timeOUT = "--:--:--"
        self.colorOUT = Color.orange
        self.outYesterday = false
       

        if(dateNow == absenceDate){
//            print("sudah ada absen")
            if (timeIn != "") {
                self.timeIN = timeIn
                self.colorIN = Color.gray
            }
            if (timeOut != "") {
                self.timeOUT = timeOut
                self.colorOUT = Color.gray
            }
            
        } else {
            //jika hari ini blm absen
           
            if (timeIn != "" && timeOut == "") {
                self.timeIN = timeIn
                self.colorIN = Color.gray
                self.showAlert = false
                self.messageAlert = "Anda belum melakukan absen keluar kemarin (\(dateYesterday)), segera lakukan absen keluar dahulu"
                self.isError = true
                self.responseMessage = "Anda belum melakukan absen keluar kemarin (\(dateYesterday)), segera lakukan absen keluar dahulu"
                self.outYesterday = true
                self.isOutYesterdayMessage = true
                self.absendateYesterday = absenceDate
                if (self.employee_type == "EMP") {
                 
                    
                    let formatter = DateFormatter()
                    formatter.dateFormat = "yyyy-MM-dd"

                    let month = Int(absenceDate.split(separator: "-")[1]) ?? 0
                    
                    
                    getEmployeeShift(thisYear: String(absenyear), thisMonth: String(month), thisDay: String(absenday))
                }
            }
        }
    }
    func reformatDate(input: String) -> String {
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd"
        
        if let date = inputFormatter.date(from: input) {
            let outputFormatter = DateFormatter()
            outputFormatter.dateFormat = "dd-MM-yyyy"
            return outputFormatter.string(from: date)
        }
        
        return input
    }
    func generateSignature( secretKey: String,timestamp: String) -> String {
         
        let headerDict = ["typ": "API", "alg": "SHA256"]
        
         
        guard let headerJsonData = try? JSONSerialization.data(withJSONObject: headerDict),
              let headerBase64 = String(data: headerJsonData, encoding: .utf8)?.data(using: .utf8)?.base64EncodedString() else {
            return ""
        }
        
         
        let payloadBase64 = secretKey.data(using: .utf8)?.base64EncodedString() ?? ""
        
         
        let tsBase64 = timestamp.data(using: .utf8)?.base64EncodedString() ?? ""
        
         
        let combinedSecretKey = "\(headerBase64).\(payloadBase64).\(tsBase64)"
        
         
        let finalSignature = combinedSecretKey.data(using: .utf8)?.base64EncodedString() ?? ""
        
        return finalSignature
    }
    
    func logout() {

        selectedTab = "HOME"

        isLoggedIn = false

        token = ""
        apiKey = ""

        employee_id = ""
        employee_fingerid = ""
        employee_name = ""

        dataHistory.removeAll()
        dataAbsen.removeAll()

        showAlert = false
        isLoading = false
    }
    
}



func getSecretKeyNoLog() -> String {

    let headerDict = ["typ": "API", "alg": "SHA256"]
    guard let headerData = try? JSONEncoder().encode(headerDict) else { return "" }
    let headerBase64 = headerData.base64EncodedString()
    
    
    let formatter = ISO8601DateFormatter()
    formatter.formatOptions = [.withInternetDateTime]
    let timestampStr = formatter.string(from: Date())
    
    let timestampBase64 = Data(timestampStr.utf8).base64EncodedString()
    print("timestamp : \(timestampBase64)")
    
    //let timestampWithZ = ISO8601DateFormatter().string(from: Date())
    
    
    let randomHex = generateRandomHexString(length: 20)
    let payloadBase64 = Data(randomHex.utf8).base64EncodedString()
    
    
    let combined = "\(headerBase64).\(timestampBase64).\(payloadBase64)"
    let finalToken = Data(combined.utf8).base64EncodedString()
    

    return finalToken
}


func generateRandomHexString(length: Int) -> String {
    let letters = "0123456789abcdef"
    return String((0..<length).map { _ in letters.randomElement()! })
}

