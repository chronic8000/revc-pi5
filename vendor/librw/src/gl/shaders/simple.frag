uniform sampler2D tex0;

#ifdef GL_ES
precision mediump float;
#endif

FSIN vec4 v_color;
FSIN vec2 v_tex0;
FSIN float v_fog;

void
main(void)
{
	vec4 texColor = texture(tex0, vec2(v_tex0.x, 1.0-v_tex0.y));
	DoAlphaTest(texColor.a * v_color.a);

	vec4 color = v_color * texColor;
	color.rgb = mix(u_fogColor.rgb, color.rgb, v_fog);
	FRAGCOLOR(color);
}

