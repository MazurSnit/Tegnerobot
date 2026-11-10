
ACTION resumeInitial:

		(*	---   Resume (Saved pos)   --- 	*)
		
	resumeStep := X_TO_SAVED;
	
	savedPosX := 0;
	savedPosY := 0;
	savedPenUp := TRUE;
	
	
END_ACTION
	



ACTION resumeDrawing:

	(*   ---------------   RESUME   ---------------   *)

	CASE (resumeStep) OF
				
				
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
				resumeStep := PEN_TO_SAVED;
				axis := Z_AXIS;
						
				IF (NOT savedPenUp) THEN
					moves := penSteps;
					isPenUp := FALSE;
				END_IF
						
			END_IF
						
				
		PEN_TO_SAVED:
			axis := Z_AXIS;
					
			IF (moves = 0) THEN
				phase := DRAW;
				drawingStep := READ_CMD;
				resumeStep := X_TO_SAVED;
			END_IF
				
	END_CASE
	
END_ACTION