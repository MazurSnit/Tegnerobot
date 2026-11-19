
FUNCTION_BLOCK DrawnPixelCounter
	
	(* 	----------   PIXEL COUNTER   ----------	
	
		Counts every pixel, when PEN is down and drawing. 
		When LIMIT is reached, it sets pixelLimitReached TO TRUE tiggering a SHARPENING in CYCLIC. *)
	
	
	pixelCount := pixelCount + ABS (posX - targetPosX) + ABS (posY - targetPosY);  // Count pixels drawn on X and Y.
	
	(* Show when the count reaches the limit. *)
	IF pixelCount >= pixelLimit THEN  
		pixelLimitReached := TRUE;
	END_IF
	
	(* Reset counter when reset = TRUE. *)
	IF reset THEN  // 
		pixelCount := 0;
		pixelLimitReached := FALSE;
	END_IF

END_FUNCTION_BLOCK
