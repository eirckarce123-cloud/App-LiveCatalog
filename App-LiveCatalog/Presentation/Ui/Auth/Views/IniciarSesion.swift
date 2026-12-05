
import SwiftData
import SwiftUI

struct LoginSheetView: View {

    @State private var login: LoginModel
    @State private var mostrarRegistro = false
    @State private var mostrarCrearTienda = false

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var tiendaRecuperada: Tienda?

    @AppStorage("tokenUsuario")
    private var tokenUsuario = ""

    init(container: AppContainer = AppContainer()) {
        print("1. Inicializando LoginSheetView")

        _login = State(
            initialValue: container.crearLoginModel()
        )

        print("2. LoginSheetView inicializado")
    }

    var body: some View {

        @Bindable var login = login

        ZStack {

            Color.appColor2
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 20) {

                Image("logo2")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 100, height: 60)
                    .clipShape(Capsule())
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text("Iniciar Sesion")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("Ingresa tus datos para continuar")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                TextField("Correo Electronico", text: $login.email)
                    .textFieldStyle(.roundedBorder)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()

                SecureField("Contrasena", text: $login.password)
                    .textFieldStyle(.roundedBorder)
                    .textContentType(.none)
                    .autocorrectionDisabled()

                Button("Olvidaste tu contrasena?") {
                    print("Recuperar contrasena")
                }
                .font(.footnote)
                .frame(maxWidth: .infinity, alignment: .trailing)

                if !login.mensajeError.isEmpty {
                    Text(login.mensajeError)
                        .font(.footnote)
                        .foregroundColor(.red)
                }

                PrimaryButton(
                    title: login.cargando ? "Ingresando..." : "Entrar"
                ) {
                    Task {
                        await iniciarSesion()
                    }
                }
                .disabled(login.cargando)

                HStack {
                    Text("No tienes una cuenta?")

                    Button("Registrarse") {
                        mostrarRegistro = true
                    }
                }
                .font(.footnote)
                .frame(maxWidth: .infinity)
            }
            .padding(24)
        }

        .fullScreenCover(isPresented: $mostrarRegistro) {
            RegistroSheetView()
        }

        .fullScreenCover(isPresented: $mostrarCrearTienda) {
            CrearTiendaView(
                onCerrarSesion: {
                    tokenUsuario = ""
                    mostrarCrearTienda = false
                    dismiss()
                }
            )
        }

        .fullScreenCover(item: $tiendaRecuperada) { tienda in
            DashboardView(
                tienda: tienda,
                onCerrarSesion: {
                    print("1. Se ejecutó el cierre de sesión")

                    tokenUsuario = ""
                    print("2. Token eliminado")

                    tiendaRecuperada = nil
                    print("3. Dashboard cerrado")

                    dismiss()
                    print("4. Se solicitó cerrar LoginSheetView")
                }
            )
        }
    }

    private func iniciarSesion() async {

        guard !login.email.isEmpty && !login.password.isEmpty else {
            login.mensajeError = "Completa tu correo y contraseña."
            return
        }

        do {

            // 1. Iniciar sesión
            let respuesta = try await login.iniciarSesion()

            // 2. Guardar el token
            tokenUsuario = respuesta.token

            print("LOGIN CORRECTO: \(respuesta.email)")

            // 3. Consultar las tiendas del usuario
            let tiendas = try await APIService.obtenerTiendas(
                token: tokenUsuario
            )

            print("GET CORRECTO")
            print("Cantidad de tiendas: \(tiendas.count)")

            // 4. Comprobar si tiene una tienda
            if let tiendaDTO = tiendas.first {

                // 5. Buscar si ya existe localmente
                let descriptor = FetchDescriptor<Tienda>()

                let tiendasLocales = try modelContext.fetch(descriptor)

                let tiendaLocal = tiendasLocales.first {
                    $0.idServidor == tiendaDTO.id
                }

                let tienda: Tienda

                if let tiendaLocal {

                    // Actualizar tienda existente
                    tienda = tiendaLocal

                    tienda.nombreTienda = tiendaDTO.payload.nombreTienda
                    tienda.descripcion = tiendaDTO.payload.descripcion
                    tienda.whatsapp = tiendaDTO.payload.whatsapp
                    tienda.paletaSeleccionada = tiendaDTO.payload.paletaSeleccionada
                    tienda.colorPrincipalHex = tiendaDTO.payload.colorPrincipalHex
                    tienda.estiloBoton = tiendaDTO.payload.estiloBoton

                } else {

                    // Crear copia local de la tienda recuperada
                    tienda = Tienda(
                        nombreTienda: tiendaDTO.payload.nombreTienda,
                        descripcion: tiendaDTO.payload.descripcion,
                        whatsapp: tiendaDTO.payload.whatsapp,
                        paletaSeleccionada: tiendaDTO.payload.paletaSeleccionada,
                        colorPrincipalHex: tiendaDTO.payload.colorPrincipalHex,
                        estiloBoton: tiendaDTO.payload.estiloBoton
                    )

                    tienda.idServidor = tiendaDTO.id

                    modelContext.insert(tienda)
                }

                // 6. Guardar los datos localmente
                try modelContext.save()
                
                try await SincronizacionRepository.sincronizar(
                    tienda: tienda,
                    token: tokenUsuario,
                    context: modelContext
                )

                // 7. Abrir Dashboard con la tienda recuperada
                tiendaRecuperada = tienda

                print("TIENDA RECUPERADA: \(tienda.nombreTienda)")

            } else {

                // El usuario todavía no tiene una tienda
                mostrarCrearTienda = true

                print("El usuario todavía no tiene una tienda")
            }

        } catch {

            login.mensajeError = error.localizedDescription

            print("Error: \(error.localizedDescription)")
        }
    }
}

#Preview {
    LoginSheetView()
}

