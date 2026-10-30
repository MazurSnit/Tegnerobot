
FUNCTION_BLOCK DrawnPixelCounter
	
	pixelCount := pixelCount + ABS (posX - targetPosX);
	
	IF pixelCount > 200 THEN
		pixelLimitReached := TRUE;
	END_IF
	
	IF reset THEN
		pixelCount := 0;
		pixelLimitReached := FALSE;
	END_IF
	
	
END_FUNCTION_BLOCK
