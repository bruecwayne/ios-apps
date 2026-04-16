import SwiftUI

struct AuthView: View {
    @EnvironmentObject var auth: AuthService
    @State private var mode: Mode = .signIn
    @State private var email = ""
    @State private var password = ""
    @State private var displayName = ""
    @State private var familyId = ""

    enum Mode { case signIn, signUp }

    var body: some View {
        NavigationStack {
            Form {
                Picker("", selection: $mode) {
                    Text("Sign in").tag(Mode.signIn)
                    Text("Request to join").tag(Mode.signUp)
                }.pickerStyle(.segmented)

                if mode == .signUp {
                    TextField("Your name", text: $displayName)
                    TextField("Family ID (from admin)", text: $familyId)
                        .autocapitalization(.none)
                }
                TextField("Email", text: $email).keyboardType(.emailAddress).autocapitalization(.none)
                SecureField("Password", text: $password)

                if let err = auth.errorMessage {
                    Text(err).foregroundStyle(.red).font(.footnote)
                }

                Button(mode == .signIn ? "Sign in" : "Request access") {
                    Task {
                        if mode == .signIn {
                            await auth.signIn(email: email, password: password)
                        } else {
                            UserDefaults.standard.set(familyId, forKey: "familyId")
                            await auth.signUp(email: email, password: password,
                                              displayName: displayName, familyId: familyId)
                        }
                    }
                }.disabled(auth.isLoading)
            }
            .navigationTitle("FamilyChat")
        }
    }
}
