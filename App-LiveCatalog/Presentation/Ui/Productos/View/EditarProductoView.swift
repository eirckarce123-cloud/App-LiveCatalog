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
    let producto: Producto

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @AppStorage("tokenUsuario") private var tokenUsuario = ""

    @Query(sort: \Categoria.nombre)
    private var todasLasCategorias: [Categoria]

    private var categoriasDeTienda: [Categoria] {
        todasLasCategorias.filter {
            $0.tienda?.idServidor == tienda.idServidor
        }
    }

    // Campos del formulario
    @State private var nombre: String
    @State private var precio: String
    @State private var descripcion: String
    @State private var categoriaSeleccionada: String
    @State private var stock: String

    @State private var mostrarAviso = false
    @State private var mensajeAviso = ""
    @State private var cambiosGuardados = false
    @State private var confirmarEliminacion = false
    @State private var procesando = false

    // Precarga el formulario con el producto recibido
    init(tienda: Tienda, producto: Producto) {
        self.tienda = tienda
        self.producto = producto
        _nombre = State(initialValue: producto.nombre)
        _precio = State(initialValue: String(producto.precio))
        _descripcion = State(initialValue: producto.descripcion)
        _categoriaSeleccionada = State(initialValue: producto.categoria?.nombre ?? "")
        _stock = State(initialValue: String(producto.stock))
    }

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
        .disabled(procesando)
        .confirmationDialog(
            "¿Eliminar este producto?",
            isPresented: $confirmarEliminacion,
            titleVisibility: .visible
        ) {
            Button("Eliminar", role: .destructive) {
                Task { await eliminarProducto() }
            }
            Button("Cancelar", role: .cancel) { }
        }
        .alert("Editar producto", isPresented: $mostrarAviso) {
            Button("Entendido", role: .cancel) {
                if cambiosGuardados {
                    dismiss()
                }
            }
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

                    Text(categoriaSeleccionada.isEmpty
                         ? "Seleccionar categoría"
                         : categoriaSeleccionada)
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
            confirmarEliminacion = true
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
            Task { await guardarCambios() }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(.white)
    }

    // MARK: - Actualizar (servidor y luego SwiftData)

    @MainActor
    private func guardarCambios() async {
        let nombreLimpio = nombre.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !nombreLimpio.isEmpty,
              let precioNumerico = Double(precio.replacingOccurrences(of: ",", with: ".")),
              precioNumerico > 0,
              let stockNumerico = Int(stock),
              stockNumerico >= 0,
              let categoria = categoriasDeTienda.first(where: { $0.nombre == categoriaSeleccionada })
        else {
            mostrar("Completa correctamente los campos y selecciona una categoría.")
            return
        }

        guard !tokenUsuario.isEmpty,
              let idProducto = producto.idServidor,
              let tiendaId = tienda.idServidor else {
            mostrar("No se encontró la sesión o el identificador.")
            return
        }

        procesando = true
        defer { procesando = false }

        let payload = ProductoPayload(
            tipo: "producto",
            tiendaId: tiendaId,
            nombre: nombreLimpio,
            precio: precioNumerico,
            stock: stockNumerico,
            descripcion: descripcion,
            categoria: categoria.nombre,
            nombreImagen: producto.nombreImagen
        )

        do {
            _ = try await APIService.actualizarProducto(
                id: idProducto,
                payload: payload,
                token: tokenUsuario
            )

            producto.nombre = nombreLimpio
            producto.precio = precioNumerico
            producto.stock = stockNumerico
            producto.descripcion = descripcion
            producto.categoria = categoria
            try modelContext.save()

            cambiosGuardados = true
            mostrar("¡Cambios guardados!")
        } catch {
            mostrar("No se pudo actualizar: \(error.localizedDescription)")
        }
    }

    // MARK: - Eliminar (servidor y luego SwiftData)

    @MainActor
    private func eliminarProducto() async {
        guard !tokenUsuario.isEmpty,
              let idProducto = producto.idServidor else {
            mostrar("No se encontró la sesión o el identificador.")
            return
        }

        procesando = true
        defer { procesando = false }

        do {
            try await APIService.eliminarProducto(
                id: idProducto,
                token: tokenUsuario
            )

            modelContext.delete(producto)
            try modelContext.save()
            dismiss()
        } catch {
            mostrar("No se pudo eliminar: \(error.localizedDescription)")
        }
    }

    private func mostrar(_ mensaje: String) {
        mensajeAviso = mensaje
        mostrarAviso = true
    }
}

// MARK: - Preview

#Preview {

    let tienda = Tienda(
        nombreTienda: "Urban Style",
        descripcion: "Moda urbana para todos",
        whatsapp: "999888777"
    )

    let producto = Producto(
        nombre: "Polo Oversize",
        precio: 40,
        stock: 24,
        nombreImagen: "",
        tienda: tienda
    )

    NavigationStack {
        EditarProductoView(tienda: tienda, producto: producto)
    }
    .modelContainer(
        for: [Tienda.self, Producto.self, Categoria.self],
        inMemory: true
    )
}
