#version 330

in vec2 fragTexCoord;
in vec4 fragColor;

uniform sampler2D texture0;
uniform vec4 colDiffuse;
uniform vec2 center;
uniform float radius;
uniform float dim;

out vec4 finalColor;

void main()
{
    vec4 c = texture(texture0, fragTexCoord) * colDiffuse * fragColor;
    float d = distance(gl_FragCoord.xy, center);
    float m = 1.0 - smoothstep(radius - 2.0, radius, d);
    finalColor = vec4(c.rgb * mix(dim, 1.0, m), c.a);
}
