shader_type canvas_item;

void vertex() {
    // Distort vertex position using a sine wave based on time and vertical position
    VERTEX.y += sin(VERTEX.x*10.+TIME*10.)*50. ;
	VERTEX.xy*=1.+abs(sin(TIME*10.))*0.2;
}

void fragment() {
	
	
	//COLOR = vec4(1.);
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
