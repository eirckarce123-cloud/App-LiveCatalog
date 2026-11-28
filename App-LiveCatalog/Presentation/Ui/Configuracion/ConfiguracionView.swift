//
//  Configuracion.swift
//  App-LiveCatalog
//
//  Created by Alumno on 21/11/26.
//


import SwiftUI

struct ConfiguracionView: View {

    let tienda: Tienda

    var onEditarInformacion: () -> Void
    var onPersonalizar: () -> Void
    var onCompartirCatalogo: () -> Void
    var onCerrarSesion: () -> Void

    @State private var mostrarConfirmacion = false

    private var colorPrincipal: Color {
        Color(hex: tienda.colorPrincipalHex)
    }

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 24) {

                // Encabezado
                VStack(alignment: .leading, spacing: 14) {

                    Text("Configuración")
                        .font(.system(size: 30, weight: .bold))
                        .foregroundStyle(.primary)

                    Divider()
                }

                // Información de la tienda
                VStack(alignment: .leading, spacing: 14) {

                    Text("MI TIENDA")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.secondary)

                    VStack(spacing: 0) {

                        ConfiguracionFila(
                            icono: "storefront",
                            titulo: "Información de la tienda",
                            detalle: "Nombre, descripción y WhatsApp",
                            color: colorPrincipal,
                            accion: onEditarInformacion
                        )

                        Divider().padding(.leading, 58)

                        ConfiguracionFila(
                            icono: "paintpalette",
                            titulo: "Apariencia de la tienda",
                            detalle: "Logo, colores y estilo",
                            color: colorPrincipal,
                            accion: onPersonalizar
                        )
                    }
                    .background(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .shadow(color: .black.opacity(0.04),
                            radius: 8, x: 0, y: 3)
                }

                // Compartir catálogo
                VStack(alignment: .leading, spacing: 14) {

                    Text("DIFUSIÓN")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.secondary)

                    ConfiguracionFila(
                        icono: "square.and.arrow.up",
                        titulo: "Compartir catálogo",
                        detalle: "Comparte tu tienda con tus clientes",
                        color: colorPrincipal,
                        accion: onCompartirCatalogo
                    )
                    .background(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .shadow(color: .black.opacity(0.04),
                            radius: 8, x: 0, y: 3)
                }

                // Cuenta
                VStack(alignment: .leading, spacing: 14) {

                    Text("CUENTA")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.secondary)

                    Button {
                        mostrarConfirmacion = true
                    } label: {

                        HStack(spacing: 14) {

                            Image(systemName: "rectangle.portrait.and.arrow.right")
                                .font(.system(size: 19))
                                .foregroundStyle(Color.red)
                                .frame(width: 42, height: 42)
                                .background(Color.red.opacity(0.08))
                                .clipShape(RoundedRectangle(cornerRadius: 12))

                            Text("Cerrar sesión")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.red)

                            Spacer()

                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                        }
                        .padding(15)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .background(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .shadow(color: .black.opacity(0.04),
                            radius: 8, x: 0, y: 3)
                }
            }
            .padding(20)
        }
        .background(Color(hex: "#FAFAFA"))
        .alert("¿Cerrar sesión?", isPresented: $mostrarConfirmacion) {

            Button("Cancelar", role: .cancel) {}

            Button("Cerrar sesión", role: .destructive) {
                onCerrarSesion()
            }

        } message: {
            Text("¿Estás seguro de que deseas salir de tu cuenta?")
        }
    }
}


// MARK: - Fila reutilizable

struct ConfiguracionFila: View {

    let icono: String
    let titulo: String
    let detalle: String
    let color: Color
    let accion: () -> Void

    var body: some View {

        Button(action: accion) {

            HStack(spacing: 14) {

                Image(systemName: icono)
                    .font(.system(size: 19))
                    .foregroundStyle(color)
                    .frame(width: 42, height: 42)
                    .background(color.opacity(0.10))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                VStack(alignment: .leading, spacing: 4) {

                    Text(titulo)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)

                    Text(detalle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            .padding(15)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

