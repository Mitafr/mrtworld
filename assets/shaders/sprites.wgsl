struct Camera {
    view_proj: mat4x4<f32>,
};

struct VertexInput {
    @location(0) position: vec3<f32>,
    @location(1) uv: vec2<f32>,
};

struct VertexOutput {
    @builtin(position) position: vec4<f32>,
    @location(0) tex_coords: vec2<f32>,
};

@group(1) @binding(0) var<uniform> camera: Camera;

@vertex
fn vs_main(
    vertex: VertexInput,
    @location(2) t0: vec4<f32>,
    @location(3) t1: vec4<f32>,
    @location(4) t2: vec4<f32>,
    @location(5) t3: vec4<f32>,
    @location(6) tex_index: u32,
) -> VertexOutput {
    var out: VertexOutput;
    var transform: mat4x4<f32> = mat4x4<f32>(t0, t1, t2, t3);
    
    let atlas_width: f32 = 1024.0;
    let atlas_height: f32 = 1024.0;
    let tile_size: f32 = 32.0;

    out.position = camera.view_proj * transform * vec4<f32>(vertex.position, 1.0);

    let tiles_per_row: u32 = u32(atlas_width / tile_size);

    let tile_x: f32 = f32(tex_index % tiles_per_row);
    let tile_y: f32 = f32(tex_index / tiles_per_row);
    
    let uv_per_tile_x: f32 = tile_size / atlas_width;
    let uv_per_tile_y: f32 = tile_size / atlas_height;

    out.tex_coords = vec2<f32>(
        vertex.uv.x * uv_per_tile_x + tile_x * uv_per_tile_x,
        vertex.uv.y * uv_per_tile_y + tile_y * uv_per_tile_y
    );

    return out;
}

@group(0) @binding(0) var my_texture: texture_2d<f32>;
@group(0) @binding(1) var my_sampler: sampler;

@fragment
fn fs_main(input: VertexOutput) -> @location(0) vec4<f32> {
    return textureSample(my_texture, my_sampler, input.tex_coords);
}
