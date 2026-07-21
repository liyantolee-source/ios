import SwiftUI

struct AttendancehistoryView: View {

    let data = [
        Attendance(date: "30 Jun 2026",
                   day: "Monday",
                   status: "PRESENT",
                   statusColor: .blue,
                   checkIn: "08:02",
                   checkOut: "17:05"),

        Attendance(date: "29 Jun 2026",
                   day: "Sunday",
                   status: "LATE",
                   statusColor: .orange,
                   checkIn: "09:14",
                   checkOut: "17:00"),

        Attendance(date: "27 Jun 2026",
                   day: "Friday",
                   status: "PRESENT",
                   statusColor: .blue,
                   checkIn: "08:01",
                   checkOut: "17:01")
    ]

    var body: some View {

            ZStack {

                Color(.systemGroupedBackground)
                    .ignoresSafeArea()

                ScrollView {

                    VStack(spacing:16){

//                        ForEach(data){ item in
//                            AttendanceHistoryCard(
//                                date: item.date,
//                                checkIn: item.checkIn,
//                                checkOut: item.checkOut,
//                                status: item.status,
//                                statusColor: item.statusColor
//                            )
//                        }

                    }
                    .padding()

                }

            }
            .navigationTitle("Attendance History")
            .navigationBarTitleDisplayMode(.inline)
           

     

    }

}

struct AttendanceHistoryCard1: View {

    let item: Attendance

    var body: some View {

        VStack(alignment:.leading,spacing:10){

            HStack{

                VStack(alignment:.leading){

                    Text(item.date)
                        .font(.headline)

                    Text(item.day)
                        .font(.caption)
                        .foregroundColor(.gray)

                }

                Spacer()

                Text(item.status)
                    .font(.caption2)
                    .fontWeight(.bold)
                    .padding(.horizontal,10)
                    .padding(.vertical,5)
                    .background(item.statusColor.opacity(0.15))
                    .foregroundColor(item.statusColor)
                    .clipShape(Capsule())

            }

            HStack(spacing:12){

                CheckCard(
                    title: "CHECK IN",
                    time: item.checkIn,
                    colors: [.purple,.indigo]
                )

                CheckCard(
                    title: "CHECK OUT",
                    time: item.checkOut,
                    colors: [.orange,.orange.opacity(0.7)]
                )

            }

        }
        .padding()
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius:18))
        .shadow(color:.black.opacity(0.05),radius:4)

    }

}

struct CheckCard: View {

    var title:String
    var time:String
    var colors:[Color]

    var body: some View {

        VStack(spacing:8){

            ZStack(alignment:.bottomTrailing){

                LinearGradient(colors: colors,
                               startPoint: .topLeading,
                               endPoint: .bottomTrailing)

                VStack{

                    Spacer()

                    Image(systemName: "person")

                    Spacer()

                }
                .foregroundColor(.white)

                Image(systemName:"camera")
                    .font(.caption)
                    .foregroundColor(.gray)
                    .padding(6)
                    .background(Color.white)
                    .clipShape(Circle())
                    .padding(6)

            }
            .frame(height:85)
            .clipShape(RoundedRectangle(cornerRadius:12))

            Text(title)
                .font(.caption2)
                .foregroundColor(.gray)

            Text(time)
                .font(.headline)

        }
        .frame(maxWidth:.infinity)

    }

}

struct Attendance: Identifiable {

    let id = UUID()

    let date:String
    let day:String
    let status:String
    let statusColor:Color
    let checkIn:String
    let checkOut:String

}

#Preview {
    AttendancehistoryView()
}
