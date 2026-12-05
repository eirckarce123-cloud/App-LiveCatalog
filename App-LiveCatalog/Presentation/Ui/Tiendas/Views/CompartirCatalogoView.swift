//
//  CompartirCatalogoView.swift
//  App-LiveCatalog
//
//  Created by Alumno on 21/11/26.
//

import SwiftData
import SwiftUI
import CoreImage
import CoreImage.CIFilterBuiltins
import UIKit

struct CompartirCatalogoView: View {

    let tienda: Tienda

    @Environment(\.dismiss) private var dismiss

    @State private var enlaceCopiado = false
    @State private var mostrarVistaCliente = false
    @Query private var todosLosProductos: [Producto]
    @State private var pedirDatos = false
    @State private var correo = ""
    @State private var clave = ""
    @State private var aviso = ""

    // Enlace público de esta tienda
    private var enlaceCatalogo: String {
        "https://eirckarce123-cloud.github.io/catalogo/?tienda=\(tienda.idServidor ?? "")"
    }
    
    private let colorPrincipal = Color(
        red: 87 / 255,
        green: 64 / 255,
        blue: 245 / 255
    )

    private let colorFondo = Color(
        red: 250 / 255,
        green: 250 / 255,
        blue: 250 / 255
    )

    private var iniciales: String {
        let palabras = tienda.nombreTienda.split(separator: " ")

        return String(
            palabras.prefix(2).compactMap { $0.first }
        ).uppercased()
    }

    var body: some View {
        VStack(spacing: 0) {

            // MARK: - Encabezado

            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.primary)
                }

                Spacer()

                Text("Compartir catálogo")
                    .font(.title3.bold())

                Spacer()

