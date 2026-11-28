//
//  Order.swift
//  App-LiveCatalog
//
//  Created by Alumno on 21/11/26.
//


import Foundation

// MARK: - Estado del pedido


enum OrderStatus: String, CaseIterable, Identifiable {
    case all = "Todos"
    case pending = "Pendiente de atención"
    case contacted = "Contactado"
    case deliveryPending = "Pendiente de entrega"
    case completed = "Completado"

    var id: String {
        rawValue
    }
}


// MARK: - Producto del pedido

struct OrderItem: Identifiable {
    let id: UUID
    let nombre: String
    let cantidad: Int
    let subtotal: Double

    init(
        id: UUID = UUID(),
        nombre: String,
        cantidad: Int,
        subtotal: Double
    ) {
        self.id = id
        self.nombre = nombre
        self.cantidad = cantidad
        self.subtotal = subtotal
    }
}

// MARK: - Pedido

struct Order: Identifiable {
    let id: UUID
    let numero: String
    let fecha: String
    let cliente: String
    var estado: OrderStatus
    let productos: [OrderItem]

    var total: Double {
        productos.reduce(0) { $0 + $1.subtotal }
    }

    init(
        id: UUID = UUID(),
        numero: String,
        fecha: String,
        cliente: String,
        estado: OrderStatus,
        productos: [OrderItem]
    ) {
        self.id = id
        self.numero = numero
        self.fecha = fecha
        self.cliente = cliente
        self.estado = estado
        self.productos = productos
    }
}
