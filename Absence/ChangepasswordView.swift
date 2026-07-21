import SwiftUI

struct ChangepasswordView: View {

    @EnvironmentObject var apiservices: ApiServices
    
    var body: some View {

        ZStack {
            
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                
                VStack(spacing: 18) {
                    
                    
                    
                    profileheader()
                    .padding(.horizontal)
                    
                    EmployeeProfilesView() .padding(.horizontal)
                    AccountInformationCard().padding(.horizontal)
                    
                   
                    
                    
                    
                }
                .padding(.top,20)
                .toolbar(.hidden, for: .navigationBar)
                
                HStack(alignment: .top, spacing: 8) {

                    Image(systemName: "info.circle.fill")
                      
                        .font(.footnote)

                    Text("""
                Password baru minimal 8 karakter, kombinasi huruf besar, huruf kecil & angka. Sistem akan memverifikasi password lama dan mencocokkan konfirmasi sebelum menyimpan perubahan.
                """)
                    .font(.caption2)
                    .foregroundColor(.gray)

                    Spacer()
                }
                .padding(.horizontal)
                .padding(.top)
                
                
                VStack{
                    HStack{

                        Spacer()

                        Image(systemName:"checkmark.circle.fill")

                        Text("Simpan Password Baru")
                            .bold()

                        Spacer()

                    }
                    .foregroundColor(.white)
                    .frame(height:50)
                    .background(Color.orange)
                    .clipShape(RoundedRectangle(cornerRadius:14))
                    .padding(.bottom,80)
                    
                }.padding(.horizontal)
                    .padding(.top)
                
                
            }
        }

    }
    
 

    
    struct profileheader: View {

        private let primaryColor = Color(
            red: 18/255,
            green: 37/255,
            blue: 120/255
        )

        var body: some View {

            VStack(spacing: 16) {

                RoundedRectangle(cornerRadius: 14)
                    .fill(primaryColor)
                    .frame(width: 52, height: 52)
                    .overlay {
                        Image(systemName: "lock.fill")
                            .font(.title3)
                            .foregroundColor(.white)
                    }

                Text("Perbarui password akun Anda secara\nberkala demi keamanan data.")
                    .font(.footnote)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .shadow(
                color: .black.opacity(0.06),
                radius: 8,
                x: 0,
                y: 4
            )
        }
    }

  
  
    struct AccountInformationCard: View {

        @State private var oldPassword = ""
        @State private var newPassword = ""
        @State private var confirmPassword = ""

        @State private var showOldPassword = false
        @State private var showNewPassword = false
        @State private var showConfirmPassword = false

        private let primaryColor = Color(
            red: 18/255,
            green: 37/255,
            blue: 120/255
        )

        var body: some View {

            VStack(alignment: .leading, spacing: 16) {

                SectionTitle(
                    icon: "person.fill",
                    title: "Informasi Akun"
                )

                ReadOnlyField(
                    title: "User",
                    value: "donny.handito"
                )

                PasswordField(
                    title: "Password Lama",
                    text: $oldPassword,
                    isSecure: $showOldPassword
                )

                PasswordField(
                    title: "Password Baru",
                    text: $newPassword,
                    placeholder: "Minimal 8 karakter",
                    isSecure: $showNewPassword
                )

                PasswordField(
                    title: "Ulangi Password Baru",
                    text: $confirmPassword,
                    placeholder: "Ketik ulang password baru",
                    isSecure: $showConfirmPassword
                )

            }
            .padding(20)
            .background(.white)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .shadow(color: .black.opacity(0.05),
                    radius: 8,
                    x: 0,
                    y: 4)
        }
    }
    
    struct ReadOnlyField: View {

        let title: String
        let value: String

        var body: some View {

            VStack(alignment: .leading, spacing: 6) {

                Text(title)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(
                        Color(red: 18/255,
                              green: 37/255,
                              blue: 120/255)
                    )

                Text(value)
                    .font(.footnote)
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 12)
                    .frame(height: 42)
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
    
    struct PasswordField: View {

        let title: String

        @Binding var text: String

        var placeholder: String = ""

        @Binding var isSecure: Bool

        var body: some View {

            VStack(alignment: .leading, spacing: 6) {

                Text(title)
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundColor(
                        Color(red: 18/255,
                              green: 37/255,
                              blue: 120/255)
                    )

                HStack {

                    Group {

                        if isSecure {
                            TextField(placeholder, text: $text)
                        } else {
                            SecureField(placeholder, text: $text)
                        }

                    }
                    .font(.footnote)

                    Button {

                        isSecure.toggle()

                    } label: {

                        Image(systemName: isSecure ? "eye.slash" : "eye")
                            .foregroundColor(.gray)
                    }

                }
                .padding(.horizontal, 12)
                .frame(height: 42)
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
    
    
    
    
    
    
}

#Preview {
    ChangepasswordView()
        .environmentObject(ApiServices())
}
