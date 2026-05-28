shader_type canvas_item;

// Mismas variables uniform que en tu imagen
uniform float shake_intensity = 0.1; // Valor predeterminado más bajo para TileMap
uniform float shake_speed = 20.0;

void vertex() {
	// 1. Inicializamos el movimiento como 0
	vec2 shake = vec2(0.0);
	
	// 2. ADAPTACIÓN CLAVE: Usamos UV en lugar de VERTEX.y
	// UV.y va de 0.0 (arriba de la celda) a 1.0 (abajo de la celda).
	// Queremos mover lo que está ARRIBA de la mitad del tile.
	
	// 'UV.y < 0.5' significa: "si el píxel está en la mitad superior del tile"
	if (UV.y < 0.5) {
		// Esta línea es casi igual a la de tu imagen, pero simplificada
		shake.x = sin(TIME * shake_speed) * shake_intensity;
	}
	
	// 3. Aplicamos el movimiento al vértice
	VERTEX.xy += shake;
}