
import SwiftUI
import SwiftData

@main
struct App_LiveCatalogApp: App {

    var body: some Scene {
        WindowGroup {
            AppInicioView()
        }
        .modelContainer(for: [
            Tienda.self,
            Producto.self,
            Categoria.self
        ])
    }
}

struct AppInicioView: View {

    @Environment(\.modelContext) private var modelContext

    @AppStorage("tokenUsuario")
    private var tokenUsuario = ""

    @State private var cargando = true
    
    @State private var tiendaActual: Tienda?
    @State private var necesitaCrearTienda = false

    @State private var mostrarError = false
    @State private var mensajeError = ""

    var body: some View {

        Group {

            if cargando {

                SplashView()

            } else if let tiendaActual {

                DashboardView(
                    tienda: tiendaActual,
                    onCerrarSesion: cerrarSesion
                )

            } else if necesitaCrearTienda {

                CrearTiendaView(
                    onCerrarSesion: cerrarSesion
                )

            } else {

                Bienvenida()
            }
        }
        .task {
            await restaurarSesion()
        }
        .alert(
            "No se pudo recuperar la sesión",
            isPresented: $mostrarError
        ) {
            Button("Aceptar", role: .cancel) { }
        } message: {
            Text(mensajeError)
        }
    }

    // MARK: - Recuperar sesión y tienda

    @MainActor
    private func restaurarSesion() async {

        // Mostrar el Splash al iniciar.
        defer {
            cargando = false
        }

        do {
            try await Task.sleep(
                nanoseconds: 1_800_000_000
            )
        } catch {
            return
        }

        // Si no hay token, mostrar bienvenida.
        guard !tokenUsuario.isEmpty else {
            return
        }

        do {

            // Consultar las tiendas del usuario.
            let tiendas = try await APIService.obtenerTiendas(
                token: tokenUsuario
            )

            // Si todavía no tiene tienda, debe crearla.
            guard let tiendaDTO = tiendas.first else {
                necesitaCrearTienda = true
                return
            }

            // Buscar la tienda existente en SwiftData.
            let descriptor = FetchDescriptor<Tienda>()

            let tiendasLocales = try modelContext.fetch(
                descriptor
            )

            let tienda: Tienda

            if let tiendaLocal = tiendasLocales.first(
                where: { $0.idServidor == tiendaDTO.id }
            ) {

                // Actualizar los datos locales con los del servidor.
                tienda = tiendaLocal

            } else {

                // Crear una tienda local si todavía no existe.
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

            // Sincronizar siempre con los datos actuales del servidor.
            tienda.nombreTienda = tiendaDTO.payload.nombreTienda
            tienda.descripcion = tiendaDTO.payload.descripcion
            tienda.whatsapp = tiendaDTO.payload.whatsapp
            tienda.paletaSeleccionada = tiendaDTO.payload.paletaSeleccionada
            tienda.colorPrincipalHex = tiendaDTO.payload.colorPrincipalHex
            tienda.estiloBoton = tiendaDTO.payload.estiloBoton

            // Guardar la información recuperada.
            try modelContext.save()
            try await SincronizacionRepository.sincronizar(
                tienda: tienda,
                token: tokenUsuario,
                context: modelContext
            )

            // Abrir Dashboard con la tienda recuperada.
            tiendaActual = tienda

            print("SESIÓN RESTAURADA")
            print("Tienda: \(tienda.nombreTienda)")
            print("Color: \(tienda.colorPrincipalHex)")

        } catch {

            mensajeError = error.localizedDescription
            mostrarError = true

            print(
                "Error al restaurar sesión: \(error.localizedDescription)"
            )
        }
    }

    // MARK: - Cerrar sesión

    private func cerrarSesion() {

        tokenUsuario = ""
        tiendaActual = nil
        necesitaCrearTienda = false

        print("Sesión cerrada correctamente")
    }
}

