import SwiftUI

// MARK: - Brand Colors

extension Color {
    static let bnbNavy    = Color(red: 0/255,   green:   7/255, blue:  72/255)
    static let bnbOrange  = Color(red: 247/255, green: 105/255, blue:   2/255)
    static let bnbCrimson = Color(red: 171/255, green:   0/255, blue:  64/255)
    static let bnbPurple  = Color(red: 108/255, green:   1/255, blue: 100/255)
    static let bnbYellow  = Color(red: 247/255, green: 180/255, blue:  21/255)
}

// MARK: - Field Style

private struct BrandFieldModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .foregroundStyle(Color.white)
            .tint(.bnbOrange)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Color.white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.bnbOrange.opacity(0.35), lineWidth: 1)
            )
    }
}

extension View {
    func brandField() -> some View { modifier(BrandFieldModifier()) }
}

// MARK: - Main View

struct ContentView: View {
    @State private var name = ""
    @State private var email = ""
    @State private var phone = ""
    @State private var tokenID = ""
    @State private var disableCamera = false

    @State private var isSubmitting = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var showAlert = false

    var canSubmit: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        !tokenID.trimmingCharacters(in: .whitespaces).isEmpty &&
        !isSubmitting
    }

    var body: some View {
        ZStack {
            Color.bnbNavy.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    header
                    formFields
                    submitButton
                }
                .padding(.horizontal, 20)
                .padding(.top, 48)
                .padding(.bottom, 40)
            }
        }
        .alert(alertTitle, isPresented: $showAlert) {
            Button("OK") {}
        } message: {
            Text(alertMessage)
        }
    }

    // MARK: - Subviews

    private var header: some View {
        VStack(spacing: 12) {
            Image("BnBLogo")
                .resizable()
                .renderingMode(.original)
                .scaledToFit()
                .frame(height: 90)

            Text("Bits n Bytes")
                .font(.system(size: 26, weight: .black))
                .foregroundStyle(Color.white)

            Text("REGISTRATION")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Color.bnbOrange)
                .tracking(5)
        }
        .padding(.bottom, 8)
    }

    private var formFields: some View {
        VStack(spacing: 12) {
            sectionLabel("ATTENDEE INFO")

            TextField("Name (required)", text: $name)
                .textContentType(.name)
                .autocorrectionDisabled()
                .brandField()

            TextField("Email (optional)", text: $email)
                .textContentType(.emailAddress)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .brandField()

            TextField("Phone (optional)", text: $phone)
                .textContentType(.telephoneNumber)
                .keyboardType(.phonePad)
                .brandField()

            sectionLabel("TOKEN")
                .padding(.top, 6)

            TextField("Token ID (required)", text: $tokenID)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.characters)
                .brandField()

            sectionLabel("PREFERENCES")
                .padding(.top, 6)

            HStack {
                Text("Disable Camera")
                    .foregroundStyle(Color.white)
                Spacer()
                Toggle("", isOn: $disableCamera)
                    .tint(.bnbOrange)
                    .labelsHidden()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Color.white.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.bnbOrange.opacity(0.35), lineWidth: 1)
            )
        }
    }

    private var submitButton: some View {
        Button(action: submit) {
            HStack(spacing: 10) {
                if isSubmitting {
                    ProgressView().tint(.white)
                } else {
                    Image(systemName: "paperplane.fill")
                }
                Text(isSubmitting ? "Submitting…" : "Submit")
                    .fontWeight(.bold)
                    .font(.system(size: 17))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(canSubmit ? Color.bnbOrange : Color.bnbOrange.opacity(0.3))
            .foregroundStyle(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .disabled(!canSubmit)
        .padding(.top, 4)
    }

    @ViewBuilder
    private func sectionLabel(_ text: String) -> some View {
        HStack {
            Text(text)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Color.bnbOrange.opacity(0.9))
                .tracking(2)
            Spacer()
        }
        .padding(.horizontal, 2)
    }

    // MARK: - Actions

    private func submit() {
        isSubmitting = true
        Task {
            defer { isSubmitting = false }
            do {
                try await RegistrationService.submit(
                    nfcID: tokenID.trimmingCharacters(in: .whitespaces),
                    name: name.trimmingCharacters(in: .whitespaces),
                    email: email.trimmingCharacters(in: .whitespaces),
                    phone: phone.trimmingCharacters(in: .whitespaces),
                    disableCamera: disableCamera
                )
                alertTitle = "Success"
                alertMessage = "Registration submitted!"
                name = ""
                email = ""
                phone = ""
                tokenID = ""
                disableCamera = false
            } catch {
                alertTitle = "Submission Failed"
                alertMessage = error.localizedDescription
            }
            showAlert = true
        }
    }
}

#Preview {
    ContentView()
}
