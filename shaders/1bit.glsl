#vertex
#version 130
#extension GL_ARB_explicit_attrib_location: enable
#extension GL_ARB_explicit_uniform_location: enable

layout(location = 0) in vec3 position;
layout(location = 1) in vec2 in_uv;
layout(location = 2) in vec4 in_modulate; // Currently unused

uniform sampler2D tex;

uniform vec2    viewport_size;
uniform bool    ignore_camera;
uniform mat4    view_transf;
uniform vec4    uniform_modulate;
uniform mat4    model_transf;
uniform float   time;

out vec2 uv;
out vec4 modulate;

void main(){
    gl_Position = vec4( position , 1.0 );
    gl_Position *= model_transf;
    gl_Position *= view_transf;
    gl_Position.xy /= ( viewport_size.xy/2 );
    gl_Position.yz *= -1;
    uv = in_uv;
    modulate = uniform_modulate;
};


#fragment
#version 130
#extension GL_ARB_explicit_uniform_location : enable

in vec2 uv;
in vec4 modulate;

uniform bool tex_is_alpha_mask;
uniform float   time;
uniform sampler2D tex;

uniform vec3 bit0_color = vec3( 0.0980 , 0.0941 , 0.1686 );
uniform vec3 bit1_color = vec3( 0.9647 , 0.9450 , 0.8313 );

out vec4 outColor;

float luminance_from_rgb( vec3 rgb ){
    float R,G,B;
    if( rgb.r <= 0.03928 ){
        R = rgb.r / 12.92;
    }else{
        R = pow( (rgb.r+0.055)/1.055 , 2.4 );
    }

    if( rgb.g <= 0.03928 ){
        G = rgb.g / 12.92;
    }else{
        G = pow( (rgb.g+0.055)/1.055 , 2.4 );
    }

    if( rgb.b <= 0.03928 ){
        B = rgb.b / 12.92;
    }else{
        B = pow( (rgb.b+0.055)/1.055 , 2.4 );
    }

    return 0.2126 * R + 0.7152 * G + 0.0722 * B;
}

void main(){
    vec4 temp_modulate = modulate;

    if(!tex_is_alpha_mask){
        outColor.rgba = temp_modulate * texture(tex,uv);
    }else{
        outColor.rgba = vec4(temp_modulate.rgb, temp_modulate.a * texture(tex,uv).r);
    }

    // Converting to 1bit
    float bright = luminance_from_rgb(outColor.rgb);
    if( bright < 0.1 ){
        outColor.rgb = bit0_color;
    } else {
        outColor.rgb = bit1_color;
    }

    if( outColor.a > 0.5 ) outColor.a = 1.0;
    else outColor.a = 0.0;
};
