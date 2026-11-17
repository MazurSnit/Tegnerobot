
ACTION calibratePen:

	(*   ---------------   CALIBRATE   ---------------   *)
	CASE calibrateStep OF
				
		X_TO_ZERO:
					
			axis := X_AXIS;
					
			IF (moves = 0) THEN
				calibrateStep := Y_TO_ZERO;
						
				axis := Y_AXIS;
				moves := (0 - posY) * 100; // Var stepsPerPixel
				posY := 0;
			END_IF
					
						
		Y_TO_ZERO:
					
			axis := Y_AXIS;
					
			IF (moves = 0) THEN
				calibrateStep := Z_TO_PAPER_STOP;
			END_IF
									
				
		Z_TO_PAPER_STOP:
				
			axis := Z_AXIS;

			IF (I_Endstop_Pen) THEN
				moves := searchMoves;
			ELSE
				moves := -penLift;
				calibrateStep := Z_LIFT;
						
			END_IF
				
	
		Z_LIFT:
			axis := Z_AXIS;

			IF (moves = 0) THEN
				phase := RESUME;
				resumeStep := X_TO_SAVED;
				calibrateStep := X_TO_ZERO;
				isPenUp := TRUE;

				axis := X_AXIS;
				moves := (savedPosX - posX) * stepsPerPixel;
				posX := savedPosX;
				
				debugZUp := 0;
				debugZDown := 0;
			END_IF
			
	END_CASE
			
	
END_ACTION