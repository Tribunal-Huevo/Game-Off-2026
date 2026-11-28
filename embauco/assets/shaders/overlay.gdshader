// 1º Antes de crear este shader:
// - Añadir en la cámara de la escena/jugador un MeshInstance3D
// - En el MeshInstance3D:
//		* Ponerle una malla de Quad de 2x2
//		* Activar Flip Faces
//		* En Geometry aumentar el Extra Cull al máximo
//		* Asignarle un material Shader y crear este nuevo shader
shader_type spatial;
// Hacemos que este Quad no se vea (si no, ocuparía toda la pantalla) y desactivamos la niebla
// Añadimos depth_draw_never para que no corrompa el búfer de profundidad del mundo
//render_mode unshaded, fog_disabled, depth_draw_never;
render_mode unshaded, fog_disabled, depth_draw_never, blend_mix;

// Los Uniform son variables que exponemos para poder ser editadas en el Editor 
uniform sampler2D screen_texture : hint_screen_texture; // lo necesitamos para poder reducir posteriormente su resolución de píxeles
uniform float pixel_size : hint_range(0.0, 20.0, 0.1); // Rango(inicio, fin, steps)
uniform float color_level : hint_range(0.0, 100.0, 1.0); 
uniform vec2 gamma; // Intensidad de los colores. (x -> Luces) (y -> sombras)
uniform float fade : hint_range(0.0, 1.0) = 0.0; // Para el fade a negro

void vertex() {
	// Posiciona el Quad siempre enfrente de la pantalla porque mantiene las coordenadas X e Y iguales pero le metemos a la Z 1.0
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
	vec2 pixelated_uv = SCREEN_UV;
	vec2 text_size = vec2(textureSize(screen_texture, 0));
	
	// Si pixel_size es 0.0, usamos las UV normales (sin pixelar)
	if (pixel_size > 0.0) 
	{
		// 1º Para pixelar lo que vemos necesitamos dividir la textura propia de la pantalla entre el tamaño de pixel escogido
		vec2 pixel_count = text_size / (pixel_size * 2.0); // multiplicamos por 2 para que resulte siempre en enteros
		// Con la función floor acortamos a nº enteros
		pixelated_uv = floor(SCREEN_UV * pixel_count) / pixel_count; 
	}
	vec4 color = texture(screen_texture, pixelated_uv);
	
	// 2º Ajustar el Gamma In (Luces. Antes de la posterización)
	color.rgb = pow(color.rgb, vec3(gamma.x));
	
	// 3º Posterización: Para reducir la cantidadde colores debemos hacer un proceso similar
	// Si color_level >= 100.0, se salta la posterización manteniendo la escala original
	if (color_level < 100.0) 
	{
		float grayscale = max(color.r, max(color.g, color.b)); // pillamos el valor máximo de entre los 3 canales RGB
		if (grayscale > 0.0001) 
		{
			// Debemos decidir si quedarnos con el color más alto o el más bajo truncados
			float lower = floor(grayscale * color_level) / color_level;
			float higher = ceil(grayscale * color_level) / color_level;
			
			// Checkeamos el grayscale y vemos cuál está más cerca, para seleccionar ese valor
			float lower_diff = abs(lower - grayscale);
			float higher_diff = abs(higher - grayscale);
			
			float level = lower_diff < higher_diff ? lower : higher;
			float adjustment = level / grayscale;
			color.rgb *= adjustment;
		}
		
	}

	// 4º Ajustar el Gamma Out (Sombras. Después de la posterización)
	color.rgb = pow(color.rgb, vec3(gamma.y));
	
	// Así asignamos la textura de la pantalla, para verla igual que la veríamos sin modificar nada de sus coordenadas UV
	// vec4 color = texture(screen_texture, SCREEN_UV);
	
	// 5º Fade progresivo a negro (0.0 = normal, 1.0 = negro total)
	color.rgb = mix(color.rgb, vec3(0.0), fade);

	ALBEDO = color.rgb;
	ALPHA = color.a;
}
