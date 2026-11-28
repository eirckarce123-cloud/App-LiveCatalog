
import SwiftData
import SwiftUI

struct CrearTiendaView: View {

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @AppStorage("tokenUsuario") private var tokenUsuario = ""

    @State private var mostrarListaTiendas = false
    @State private var tiendaCreada: Tienda?
    @State private var tienda = CrearTiendaModel()
    var onCerrarSesion: () -> Void = {}
    @State private var irAPersonalizar = false
    @State private var cargando = false
    @State private var mostrarError = false
    @State private var mensajeError = ""

    var body: some View {

        @Bindable var tienda = tienda

        NavigationStack {

            VStack(spacing: 0) {

                ScrollView {

                    VStack(alignment: .leading, spacing: 20) {

                        HStack(spacing: 14) {

                            Button {
                                dismiss()
                            } label: {
                                Image(systemName: "chevron.left")
                                    .font(.system(size: 20, weight: .medium))
                                    .foregroundStyle(.black)
                            }

                            Text("Crear tienda")
                                .font(.system(size: 22, weight: .bold))
                                .foregroundStyle(.black)

                            Spacer()
                        }
                        .padding(.bottom, 8)

                        VStack(spacing: 10) {

                            Button {
                                print("Seleccionar logo")
                            } label: {

                                VStack(spacing: 12) {

                                    Image(systemName: "camera")
                                        .font(.system(size: 34))
                                        .foregroundStyle(.gray)

                                    Text("Logo")
                                        .font(.system(size: 16))
                                        .foregroundStyle(.gray)
                                }
                                .frame(width: 180, height: 180)
                                .background(Color(.systemGray6))
                                .clipShape(
                                    RoundedRectangle(cornerRadius: 20)
                                )
                                .overlay {
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(
                                            Color.gray.opacity(0.6),
                                            style: StrokeStyle(
                                                lineWidth: 1.5,
                                                dash: [7, 5]
                                            )
                                        )
                                }
                            }

                            Text("Toca para subir tu logo")
                                .font(.system(size: 14))
                                .foregroundStyle(.gray)
                        }
                        .frame(maxWidth: .infinity)

                        VStack(alignment: .leading, spacing: 8) {

                            Text("NOMBRE DE LA TIENDA")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(.gray)

                            TextField(
                                "Ej. Urban Style",
                                text: $tienda.nombreTienda
                            )
                            .padding()
                            .background(Color(.systemGray6))
                            .clipShape(
                                RoundedRectangle(cornerRadius: 12)
                            )
                        }

                        VStack(alignment: .leading, spacing: 8) {

                            Text("DESCRIPCIÓN")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(.gray)

                            ZStack(alignment: .topLeading) {

                                if tienda.descripcion.isEmpty {
                                    Text("Describe tu tienda en pocas palabras...")
                                        .foregroundStyle(.gray.opacity(0.7))
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 14)
                                }

                                TextEditor(text: $tienda.descripcion)
                                    .padding(10)
                                    .scrollContentBackground(.hidden)
                                    .background(Color.clear)
                            }
                            .frame(height: 110)
                            .background(Color(.systemGray6))
                            .clipShape(
                                RoundedRectangle(cornerRadius: 12)
                            )
                        }

                        VStack(alignment: .leading, spacing: 8) {

                            Text("WHATSAPP")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(.gray)

                            TextField(
                                "+51 999 888 777",
                                text: $tienda.whatsapp
                            )
                            .keyboardType(.phonePad)
                            .padding()
                            .background(Color(.systemGray6))
                            .clipShape(
                                RoundedRectangle(cornerRadius: 12)
                            )
                        }

                        HStack(alignment: .top, spacing: 12) {

                            Text("💡")
                                .font(.system(size: 24))

                            Text("Los clientes te enviarán sus pedidos directamente a tu WhatsApp.")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(Color.purple)

                            Spacer()
                        }
                        .padding(16)
                        .background(Color.purple.opacity(0.08))
                        .clipShape(
                            RoundedRectangle(cornerRadius: 16)
                        )

                        Spacer()
                            .frame(height: 20)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 16)
                }

                PrimaryButton(
                    title: cargando ? "Guardando..." : "Continuar"
                ) {
                    Task {
                        await guardarTienda()
                    }
                }

                Button("Ver tiendas guardadas") {
                    mostrarListaTiendas = true
                }
                .padding(.top, 8)
                .disabled(cargando)
            }
            .background(.white)
            .navigationDestination(isPresented: $irAPersonalizar) {
                if let tiendaCreada {
                    PersonalizarTiendaView(
                        tienda: tiendaCreada,
                        onCerrarSesion: onCerrarSesion
                    )
                }
            }
            .sheet(isPresented: $mostrarListaTiendas) {
                ListaTiendasView()
            }
            .alert("No se pudo crear la tienda", isPresented: $mostrarError) {
                Button("Aceptar", role: .cancel) { }
            } message: {
                Text(mensajeError)
            }
        }
    }

    // MARK: - Guardar tienda en la API y SwiftData

    @MainActor
    private func guardarTienda() async {

        guard !cargando else { return }

        guard !tokenUsuario.isEmpty else {
            mensajeError = "No se encontró tu sesión. Inicia sesión nuevamente."
            mostrarError = true
            return
        }

        guard !tienda.nombreTienda.trimmingCharacters(in: .whitespaces).isEmpty else {
            mensajeError = "Ingresa el nombre de tu tienda."
            mostrarError = true
            return
        }

        cargando = true
        defer { cargando = false }

        let payload = TiendaPayload(
            nombreTienda: tienda.nombreTienda,
            descripcion: tienda.descripcion,
            whatsapp: tienda.whatsapp,
            paletaSeleccionada: "Minimal",
            colorPrincipalHex: "#5C50F6",
            estiloBoton: "Redondeado"
        )

        do {

            // Primero guardamos la tienda en el servidor.
            let respuesta = try await APIService.crearTienda(
                payload: payload,
                token: tokenUsuario
            )

            // Creamos la tienda local con el ID recibido de la API.
            let nuevaTienda = Tienda(
                nombreTienda: tienda.nombreTienda,
                descripcion: tienda.descripcion,
                whatsapp: tienda.whatsapp
            )

            nuevaTienda.idServidor = respuesta.id

            // También conservamos la tienda en SwiftData.
            modelContext.insert(nuevaTienda)
            try modelContext.save()

            tiendaCreada = nuevaTienda

            print("Tienda guardada correctamente en la API y SwiftData")
            print("ID del servidor: \(respuesta.id)")

            irAPersonalizar = true

        } catch {

            mensajeError = error.localizedDescription
            mostrarError = true

            print("Error al guardar la tienda: \(error.localizedDescription)")
        }
    }
}

#Preview {
    CrearTiendaView()
}

