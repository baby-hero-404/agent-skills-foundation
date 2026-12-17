import SwiftUI

struct LoginView: View {
    @State private var email = ""
    @State private var password = ""
    @State private var error: String?
    var onClose: () -> Void
    var onSignIn: (String, String) async -> String?

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Spacer()
                Button(action: onClose) {
                    Image("ic_x")
                        .frame(width: 30, height: 30)
                }
            }
            Text("Sign in")
                .font(.system(size: 28, weight: .bold))
            Text("Email")
                .font(.system(size: 13))
            TextField("", text: $email)
                .textFieldStyle(.roundedBorder)
            Text("Password")
                .font(.system(size: 13))
            SecureField("", text: $password)
                .textFieldStyle(.roundedBorder)
                .textContentType(.password)
            if let error {
                Text(error)
                    .font(.system(size: 13))
                    .foregroundColor(.red)
                    .lineLimit(1)
            }
            Spacer()
            Button("Sign in") {
                Task { error = await onSignIn(email, password) }
            }
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(Color.blue)
            .foregroundColor(.white)
        }
        .padding(.horizontal, 20)
        .ignoresSafeArea()
    }
}