                Image(systemName: "chevron.left")
                    .opacity(0)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)

            Divider()

            // MARK: - Contenido

            ScrollView {
                VStack(spacing: 24) {

                    encabezadoCelebracion

                    tarjetaCatalogo

                    tarjetaEnlace

                    tarjetaQR

                    botonesAccion
                    Button("Publicar catálogo") { pedirDatos = true }
                        .buttonStyle(.borderedProminent)

                    Text(aviso).font(.caption)
                }
                .padding(20)
            }
        }
        .background(colorFondo)
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $mostrarVistaCliente) {
            VistaCatalogoClienteView(tienda: tienda)
        }
        .alert("Publicar catálogo", isPresented: $pedirDatos) {
            TextField("Correo", text: $correo)
                .textInputAutocapitalization(.never)
            SecureField("Contraseña", text: $clave)
            Button("Publicar") {
                Task { @MainActor in
                    aviso = "Publicando..."
                    do {
                        try await SupabaseService.publicar(
                            tienda: tienda,
                            productos: todosLosProductos.filter {
                                $0.tienda?.idServidor == tienda.idServidor
                            },
                            email: correo,
                            password: clave
                        )
                        aviso = "¡Catálogo publicado!"
                    } catch {
                        aviso = "Error: \(error.localizedDescription)"
                    }
                    clave = ""
                }
            }
            Button("Cancelar", role: .cancel) { }
        }
    }

    // MARK: - Encabezado celebratorio

    private var encabezadoCelebracion: some View {
        VStack(spacing: 8) {

            Text("🎉")
                .font(.system(size: 40))

            Text("Tu catálogo está listo")
                .font(.title2.bold())
                .foregroundStyle(.primary)

            Text("Compártelo con tus clientes")
                .font(.subheadline)
                .foregroundStyle(Color.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 12)
    }

    // MARK: - Tarjeta de catálogo

    private var tarjetaCatalogo: some View {
        VStack(spacing: 0) {

            HStack(spacing: 12) {

                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.white.opacity(0.22))
                    .frame(width: 42, height: 42)
                    .overlay {
                        Text(iniciales.isEmpty ? "LC" : iniciales)
                            .font(.headline.bold())
                            .foregroundStyle(.white)
                    }

                VStack(alignment: .leading, spacing: 3) {
                    Text(tienda.nombreTienda)
                        .font(.headline.bold())
                        .foregroundStyle(.white)

                    Text("Catálogo online")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.8))
                }

                Spacer()

                Image(systemName: "storefront")
                    .font(.title2)
                    .foregroundStyle(.white.opacity(0.8))
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(colorPrincipal)

            HStack(spacing: 0) {

                // Producto de ejemplo 1

                ZStack {
                    Color(red: 0.94, green: 0.94, blue: 0.96)

                    Image(systemName: "tshirt.fill")
                        .font(.system(size: 55))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.12), radius: 4)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 135)

                // Producto de ejemplo 2

                ZStack {
                    Color(red: 0.91, green: 0.91, blue: 0.94)

                    VStack(spacing: 8) {
                        Image(systemName: "shippingbox.fill")
                            .font(.system(size: 40))
                            .foregroundStyle(colorPrincipal)

                        Text("Set LEGO Classic")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.primary)

                        Text("500 piezas")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 135)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .background {
            RoundedRectangle(cornerRadius: 20)
                .fill(.white)
                .shadow(color: .black.opacity(0.08), radius: 10, y: 5)
        }
    }

    // MARK: - Tarjeta del enlace

    private var tarjetaEnlace: some View {
        HStack(spacing: 12) {

            VStack(alignment: .leading, spacing: 6) {

                Text("Tu enlace")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Text(enlaceCatalogo.replacingOccurrences(
                    of: "https://",
                    with: ""
                ))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            }

            Spacer(minLength: 4)

            Button {
                UIPasteboard.general.string = enlaceCatalogo

                withAnimation {
                    enlaceCopiado = true
                }

                DispatchQueue.main.asyncAfter(
                    deadline: .now() + 2
                ) {
                    enlaceCopiado = false
                }

            } label: {
                HStack(spacing: 6) {
                    Image(systemName: enlaceCopiado ? "checkmark" : "doc.on.doc")

                    Text(enlaceCopiado ? "Copiado" : "Copiar")
                        .fontWeight(.semibold)
                }
                .font(.subheadline)
                .foregroundStyle(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(colorPrincipal)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding(16)
        .background(Color(red: 0.96, green: 0.96, blue: 0.97))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Tarjeta QR

    private var tarjetaQR: some View {
        VStack(spacing: 12) {

            if let imagenQR = generarQR() {
                Image(uiImage: imagenQR)
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 170, height: 170)
            } else {
                Image(systemName: "qrcode")
                    .font(.system(size: 120))
                    .foregroundStyle(.black)
            }

            Text("Código QR de tu tienda")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.06), radius: 10, y: 4)
    }

    // MARK: - Generar QR

    private func generarQR() -> UIImage? {

        let filtro = CIFilter.qrCodeGenerator()

        filtro.message = Data(enlaceCatalogo.utf8)
        filtro.correctionLevel = "M"

        let contexto = CIContext()

        guard let imagen = filtro.outputImage else {
            return nil
        }

        let imagenEscalada = imagen.transformed(
            by: CGAffineTransform(scaleX: 10, y: 10)
        )

        guard let cgImagen = contexto.createCGImage(
            imagenEscalada,
            from: imagenEscalada.extent
        ) else {
            return nil
        }

        return UIImage(cgImage: cgImagen)
    }

    // MARK: - Botones inferiores

    private var botonesAccion: some View {
        VStack(spacing: 12) {

            ShareLink(item: enlaceCatalogo) {
                HStack(spacing: 10) {
                    Image(systemName: "square.and.arrow.up")

                    Text("Compartir catálogo")
                        .fontWeight(.bold)
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(colorPrincipal)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(
                    color: colorPrincipal.opacity(0.25),
                    radius: 8,
                    y: 4
                )
            }

            Button {
                mostrarVistaCliente = true
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "eye")

                    Text("Ver como cliente")
                        .fontWeight(.semibold)
                }
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(
                    Color(red: 0.96, green: 0.96, blue: 0.97)
                )
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
        }
    }
}

// MARK: - Vista previa del cliente

struct VistaCatalogoClienteView: View {

    let tienda: Tienda

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {

                Image(systemName: "storefront")
                    .font(.system(size: 45))
                    .foregroundStyle(
                        Color(red: 87 / 255, green: 64 / 255, blue: 245 / 255)
                    )

                Text(tienda.nombreTienda)
                    .font(.title.bold())

                Text(tienda.descripcion.isEmpty
                     ? "Bienvenido a nuestra tienda."
                     : tienda.descripcion)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                Text("Vista previa del catálogo")
                    .font(.headline)

                Spacer()
            }
            .padding(24)
            .navigationTitle("Vista del cliente")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cerrar") {
                        dismiss()
                    }
                }
            }
        }
    }
}
