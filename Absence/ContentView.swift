import SwiftUI

struct ContentView: View {
    @EnvironmentObject var apiservices : ApiServices
    @State private var selectedCompany = ""
    @State private var CompanyValue = ""
    @State private var nik = ""
    @State private var showLeaveMenu = false
    @State private var showProfileMenu = false
    
    let imageurl = "https://sso.transentertainment.com/assets/upload/slides/"
    let banner = "banner1.jpg"

    var body: some View {

        NavigationStack {

            ZStack(alignment: .bottom) {

                
                if apiservices.isLoggedIn {
                  
                   MainView()
                        .padding(.top, 95)
                        .onAppear {
                                   apiservices.selectedTab = "HOME"
                            print(  "status masuk 1\(self.apiservices.isLoggedIn)" )
                               }
                } else {
                  
                    LoginView()
                        .onAppear {
                                print("status login: \(apiservices.isLoggedIn)")
                            }
                        .alert("Warning", isPresented: $apiservices.showAlert) {
                        Button("Oke", role: .cancel) {}
                         
                    } message: {
                        Text(self.apiservices.messageAlert).font(.title).bold()
                    }
                }

                // Leave Popup
                if showLeaveMenu {

                    Color.black.opacity(0.001)
                        .ignoresSafeArea()
                        .onTapGesture {
                            withAnimation {
                                showLeaveMenu = false
                            }
                        }

                    VStack {
                        Spacer()

                        LeavePopup(showLeaveMenu: $showLeaveMenu)
                            .padding(.bottom, 80)
                            .padding(.horizontal)
                    }
                }

                // Profile Popup
                if showProfileMenu {

                    Color.black.opacity(0.001)
                        .ignoresSafeArea()
                        .onTapGesture {
                            withAnimation {
                                showProfileMenu = false
                               
                            }
                        }

                    VStack {
                        Spacer()

                        HStack {

                            Spacer()

                           
                            ProfilePopup(showProfileMenu: $showProfileMenu
                            )
                           
                            .padding(.horizontal)
                        }
                        .padding(.bottom, 80)
                    }
                }

            }
            .onChange(of: apiservices.isLoggedIn) { value in
                print("ContentView isLoggedIn =", value)
            }
            

        }
        .onAppear {
                 
            print("zzzzzzzz")
               }
        .safeAreaInset(edge: .top) {
            
            if apiservices.isLoggedIn {
                HeaderBar()
            }
               }
        .safeAreaInset(edge: .bottom) {

            if apiservices.isLoggedIn {
                BottomBar(
                    showLeaveMenu: $showLeaveMenu,
                    showProfileMenu: $showProfileMenu
                )
                
              
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(ApiServices())
}
