//
//  SincronizacionRepository.swift
//  App-LiveCatalog
//
//  Created by Alumno on 5/12/26.
//

import Foundation
import SwiftData

enum SincronizacionRepository {

    @MainActor
    static func sincronizar(
        tienda: Tienda,
        token: String,
        context: ModelContext
    ) async throws {

        guard let tiendaId = tienda.idServidor else { return }

        // Descargar solo lo de esta tienda
        let categoriasRemotas = try await APIService
            .obtenerCategorias(token: token)
            .filter { $0.payload.tiendaId == tiendaId }

        let productosRemotos = try await APIService
            .obtenerProductos(token: token)
            .filter { $0.payload.tiendaId == tiendaId }

        // 1. Categorías
        var categorias = try context.fetch(FetchDescriptor<Categoria>())
            .filter { $0.tienda?.idServidor == tiendaId }

        for remota in categoriasRemotas {
            if let local = categorias.first(where: {
                $0.idServidor == remota.id || $0.nombre == remota.payload.nombre
            }) {
                local.idServidor = remota.id
                local.nombre = remota.payload.nombre
            } else {
                let nueva = Categoria(nombre: remota.payload.nombre, tienda: tienda)
                nueva.idServidor = remota.id
                context.insert(nueva)
                categorias.append(nueva)
            }
        }

        // 2. Productos: actualizar o insertar
        let productos = try context.fetch(FetchDescriptor<Producto>())
            .filter { $0.tienda?.idServidor == tiendaId }

        for remoto in productosRemotos {
            let datos = remoto.payload
            let categoria = categorias.first { $0.nombre == datos.categoria }

            if let local = productos.first(where: { $0.idServidor == remoto.id }) {
                local.nombre = datos.nombre
                local.precio = datos.precio
                local.stock = datos.stock
                local.descripcion = datos.descripcion
                local.nombreImagen = datos.nombreImagen
                local.categoria = categoria
            } else {
                context.insert(Producto(
                    idServidor: remoto.id,
                    nombre: datos.nombre,
                    precio: datos.precio,
                    stock: datos.stock,
                    descripcion: datos.descripcion,
                    nombreImagen: datos.nombreImagen,
                    tienda: tienda,
                    categoria: categoria
                ))
            }
        }

        // 3. Quitar los que ya no existen en el servidor
        let idsRemotos = Set(productosRemotos.map { $0.id })

        for local in productos where !idsRemotos.contains(local.idServidor ?? "") {
            context.delete(local)
        }

        try context.save()
    }
}
