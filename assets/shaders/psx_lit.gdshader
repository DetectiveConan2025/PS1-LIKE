// Shader PSX "rimasterizzato" per superfici illuminate.
// - vertex snapping leggero (tremolio dei vertici tipico PS1)
// - texture nearest, con mappatura affine opzionale e attenuata
// - mappatura triplanare in coordinate mondo per le stanze (CSG/blocchi)
// - illuminazione per-pixel di Godot, quindi ombre vere delle luci
shader_type spatial;
render_mode diffuse_lambert, specular_disabled, cull_back;

uniform vec4 albedo_color : source_color = vec4(1.0);
uniform sampler2D albedo_texture : source_color, filter_nearest_mipmap, repeat_enable;
uniform bool use_texture = true;
// Triplanare: utile per pareti e pavimenti costruiti a blocchi.
uniform bool triplanar = false;
uniform float triplanar_tile_meters = 1.0;
uniform vec2 uv_scale = vec2(1.0);
// Snapping: risoluzione della griglia su cui "agganciare" i vertici.
uniform vec2 snap_resolution = vec2(320.0, 240.0);
uniform float snap_strength : hint_range(0.0, 1.0) = 1.0;
// Mappatura affine (deformazione texture PS1): 0 = disattiva.
uniform float affine_strength : hint_range(0.0, 1.0) = 0.0;
uniform vec4 emission_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float emission_energy = 0.0;
uniform float roughness_value : hint_range(0.0, 1.0) = 0.9;

varying vec3 world_pos;
varying vec3 world_normal;
varying vec3 affine_uv;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec4 clip = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	if (snap_strength > 0.0 && clip.w > 0.0) {
		vec2 ndc = clip.xy / clip.w;
		vec2 snapped = floor(ndc * snap_resolution * 0.5 + 0.5) / (snap_resolution * 0.5);
		clip.xy = mix(ndc, snapped, snap_strength) * clip.w;
	}
	POSITION = clip;
	affine_uv = vec3(UV * uv_scale * clip.w, clip.w);
}

vec4 sample_triplanar() {
	vec3 n = abs(world_normal);
	n = pow(n, vec3(8.0));
	n /= (n.x + n.y + n.z);
	vec3 p = world_pos / triplanar_tile_meters;
	vec4 x = texture(albedo_texture, vec2(-p.z * sign(world_normal.x), -p.y));
	vec4 y = texture(albedo_texture, p.xz);
	vec4 z = texture(albedo_texture, vec2(p.x * sign(world_normal.z), -p.y));
	return x * n.x + y * n.y + z * n.z;
}

void fragment() {
	vec4 tex = vec4(1.0);
	if (use_texture) {
		if (triplanar) {
			tex = sample_triplanar();
		} else {
			vec2 persp_uv = UV * uv_scale;
			vec2 aff_uv = affine_uv.xy / affine_uv.z;
			tex = texture(albedo_texture, mix(persp_uv, aff_uv, affine_strength));
		}
	}
	vec4 c = tex * albedo_color;
	ALBEDO = c.rgb;
	ROUGHNESS = roughness_value;
	EMISSION = emission_color.rgb * emission_energy;
}
