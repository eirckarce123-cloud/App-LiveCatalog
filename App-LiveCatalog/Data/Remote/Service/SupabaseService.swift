//
//  SupabaseService.swift
//  App-LiveCatalog
//
//  Created by Alumno on 5/12/26.
//

import Foundation

enum SupabaseService {

    static let base = "https://lzjczfvvwkmorprzjxzr.supabase.co"
    static let clave = "sb_publishable_dvomZFwqvUnGd6rvERALXg_W2Smv2vd"

    private static func enviar(
        _ ruta: String,
        metodo: String = "POST",
        token: String? = nil,
        cuerpo: Any? = nil,
        prefer: String? = nil
    ) async throws -> Data {
        var s = URLRequest(url: URL(string: base + ruta)!)
        s.httpMethod = metodo
        s.setValue(clave, forHTTPHeaderField: "apikey")
        s.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token { s.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization") }
        if let prefer { s.setValue(prefer, forHTTPHeaderField: "Prefer") }
        if let cuerpo { s.httpBody = try JSONSerialization.data(withJSONObject: cuerpo) }

        let (datos, respuesta) = try await URLSession.shared.data(for: s)

        guard let http = respuesta as? HTTPURLResponse,
              (200...299).contains(http.statusCode) else {
            throw NSError(domain: "Supabase", code: 1, userInfo: [
                NSLocalizedDescriptionKey: String(data: datos, encoding: .utf8) ?? "Error"
            ])
        }
        return datos
    }

    static func publicar(
        tienda: Tienda,
        productos: [Producto],
        email: String,
        password: String
    ) async throws {
        guard let tiendaId = tienda.idServidor else { throw URLError(.badURL) }

        // 1. Iniciar sesión en Supabase
        let datos = try await enviar(
            "/auth/v1/token?grant_type=password",
            cuerpo: ["email": email, "password": password]
        )
        let json = try JSONSerialization.jsonObject(with: datos) as? [String: Any]
        guard let token = json?["access_token"] as? String else {
            throw URLError(.userAuthenticationRequired)
        }

        // 2. Crear o actualizar la tienda
        _ = try await enviar(
            "/rest/v1/tiendas",
            token: token,
            cuerpo: [
                "id": tiendaId,
                "nombre": tienda.nombreTienda,
                "descripcion": tienda.descripcion,
                "whatsapp": tienda.whatsapp,
                "color": tienda.colorPrincipalHex
            ],
            prefer: "resolution=merge-duplicates"
        )

        // 3. Reemplazar los productos
        _ = try await enviar(
            "/rest/v1/productos?tienda_id=eq.\(tiendaId)",
            metodo: "DELETE",
            token: token
        )

        let filas: [[String: Any]] = productos.compactMap { p in
            guard let id = p.idServidor else { return nil }
            return [
                "id": id,
                "tienda_id": tiendaId,
                "nombre": p.nombre,
                "precio": p.precio,
                "stock": p.stock,
                "descripcion": p.descripcion,
                "categoria": p.categoria?.nombre ?? "Sin categoría"
            ]
        }

        if !filas.isEmpty {
            _ = try await enviar("/rest/v1/productos", token: token, cuerpo: filas)
        }
    }
}
