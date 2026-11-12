(*	----------   PIXEL COUNTER   ----------	 *)

(*	Counts every pixel, when PEN is down and drawing. 
	When limit is reached, it triggeres a SHARPENING. *)

FUNCTION_BLOCK DrawnPixelCounter
	
	pixelCount := pixelCount + ABS (posX - targetPosX) + ABS (posY - targetPosY);
	
	IF pixelCount > pixelLimit THEN
		pixelLimitReached := TRUE;
	END_IF
	
	IF reset THEN
		pixelCount := 0;
		pixelLimitReached := FALSE;
	END_IF
	
	
END_FUNCTION_BLOCK
