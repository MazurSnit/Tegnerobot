
ACTION resumeDrawing:

	(*   ---------------   RESUME   ---------------   *)

	CASE resumeStep OF
				
				
		X_TO_SAVED:
			axis := X_AXIS;
					
			IF (moves = 0) THEN
				resumeStep := Y_TO_SAVED;
				axis := Y_AXIS;
				moves := (savedPosY - posY) * stepsPerPixel;
				posY := savedPosY;
			END_IF
					
						
		Y_TO_SAVED:	
			axis := Y_AXIS;
						
			IF (moves = 0) THEN
				resumeStep := Z_TO_SAVED;
				axis := Z_AXIS;
						
				IF (NOT savedPenUp) THEN
					moves := penSteps;
					isPenUp := FALSE;
				END_IF
						
			END_IF
						
				
		Z_TO_SAVED:
			axis := Z_AXIS;
					
			IF (moves = 0) THEN
				phase := DRAW;
				drawStep := READ_CMD;
				resumeStep := X_TO_SAVED;
			END_IF
				
	END_CASE
	
END_ACTION