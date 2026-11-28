
import SwiftUI

struct RegistroSheetView: View {

    @State private var registro: RegistroModel

    @State private var mostrarTerminos = false
    @State private var mostrarCrearTienda = false

    @AppStorage("tokenUsuario")
    private var tokenUsuario = ""

    // Recibimos el ViewModel desde el contenedor
    init(container: AppContainer = AppContainer()) {
        _registro = State(
            initialValue: container.crearRegistroModel()
        )
    }

    var body: some View {

        @Bindable var registro = registro

        VStack(alignment: .leading, spacing: 20) {

            Text("Registrarse")
                .font(.title)
                .fontWeight(.bold)
                .padding(.top)

            Text("Crea tu cuenta para comenzar")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            TextField("Correo electrónico", text: $registro.email)
                .textFieldStyle(.roundedBorder)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

            SecureField("Contraseña", text: $registro.password)
                .textFieldStyle(.roundedBorder)
                .textContentType(.oneTimeCode)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

            SecureField("Confirmar contraseña", text: $registro.confirmPassword)
                .textFieldStyle(.roundedBorder)
                .textContentType(.oneTimeCode)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()

            HStack {

                Button {
                    registro.aceptoTerminos.toggle()
                } label: {
                    Image(
                        systemName: registro.aceptoTerminos
                        ? "checkmark.square.fill"
                        : "square"
                    )
                }

                Button("Acepto los términos y condiciones") {
                    mostrarTerminos = true
                }
            }

            PrimaryButton(
                title: registro.cargando
                ? "Registrando..."
                : "Crear cuenta"
            ) {

                Task {

                    registro.mensajeError = ""

                    guard registro.password == registro.confirmPassword else {
                        registro.mensajeError = "Las contraseñas no coinciden."
                        return
                    }

                    guard registro.aceptoTerminos else {
                        registro.mensajeError = "Debes aceptar los términos y condiciones."
                        return
                    }

                    do {

                        let respuesta = try await registro.registrar()

                        tokenUsuario = respuesta.token

                        print("Registro exitoso: \(respuesta.email)")

                        mostrarCrearTienda = true

                    } catch {

                        registro.mensajeError = error.localizedDescription
                    }
                }
            }
            .disabled(registro.cargando)

            if !registro.mensajeError.isEmpty {
                Text(registro.mensajeError)
                    .foregroundStyle(.red)
                    .font(.footnote)
            }

            Spacer()
        }
        .padding(24)
        .fullScreenCover(isPresented: $mostrarTerminos) {
            TerminosView()
        }
        .fullScreenCover(isPresented: $mostrarCrearTienda) {
            CrearTiendaView()
        }
    }
}

#Preview {
    RegistroSheetView()
}

