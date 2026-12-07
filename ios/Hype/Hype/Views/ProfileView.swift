import SwiftUI

struct ProfileView: View {
    @State private var interests: Set<String> = ["Music", "Career"]
    @State private var displayName = "Demo Student"
    private let allInterests = ["Music", "Career", "Sports", "Food", "Greek Life", "Arts", "Tech"]

    var body: some View {
        NavigationStack {
            Form {
                Section("Account") {
                    HStack {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 44))
                            .foregroundColor(.accentColor)
                        VStack(alignment: .leading) {
                            Text(displayName).font(.headline)
                            Text("demo1@hype.app").font(.caption).foregroundColor(.secondary)
                        }
                    }
                }

                Section("My Interests") {
                    ForEach(allInterests, id: \.self) { interest in
                        HStack {
                            Text(interest)
                            Spacer()
                            if interests.contains(interest) {
                                Image(systemName: "checkmark").foregroundColor(.accentColor)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if interests.contains(interest) {
                                interests.remove(interest)
                            } else {
                                interests.insert(interest)
                            }
                        }
                    }
                }

                Section {
                    HStack {
                        Text("Version").foregroundColor(.secondary)
                        Spacer()
                        Text("0.1 (Demo)").foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Profile")
        }
    }
}

#Preview { ProfileView() }
