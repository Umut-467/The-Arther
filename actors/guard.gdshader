shader_type canvas_item;
render_mode unshaded;

// The supplied JPG is kept intact. The white matte only surrounds the sprite.
// Keep highlights in both wraps and the eye, including their white pixels.
uniform bool jersey = true;
void fragment(){
	vec2 p=UV*vec2(1060.0,1536.0);
	vec3 c=texture(TEXTURE,UV).rgb;
	bool wrap=(p.x>165.0 && p.x<432.0 && p.y>450.0 && p.y<615.0)
		|| (p.x>663.0 && p.x<865.0 && p.y>568.0 && p.y<680.0);
	bool eye=p.x>430.0 && p.x<609.0 && p.y>215.0 && p.y<321.0;
	if(!wrap && !eye && min(min(c.r,c.g),c.b)>.74) discard;
	if(wrap && p.x>825.0 && p.y<606.0 && min(min(c.r,c.g),c.b)>.74 && p.x>p.y+254.0) discard;
	// Layer the fitted training singlet over the torso without altering the silhouette.
	float hem=467.0-abs(p.x-530.0)*.75;
	bool shirt=p.y<779.0 && p.x<606.0 && p.x>256.0 &&
		((p.y>hem && p.x>385.0 && p.y>390.0 && (p.x<574.0 || p.y<560.0)) ||
		(p.y>624.0 && p.x<572.0 && p.x>250.0) ||
		(p.x>361.0 && p.x<423.0 && p.y>326.0 && p.y<435.0));
	if(jersey && shirt && c.r>.16 && c.b<c.r*.78){
		c*=vec3(1.02,.79,.38);
		if(abs(p.y-hem)<15.0 && p.y<500.0 || p.y>754.0)c*=vec3(.80,.25,.35);
	}
	COLOR=vec4(c,COLOR.a);
}
