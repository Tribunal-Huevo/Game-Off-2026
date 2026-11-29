// Shader 3D espacial para dibujar un borde animado con ruido en espiral sobre un QuadMesh
shader_type spatial;

// unshaded: sin iluminación/sombras; blend_mix: mezcla con transparencia ALPHA; cull_disabled: visible por ambas caras
render_mode unshaded, blend_mix, cull_disabled;

// Color y transparencia (alfa) del borde, expuestos en el Inspector
uniform vec4 outline_color : source_color = vec4(1.0, 0.85, 0.1, 1.0);
// Grosor base del marco en coordenadas UV
uniform float border_width : hint_range(0.005, 0.2) = 0.035;
// Intensidad con la que el ruido deforma el grosor del borde
uniform float noise_strength : hint_range(0.0, 0.05) = 0.015;
// Cantidad de vueltas que da la espiral alrededor del centro
uniform float spiral_turns : hint_range(0.0, 12.0) = 3.0;
// Velocidad (y sentido si es negativo) de giro de la espiral con TIME
uniform float spiral_speed = 3.0;
// Escala/frecuencia del ruido radial
uniform float noise_scale = 18.0;
// Interruptor para activar o desactivar el borde desde el Inspector o desde código
uniform bool enabled = true;

// Genera un valor pseudoaleatorio determinista en [0.0, 1.0] a partir de una coordenada 2D (sin texturas)
float hash21(vec2 p) {
	// Separa la parte decimal tras escalar con números arbitrarios para romper patrones obvios
	p = fract(p * vec2(123.34, 456.21));
	// Mezcla las componentes X e Y mediante producto escalar
	p += dot(p, p + 45.32);
	// Devuelve la parte decimal del producto final en [0.0, 1.0]
	return fract(p.x * p.y);
}

// Genera un ruido continuo ("value noise") interpolando valores entre las esquinas de cada celda
float value_noise(vec2 p) {
	// Coordenada entera de la celda actual
	vec2 i = floor(p);
	// Posición relativa dentro de la celda en [0.0, 1.0]
	vec2 f = fract(p);
	// Curva de suavizado (equivalente a smoothstep) para evitar cortes bruscos entre celdas
	vec2 u = f * f * (3.0 - 2.0 * f);

	// Valores aleatorios en las 4 esquinas de la celda
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));

	// Interpola primero en X (arriba y abajo) y luego en Y
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

// Se ejecuta por cada píxel (fragmento) que cubre la malla
void fragment() {
	// Si el borde está desactivado, descarta el píxel y no dibuja nada
	if (!enabled) {
		discard;
	}

	// Distancia mínima al borde izquierdo/derecho (UV.x en [0, 1])
	float dist_x = min(UV.x, 1.0 - UV.x);
	// Distancia mínima al borde inferior/superior (UV.y en [0, 1])
	float dist_y = min(UV.y, 1.0 - UV.y);
	// Distancia final a cualquiera de los 4 bordes del Quad (0.0 en el borde, ~0.5 en el centro)
	float edge_dist = min(dist_x, dist_y);

	// Centra las UV en (0.0, 0.0) en el medio del Quad
	vec2 centered = UV - vec2(0.5);
	// Ángulo polar alrededor del centro en radianes [-PI, PI]
	float angle = atan(centered.y, centered.x);
	// Distancia radial desde el centro del Quad
	float radius = length(centered);

	// Coordenada en espiral: combina ángulo, curvatura con el radio y rotación continua con TIME
	float spiral_coord = angle * spiral_turns + radius * 10.0 - TIME * spiral_speed;
	// Coordenadas 2D para muestrear el ruido, desplazadas levemente con el tiempo
	vec2 noise_uv = vec2(spiral_coord, radius * noise_scale) + vec2(TIME * 0.8);
	// Convierte el ruido de [0.0, 1.0] a [-1.0, 1.0] para poder sumar o restar grosor
	float n = value_noise(noise_uv) * 2.0 - 1.0;

	// Grosor dinámico del borde, garantizando un mínimo de 0.002 para que no sea negativo
	float dynamic_width = max(0.002, border_width + n * noise_strength);

	// Si el píxel está más adentro que el grosor dinámico, se descarta para dejar ver el interior de la carta
	if (edge_dist > dynamic_width) {
		discard;
	}

	// Pequeña variación de brillo [0.85, 1.10] basada en otra muestra de ruido para dar textura al borde
	float brightness = 0.85 + 0.25 * value_noise(noise_uv * 1.5);
	// Color final del borde
	ALBEDO = outline_color.rgb * brightness;
	// Transparencia final del borde
	ALPHA = outline_color.a;
}