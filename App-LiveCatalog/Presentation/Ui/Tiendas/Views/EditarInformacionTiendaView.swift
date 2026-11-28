//
//  EditarInformacionTiendaView.swift
//  App-LiveCatalog
//
//  Created by Alumno on 21/11/26.
//


import SwiftUI

struct EditarInformacionTiendaView: View {

    let tienda: Tienda

    @Environment(\.dismiss) private var dismiss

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
                    // Aquí conectaremos el guardado
                } label: {
                    Text("Guardar cambios")
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: tienda.colorPrincipalHex))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
            }
            .padding(20)
        }
        .background(Color(hex: "#FAFAFA"))
        .toolbar(.hidden, for: .navigationBar)
    }
}
