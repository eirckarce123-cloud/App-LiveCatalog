//
//  EditarProductoView.swift
//  App-LiveCatalog
//
//  Created by Alumno on 14/11/26.
//


import SwiftUI
import SwiftData

struct EditarProductoView: View {

    let tienda: Tienda

    @Environment(\.dismiss) private var dismiss

    @Query(sort: \Categoria.nombre)
    private var todasLasCategorias: [Categoria]

    private var categoriasDeTienda: [Categoria] {
        todasLasCategorias.filter {
            $0.tienda === tienda
        }
    }

    // Datos precargados del producto
    @State private var nombre = "Polo Oversize Negro"
    @State private var precio = "40"
    @State private var descripcion = "Polo de algodón premium, corte oversize, perfecto para el día a día."
    @State private var categoriaSeleccionada = "Ropa"
    @State private var stock = "24"

    @State private var mostrarAviso = false
    @State private var mensajeAviso = ""

    private let colorPrincipal = Color(hex: "#5856D6")

    var body: some View {

        VStack(spacing: 0) {

            encabezado

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {

                    // Nombre
                    campoTexto(
                        titulo: "NOMBRE DEL PRODUCTO",
                        placeholder: "Nombre del producto",
                        texto: $nombre
                    )

                    // Precio
                    campoTexto(
                        titulo: "PRECIO (S/)",
                        placeholder: "0.00",
                        texto: $precio,
                        teclado: .decimalPad
                    )

                    // Descripción
                    campoDescripcion

                    // Categoría
                    seccionCategoria

                    // Stock
                    campoTexto(
                        titulo: "STOCK",
                        placeholder: "0",
                        texto: $stock,
                        teclado: .numberPad
                    )

                    // Eliminar producto
                    botonEliminar
                }
                .padding(20)
            }
            .background(Color(hex: "#FAFAFC"))

            botonGuardar
        }
        .background(.white)
        .navigationBarBackButtonHidden(true)
        .alert("Editar producto", isPresented: $mostrarAviso) {
            Button("Entendido", role: .cancel) { }
        } message: {
            Text(mensajeAviso)
        }
    }

    // MARK: - Encabezado

    private var encabezado: some View {
        HStack(spacing: 15) {

            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(.primary)
            }

            Text("Editar producto")
                .font(.title2)
                .fontWeight(.bold)

            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(.white)
    }

    // MARK: - Campo de texto

    private func campoTexto(
        titulo: String,
        placeholder: String,
        texto: Binding<String>,
        teclado: UIKeyboardType = .default
    ) -> some View {

        VStack(alignment: .leading, spacing: 9) {

            Text(titulo)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)

            TextField(placeholder, text: texto)
                .keyboardType(teclado)
                .padding(15)
                .background(Color(hex: "#F2F2F5"))
                .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }

    // MARK: - Descripción

    private var campoDescripcion: some View {
        VStack(alignment: .leading, spacing: 9) {

            Text("DESCRIPCIÓN")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)

            ZStack(alignment: .topLeading) {

                if descripcion.isEmpty {
                    Text("Describe el producto...")
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 15)
                        .padding(.vertical, 15)
                }

                TextEditor(text: $descripcion)
                    .scrollContentBackground(.hidden)
                    .padding(8)
                    .frame(height: 110)
                    .background(.clear)
            }
            .background(Color(hex: "#F2F2F5"))
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }

    // MARK: - Categoría

    private var seccionCategoria: some View {
        VStack(alignment: .leading, spacing: 9) {

            Text("CATEGORÍA")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)

            Menu {
                ForEach(categoriasDeTienda) { categoria in
                    Button {
                        categoriaSeleccionada = categoria.nombre
                    } label: {
                        Text(categoria.nombre)
                    }
                }
            } label: {
                HStack {

                    Text(categoriaSeleccionada)
                        .foregroundStyle(.primary)

                    Spacer()

                    Image(systemName: "chevron.down")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.secondary)
                }
                .padding(15)
                .background(Color(hex: "#F2F2F5"))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }

            if categoriasDeTienda.isEmpty {
                Text("Primero debes crear una categoría en tu tienda.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Eliminar producto

    private var botonEliminar: some View {
        Button {
            mensajeAviso = "La eliminación del producto se implementará más adelante."
            mostrarAviso = true
        } label: {

            HStack(spacing: 9) {

                Image(systemName: "trash")
                    .font(.system(size: 16, weight: .semibold))

                Text("Eliminar producto")
                    .font(.subheadline)
                    .fontWeight(.semibold)
            }
            .foregroundStyle(Color.red)
            .frame(maxWidth: .infinity)
            .padding(15)
            .background(Color.red.opacity(0.09))
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }

    // MARK: - Guardar cambios

    private var botonGuardar: some View {
        PrimaryButton(
            title: "Guardar cambios",
            color: colorPrincipal
        ) {
            mensajeAviso = "La edición del producto se implementará más adelante."
            mostrarAviso = true
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(.white)
    }
}

// MARK: - Preview

#Preview {

    let tienda = Tienda(
        nombreTienda: "Urban Style",
        descripcion: "Moda urbana para todos",
        whatsapp: "999888777"
    )

    NavigationStack {
        EditarProductoView(tienda: tienda)
    }
    .modelContainer(
        for: [Tienda.self, Producto.self, Categoria.self],
        inMemory: true
    )
}
