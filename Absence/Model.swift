import Foundation
import SwiftUI

struct DataCompany : Identifiable {
    let id : String
    let name : String
    let value : String 
}

struct DataImage : Identifiable {
    let id : String
    let name : String
    let value : String
}
struct DataKaryawan : Codable {
    let office_name : String
    let company_name : String
    let employee_type : String
    let company_id : String
    let office_id : String
    let employee_personalid : String
    let employee_name : String
    let employee_dateofbirth : String
    let department_name : String
    let division_name : String
    let employee_id : String
    let employee_gender : String
    let employee_fingerid : String
    
}
struct DataAbsen : Codable {
    let absence_id : String
    let absence_date : String
    let absence_time : String
    let absence_imagein : String
    let absence_imageout : String
    let absence_longin : String
    let absence_latin : String
    let absence_longout : String
    let absence_latout : String
    let absence_deviceinfo : String
    let absence_method : String
    let absence_dateend : String
    let absence_description : String
    let absence_remark : String
    let absence_reason : String
    let absence_code : String
    let absence_status : String
    let absence_oin : String
    let absence_oout : String
    let absence_image : String
    let dateabsen : String
}

struct DataHistory:  Identifiable {
    let id = UUID()
    let tanggal : String
    let jam : String
    let method : String
    let code : String
    let status : String
    let image : String
    let reason : String
    let dateabsen : String
}
