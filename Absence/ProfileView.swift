import SwiftUI

struct ProfileView: View {

    @EnvironmentObject var apiservices: ApiServices
    
    var body: some View {

        ZStack {
            
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                
                VStack(spacing: 18) {
                    
                    
                    
                    profileheader(
                        name: self.apiservices.employee_name,
                        position: apiservices.division_name,
                        office: apiservices.office_name
                    )
                    .padding(.horizontal)
                    
                    EmployeeProfilesView() .padding(.horizontal)
                    UpdatePhotoSection().padding(.horizontal)
                    
                    
                    
                }
                .padding(.top,20)
                .toolbar(.hidden, for: .navigationBar)
                
            }
        }

    }
    
 

    struct UpdatePhotoSection: View {

        private let primaryColor = Color(
            red: 18/255,
            green: 37/255,
            blue: 120/255
        )

        var body: some View {

            VStack(spacing: 16) {

                // Informasi
                HStack(alignment: .top, spacing: 10) {

                    Image(systemName: "info.circle.fill")
                        .font(.footnote)
                        .foregroundColor(primaryColor)

                    Text("""
                    Data ditampilkan dalam mode baca (read-only). Perubahan data pribadi mengikuti kebijakan perusahaan melalui HR.
                    """)
                    .font(.caption)
                    .foregroundColor(.gray)

                    Spacer()
                }
                .padding(12)
                .background(Color(red: 245/255,
                                  green: 247/255,
                                  blue: 252/255))
                .clipShape(RoundedRectangle(cornerRadius: 12))

                // Tombol
                Button {

                    print("Perbarui Foto Profil")

                } label: {

                    HStack(spacing: 8) {

                        Image(systemName: "pencil")
                            .font(.subheadline)

                        Text("Perbarui Foto Profil")
                            .font(.headline)
                            .fontWeight(.semibold)
                    }
                    .foregroundColor(primaryColor)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(primaryColor, lineWidth: 1.5)
                    )
                }
                .buttonStyle(.plain)

            }
            .padding(.bottom,80)
        }
    }
    
  
    struct profileheader: View {
        @EnvironmentObject var apiservices: ApiServices
        
        let name: String
          let position: String
          let office: String

          var initials: String {
              let words = name.split(separator: " ")
              return words.prefix(2).compactMap { $0.first }.map(String.init).joined()
          }
        
        var body: some View {

            VStack(spacing: 10) {

                       ZStack(alignment: .bottomTrailing) {

                           Circle()
                               .fill(
                                   LinearGradient(
                                       colors: [
                                           Color(red: 27/255, green: 34/255, blue: 120/255),
                                           Color(red: 74/255, green: 20/255, blue: 140/255)
                                       ],
                                       startPoint: .topLeading,
                                       endPoint: .bottomTrailing
                                   )
                               )
                               .frame(width: 78, height: 78,alignment: .center)

                           Text(initials)
                               .font(.title)
                               .fontWeight(.bold)
                               .foregroundColor(.white)
                               .frame(width: 78, height: 78,alignment: .center)

                           Circle()
                               .fill(Color.orange)
                               .frame(width: 22, height: 22)
                               .overlay {
                                   Image(systemName: "camera.fill")
                                       .font(.caption2)
                                       .foregroundColor(.white)
                               }
                               .overlay(
                                   Circle()
                                       .stroke(.white, lineWidth: 2)
                               )
                       }

                       VStack(spacing: 3) {

                           Text(name)
                               .font(.headline)
                               .fontWeight(.bold)
                               .foregroundColor(
                                   Color(
                                       red: 18/255,
                                       green: 37/255,
                                       blue: 120/255
                                   )
                               )

                           Text("\(position) · \(office)")
                               .font(.footnote)
                               .foregroundColor(.gray)
                       }

                   }
                   .frame(maxWidth: .infinity)
                   .padding(.vertical, 20)
                   .background(Color.white)
                   .clipShape(RoundedRectangle(cornerRadius: 20))
                   .shadow(color: .black.opacity(0.09),
                           radius: 9,
                           x: 0,
                           y: 4)
        }
        
        
        
        
    }
    
    
    
    
    
    
    
    
}

#Preview {
    ProfileView()
        .environmentObject(ApiServices())
}
