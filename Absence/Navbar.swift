import SwiftUI


struct MainView: View {

    @EnvironmentObject var apiservices: ApiServices
    @State private var showLeaveMenu = false
    @State private var showProfileMenu = false

    var body: some View {
        
       

        ZStack(alignment: .bottom) {

            Group {
                switch apiservices.selectedTab {

                case "HOME":
                  
                    HomeView()

                case "APPROVAL":
                    ApprovalView()

                case "TRIP":
                    TripView()

                case "ABSEN":
                    AbsenINOUT()
                case "CUTI":
                    
                    LeaveView()
                case "IZIN":
                    IzinView()
                case "SAKIT":
                    SakitView()
                case "PH":
                    GantihariView()
                case "ACCOUNT":
                    ProfileView()
                case "CHANGEPASSWORD":
                    ChangepasswordView()
                    
                case "LOGIN":
                    
                     LoginView()

                default:
                    HomeView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .onAppear {
            print("MainView onAppear")
        }
        
    }
}


struct HeaderBar: View {
    @EnvironmentObject var apiservices: ApiServices
    
     

      var initials: String {
          let words = self.apiservices.employee_name.split(separator: " ")
          return words.prefix(2).compactMap { $0.first }.map(String.init).joined()
      }
    
    var body: some View {

        HStack {

            Circle()
                .fill(.orange)
                .frame(width: 45, height: 45)
                .overlay(
                    Text(initials)
                        .foregroundColor(.white)
                        .bold()
                )

            VStack(alignment: .leading, spacing: 3) {

                Text("Halo, " + self.apiservices.employee_name)
                    .foregroundColor(.white)
                    .bold()

                Text("\(apiservices.office_name) - \(apiservices.division_name)")
                    .foregroundColor(.white.opacity(0.8))
                    .font(.caption)
            }

            Spacer()

            Button {

            } label: {
                Image(systemName: "bell.fill")
                    .foregroundColor(.white)
                    .font(.title3)
            }
        }
        .padding(.horizontal)
        .frame(maxWidth: .infinity)
        .frame(height: 95)
        .background(
            Color(red: 14/255,
                  green: 35/255,
                  blue: 120/255)
        )
        .shadow(color: .black.opacity(0.15), radius: 5)
    }
}


struct BottomBar: View {

    @EnvironmentObject var apiservices: ApiServices

    @Binding var showLeaveMenu: Bool
    @Binding var showProfileMenu: Bool

    var body: some View {

        HStack {

            Button {
                withAnimation(.spring()) {
                       showLeaveMenu = false
                       showProfileMenu = false
                   }

                   apiservices.selectedTab = "HOME"
                
            } label: {
                MenuItem(icon: "house.fill", title: "Home",isSelected: apiservices.selectedTab == "HOME").bold()
                
              
            }

            
           
            
            
            Spacer()

            Button {
                withAnimation(.spring()) {
                       showLeaveMenu = false
                       showProfileMenu = false
                   }

                apiservices.selectedTab = "APPROVAL"
            } label: {
                MenuItem(icon: "checkmark.square.fill", title: "Approval",isSelected: apiservices.selectedTab == "APPROVAL") .bold()
            }.disabled(true)

            Spacer()

            Button {
                withAnimation(.spring()) {
                    showProfileMenu = false
                    showLeaveMenu.toggle()
                }
            } label: {
                MenuItem(icon: "calendar", title: "Leave",isSelected: apiservices.selectedTab == "LEAVE").bold()
            }

            Spacer()

            Button {
                withAnimation(.spring()) {
                       showLeaveMenu = false
                       showProfileMenu = false
                   }

                apiservices.selectedTab = "TRIP"
            } label: {
                MenuItem(icon: "briefcase.fill", title: "Trips",isSelected: apiservices.selectedTab == "TRIP").bold()
            }.disabled(true)

            Spacer()

            Button {
                withAnimation(.spring()) {
                    showLeaveMenu = false
                    showProfileMenu.toggle()
                }
            } label: {
                MenuItem(icon: "person.fill", title: "Profile",isSelected: apiservices.selectedTab == "PROFILE")
            }
        }
        .padding(.horizontal, 25)
            .padding(.top, 10)
            .padding(.bottom, 10)
            .frame(maxWidth: .infinity)
            .background(.white)
            .shadow(color: .black.opacity(0.08), radius: 5)
            .ignoresSafeArea(.container, edges: .bottom)
    }
}

struct MenuItem: View {

    var icon: String
    var title: String
    var isSelected: Bool = false

    var body: some View {

        VStack(spacing: 5) {

            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(isSelected ? .orange : .gray)

            Text(title)
                .font(.caption2)
                .fontWeight(.bold)
                .foregroundColor(isSelected ? .orange : .gray)
        }
    }
}


struct LeavePopup: View {

    @Binding var showLeaveMenu: Bool

    var body: some View {

        VStack(alignment: .leading, spacing: 18) {

            LeaveItem(
                showLeaveMenu: $showLeaveMenu,
                color: .purple,
                icon: "briefcase.fill",
                title: "Cuti",
                menu: "CUTI"
               
            )

            LeaveItem(
                showLeaveMenu: $showLeaveMenu,
                color: .red,
                icon: "cross.case.fill",
                title: "Cuti Sakit",
                menu: "SAKIT"
                
            )

            LeaveItem(
                showLeaveMenu: $showLeaveMenu,
                color: .orange,
                icon: "doc.fill",
                title: "Izin",
                menu: "IZIN"
                
            )

            LeaveItem(
                showLeaveMenu: $showLeaveMenu,
                color: .purple,
                icon: "moon.fill",
                title: "Pengganti Hari",
                menu: "PH"
                
            )

        }
        .padding()
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(radius: 10)
        .overlay(alignment: .bottom) {

            Triangle()
                .fill(.white)
                .frame(width: 22, height: 12)
                .offset(y: 12)
        }
    }
}

struct LeaveItem: View {

    @EnvironmentObject var apiservices: ApiServices

    @Binding var showLeaveMenu: Bool

    var color: Color
    var icon: String
    var title: String
    var menu: String

    var body: some View {

        HStack(spacing: 15) {

            RoundedRectangle(cornerRadius: 8)
                .fill(color)
                .frame(width: 20, height: 20)
                .overlay {
                    Image(systemName: icon)
                        .foregroundColor(.white)
                        .font(.caption)
                }

            Text(title)
                .font(.footnote)
            Spacer()
        }
        .contentShape(Rectangle()) // seluruh baris bisa ditekan
        .onTapGesture {

            apiservices.selectedTab = menu

            withAnimation {
                showLeaveMenu = false
            }
        }
    }
}

struct Triangle: Shape {

    func path(in rect:CGRect)->Path{

        var path = Path()

        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.closeSubpath()

        return path

    }

}



//profile

struct ProfilePopup: View {
    @EnvironmentObject var apiservices: ApiServices
    @Binding var showProfileMenu: Bool
    var myAccount: () -> Void = {}
    var changePassword: () -> Void = {}
    var logout: () -> Void = {}

    var body: some View {

        VStack(alignment: .leading, spacing: 18) {


            
            Button {

                showProfileMenu = false
                apiservices.selectedTab = "ACCOUNT"

            } label: {

                ProfileItem(
                    showProfileMenu: $showProfileMenu,
                    color: Color(red: 25/255, green: 50/255, blue: 140/255),
                    icon: "person.fill",
                    title: "My Account",
                    textColor: .red,
                    menu: "ACCOUNT"
                )

            }.buttonStyle(.plain)
            
            

    
            
            Button {

                showProfileMenu = false
                apiservices.selectedTab = "CHANGEPASSWORD"

            } label: {

                ProfileItem(
                    showProfileMenu: $showProfileMenu,
                    color: Color(red: 25/255, green: 50/255, blue: 140/255),
                    icon: "lock.fill",
                    title: "Change Password",
                    textColor: .red,
                    menu: "CHANGEPASSWORD"
                )

            }.buttonStyle(.plain)
            
            

            Divider()

            Button {

                showProfileMenu = false

                apiservices.logout()

            } label: {

                ProfileItem(
                    showProfileMenu: $showProfileMenu,
                    color: .red,
                    icon: "rectangle.portrait.and.arrow.right",
                    title: "Logout",
                    textColor: .red,
                    menu: "LOGIN"
                )

            }
        }
        .padding()
        .frame(width: 220)
        .background(.white)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .shadow(color: .black.opacity(0.15), radius: 8)
        .overlay(alignment: .bottomTrailing) {

            Triangle()
                .fill(.white)
                .frame(width: 20, height: 12)
                .rotationEffect(.degrees(180))
                .offset(x: -18, y: 10)

        }

    }
}


struct ProfileItem: View {

    @Binding var showProfileMenu: Bool

    var color: Color
    var icon: String
    var title: String
    var textColor: Color = .black
    var menu: String

    var body: some View {

        HStack(spacing: 14) {

            RoundedRectangle(cornerRadius: 8)
                .fill(color)
                .frame(width: 20, height: 20)
                .overlay {
                    Image(systemName: icon)
                        .foregroundColor(.white)
                }

            Text(title)

            Spacer()
        }
    }
}






