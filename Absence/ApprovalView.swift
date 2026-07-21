import SwiftUI

struct ApprovalView: View {
    @EnvironmentObject var apiservices: ApiServices
   

    var body: some View {
        
        
        ZStack {
            
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                
                VStack(spacing: 18) {
                    
                    HStack(alignment: .top, spacing: 10) {
                        
                        Image(systemName: "info.circle.fill")
                            .font(.footnote)
                            .foregroundColor(Color(
                                red: 18/255,
                                green: 37/255,
                                blue: 120/255
                            ))
                        
                        Text("""
                    Di sini Anda dapat memantau status pengajuan cuti, sakit, izin perjalanan dinas, dan koreksi absensi. Tekuk kartu untuk melihat komentar atau dokumen.
                    """)
                        .font(.caption)
                        .foregroundColor(.gray)
                        
                        Spacer()
                    }
                    .padding(10)
                    .background(Color(red: 245/255,
                                      green: 247/255,
                                      blue: 252/255))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    
                
                    ApprovalCard(type:"PERMISSION LEAVE",status:"Pending"
                    ).padding(.horizontal)
                    
                    
                    ApprovalCard(type:"SICK LEAVE",status:"Pending"
                    ).padding(.horizontal)
                    
                }
                .padding(.top,20)
                .toolbar(.hidden, for: .navigationBar)
                
            }
        }
        
        
       

    }
    
    
    struct ApprovalCard: View {
        @EnvironmentObject var apiservices: ApiServices
        var type:String
        var status:String

        var body: some View {

            
            HStack(alignment: .top) {

                VStack(alignment: .leading, spacing: 5) {
                    
                    

                    Text(type)
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(Color(red: 16/255,
                                               green: 39/255,
                                               blue: 112/255))

                    HStack(spacing: 4) {
                        Text("Subject:")
                            .foregroundColor(.black)

                        Text("Sakit")
                            .foregroundColor(.black)
                    }
                    .font(.subheadline)

                    Text("Submitted by: \(self.apiservices.employee_name)")
                        .font(.caption)
                        .foregroundColor(.gray)

                    Text("(\(self.apiservices.employee_id))")
                        .font(.caption)
                        .foregroundColor(.gray)

                }

                Spacer()

                StatusBadge(status: status)
            }
            .padding()
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .shadow(color: .gray.opacity(0.18),
                    radius: 8,
                    x: 0,
                    y: 4)
        }
    }
    
    
    struct StatusBadge: View {

        let status: String

        var body: some View {

            Text(status)
                .font(.subheadline)
                .fontWeight(.bold)
                .foregroundColor(.orange)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    Color.orange.opacity(0.15)
                )
                .clipShape(Capsule())
        }
    }
    
    
    
   

}





#Preview {
    ApprovalView()
        .environmentObject(ApiServices())
}
