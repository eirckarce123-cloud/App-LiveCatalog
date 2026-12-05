//
//  EditarInformacionTiendaView.swift
//  App-LiveCatalog
//
//  Created by Alumno on 21/11/26.
//

import SwiftData
import SwiftUI

struct EditarInformacionTiendaView: View {

    let tienda: Tienda

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @AppStorage("tokenUsuario") private var tokenUsuario = ""
    @State private var guardando = false
    @State private var mensajeError = ""

    @State private var nombreTienda: String
    @State private var descripcion: String
    @State private var whatsapp: String
    

    init(tienda: Tienda) {
        self.tienda = tienda

        _nombreTienda = State(initialValue: tienda.nombreTienda)
        _descripcion = State(initialValue: tienda.descripcion)
        _whatsapp = State(initialValue: tienda.whatsapp)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.primary)
                    }

                    Spacer()

                    Text("Editar información")
                        .font(.headline)
                        .fontWeight(.semibold)

                    Spacer()

                    // Equilibra el encabezado
                    Image(systemName: "chevron.left")
                        .opacity(0)
                }
                .padding(.bottom, 10)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Información de la tienda")
                        .font(.title2)
                        .fontWeight(.bold)

                    Text("Actualiza los datos principales de tu tienda.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                VStack(alignment: .leading, spacing: 18) {

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Nombre de la tienda")
                            .font(.subheadline)
                            .fontWeight(.semibold)

                        TextField("Ej. Mi tienda", text: $nombreTienda)
                            .textFieldStyle(.roundedBorder)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Descripción")
                            .font(.subheadline)
                            .fontWeight(.semibold)

                        TextField(
                            "Describe brevemente tu tienda",
                            text: $descripcion,
                            axis: .vertical
                        )
                        .lineLimit(3...5)
                        .textFieldStyle(.roundedBorder)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("WhatsApp")
                            .font(.subheadline)
                            .fontWeight(.semibold)

                        TextField("Ej. 999999999", text: $whatsapp)
                            .keyboardType(.phonePad)
                            .textFieldStyle(.roundedBorder)
                    }
                }

                                Button {
                    Task { await guardarCambios() }     // aquí SOLO la acción
                } label: {
                    Text("Guardar cambios")
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: tienda.colorPrincipalHex))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }                                        // ← termina el Button

                Text(mensajeError)                       // ← va AQUÍ
                    .font(.caption)
                    .foregroundStyle(.red)
            }                                            // cierra el VStack
            .padding(20)
        }
        .background(Color(hex: "#FAFAFA"))
        .toolbar(.hidden, for: .navigationBar)
    }
    @MainActor
    private func guardarCambios() async {
        let nombre = nombreTienda.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !guardando, !nombre.isEmpty,
              let id = tienda.idServidor, !tokenUsuario.isEmpty else {
            mensajeError = "Revisa el nombre de la tienda y tu sesión."
            return
        }

        guardando = true
        defer { guardando = false }

        // El PUT reemplaza todo: también enviamos el diseño actual
        let payload = TiendaPayload(
            nombreTienda: nombre,
            descripcion: descripcion,
            whatsapp: whatsapp,
            paletaSeleccionada: tienda.paletaSeleccionada,
            colorPrincipalHex: tienda.colorPrincipalHex,
            estiloBoton: tienda.estiloBoton
        )

        do {
            _ = try await APIService.actualizarTienda(
                id: id,
                payload: payload,
                token: tokenUsuario
            )

            tienda.nombreTienda = nombre
            tienda.descripcion = descripcion
            tienda.whatsapp = whatsapp
            try modelContext.save()

            dismiss()
        } catch {
            mensajeError = "No se pudo guardar: \(error.localizedDescription)"
        }
    }
}
