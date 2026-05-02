
public enum InputState: Equatable {
    case idle
    case valid
    case focused
    case invalid(String?)

    public var isInvalid: Bool {
        guard case .invalid = self else { return false }
        return true
    }

    public var borderColor: Color {
        switch self {
        case .focused:
            return Color.purple
        case .idle:
            return Color.gray.opacity(0.2)
        case .valid:
            return Color.green
        case .invalid:
            return Color.red
        }
    }

    @ViewBuilder
    var icon: some View {
        switch self {
        case .idle, .focused:
            EmptyView()
        case .valid:
            Image(systemName: "checkmark.circle")
                .fontWeight(.medium)
        case .invalid:
            Image(systemName: "exclamationmark.circle")
                .fontWeight(.medium)
        }
    }
}

public struct InputStateKey: EnvironmentKey {
    @MainActor public static let defaultValue: InputState = .idle
}

extension EnvironmentValues {
    public var inputState: InputState {
        get { self[InputStateKey.self] }
        set { self[InputStateKey.self] = newValue }
    }
}

public struct InputCharacterCountKey: EnvironmentKey {
    @MainActor public static let defaultValue: Int = 0
}

extension EnvironmentValues {
    public var inputCount: Int {
        get { self[InputCharacterCountKey.self] }
        set { self[InputCharacterCountKey.self] = newValue }
    }
}

struct StatedTextFieldStyle<LeadingIcon: View, TrailingIcon: View>:
    TextFieldStyle
{
    var leadingIcon: (() -> LeadingIcon)?

    var trailingIcon: (() -> TrailingIcon)?

    @Environment(\.inputState) private var state

    func _body(configuration: TextField<Self._Label>) -> some View {
        VStack(spacing: 10) {
            let iconColor =
                switch self.state {
                case .idle:
                    Color.gray.opacity(0.4)
                case .valid:
                    Color.black
                case .focused:
                    Color.black
                case .invalid(_):
                    Color.red
                }

            HStack(spacing: 10) {
                if let icon = leadingIcon?() {
                    icon
                        .fixedSize()
                        .foregroundStyle(iconColor)
                }

                configuration
                    .foregroundStyle(Color.black)
                    .font(.system(size: 16))

                state.icon
                    .fixedSize()
                    .foregroundStyle(state.borderColor)

                if let icon = trailingIcon?() {
                    icon
                        .fixedSize()
                        .foregroundStyle(iconColor)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background {
                RoundedRectangle(
                    cornerRadius: 8,
                    style: .continuous
                )
                .fill(.white)
                .stroke(state.borderColor, lineWidth: 1)
            }

            if case .invalid(message: let message) = state, let message {
                HStack(spacing: 10) {
                    state.icon
                        .fixedSize()
                        .foregroundStyle(state.borderColor)

                    Text(message)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .foregroundStyle(.red)
                        .font(.system(size: 14))
                        .fixedSize(horizontal: false, vertical: true)

                }
                .padding(.leading, 4)
                .frame(maxWidth: .infinity, alignment: .leading)

            }
        }
    }
}

extension StatedTextFieldStyle where TrailingIcon == Never {
    init(
        @ViewBuilder leadingIcon: @escaping () -> LeadingIcon,
    ) {
        self.leadingIcon = leadingIcon
        self.trailingIcon = nil
    }
}

extension StatedTextFieldStyle where LeadingIcon == Never {
    init(
        @ViewBuilder trailingIcon: @escaping () -> TrailingIcon,
    ) {
        self.trailingIcon = trailingIcon
        self.leadingIcon = nil
    }
}
