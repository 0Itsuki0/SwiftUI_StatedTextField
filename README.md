# SwiftUI_StatedTextField
A custom text field style with different states, focus, valid, invalid.

For more details, please refer to my blog [Little SwiftUI Tip: A Stated Custom TextFieldStyle That I Like To Use]()

Sample Usage

```swift

struct SignUpView: View {

    @State private var userName: String = ""
    @State private var email: String = ""
    @State private var password: String = ""

    @FocusState private var focusedInput: InputField?

    @State private var usernameInputState: InputState = .idle
    @State private var emailInputState: InputState = .idle
    @State private var passwordInputState: InputState = .idle

    var body: some View {

        // MARK: - TextField
        VStack(spacing: 12) {
            NameEntry(name: $userName, inputState: $usernameInputState)
                .focused($focusedInput, equals: .username)

            EmailEntry(email: $email, inputState: $emailInputState)
                .focused($focusedInput, equals: .email)

            PasswordEntry(
                password: $password,
                inputState: $passwordInputState,
            )
            .focused($focusedInput, equals: .password)
        }

        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onChange(
            of: self.focusedInput,
            initial: true,
            { old, new in
                switch old {
                case .email:
                    self.validateEmail()
                case .username:
                    self.validateUsername()
                case .password:
                    self.validatePassword()
                default:
                    break
                }

                switch new {
                case .email:
                    if !self.emailInputState.isInvalid {
                        self.emailInputState = .focused
                    }
                case .password:
                    if !self.passwordInputState.isInvalid {
                        self.passwordInputState = .focused
                    }
                case .username:
                    if !self.usernameInputState.isInvalid {
                        self.usernameInputState = .focused
                    }
                default:
                    break
                }
            }
        )
        .onSubmit {
            switch self.focusedInput {
            case .email:
                self.validateEmail()
            case .password:
                break
            case .username:
                self.validateUsername()
            default:
                break
            }
        }
        .onTapGesture {
            self.focusedInput = nil
        }
    }

    func validateEmail() {
        self.emailInputState =
            self.email.trimmingCharacters(in: .whitespacesAndNewlines).count < 5
            ? .invalid("Give me a longer email") : .valid
    }

    func validatePassword() {
        self.passwordInputState =
            self.password.count < 5
            ? .invalid("Give me a longer password") : .valid
    }

    func validateUsername() {
        let isValid = !self.userName.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).isEmpty
        self.usernameInputState =
            isValid
            ? .valid
            : .invalid(
                "User name cannot be empty"
            )
    }
}

struct PasswordEntry: View {

    @Binding var password: String
    @Binding var inputState: InputState

    @State private var isSecure: Bool = true

    var body: some View {
        SecureField(
            "Password",
            text: $password,
            prompt: Text("Password")
        )
        .labelsHidden()
        .autocapitalization(.none)
        .textFieldStyle(
            StatedTextFieldStyle(
                leadingIcon: {
                    Image(systemName: "lock")
                }
            )
        )
        .environment(\.inputState, inputState)
        .onChange(
            of: self.password,
            {
                // in case there is any previous error
                self.inputState = .focused
            }
        )

    }
}

struct NameEntry: View {

    @Binding var name: String
    @Binding var inputState: InputState

    var body: some View {
        TextField("Name", text: $name, prompt: Text("Name"))
            .labelsHidden()
            .keyboardType(.alphabet)
            .autocapitalization(.words)
            .textFieldStyle(
                StatedTextFieldStyle(
                    leadingIcon: {
                        Image(systemName: "person.crop.circle")
                    }
                )
            )
            .environment(\.inputState, inputState)
            .onChange(
                of: self.name,
                {
                    // in case there is any previous error
                    self.inputState = .focused
                }
            )
    }
}

struct EmailEntry: View {

    @Binding var email: String
    @Binding var inputState: InputState

    var body: some View {
        TextField("Email", text: $email, prompt: Text("Email"))
            .labelsHidden()
            .keyboardType(.emailAddress)
            .autocapitalization(.none)
            .textFieldStyle(
                StatedTextFieldStyle(
                    leadingIcon: {
                        Image(systemName: "envelope")
                            .scaleEffect(y: 1.1)
                    }
                )
            )
            .environment(\.inputState, inputState)
            .onChange(
                of: self.email,
                {
                    // in case there is any previous error
                    self.inputState = .focused
                }
            )

    }
}

```

![](./demo.gif)
