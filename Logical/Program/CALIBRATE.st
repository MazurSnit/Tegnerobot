

ACTION calibrateInitial:
	

	
	(*	---   Calibrate   ---	 *)
	
	calibrationStep := X_TO_ZERO;

	
END_ACTION



ACTION calibratePen:

	(*   ---------------   CALIBRATE   ---------------   *)
	CASE (calibrationStep) OF
				
		X_TO_ZERO:
					
			axis := X_AXIS;
					
			IF (moves = 0) THEN
				calibrationStep := Y_TO_ZERO;
						
				axis := Y_AXIS;
				moves := (0 - posY) * stepsPerPixel;
				posY := 0;
			END_IF
					
						
		Y_TO_ZERO:
					
			axis := Y_AXIS;
					
			IF (moves = 0) THEN
				calibrationStep := Z_TO_PAPER_STOP;
			END_IF
									
				
		Z_TO_PAPER_STOP:
				
			axis := Z_AXIS;

			IF (I_Endstop_Pen) THEN
				moves := 100;
			ELSE
				moves := -penLift;
				calibrationStep := Z_LIFT;
						
			END_IF
				
	
		Z_LIFT:
			axis := Z_AXIS;

			IF (moves = 0) THEN
				phase := RESUME;
				resumeStep := X_TO_SAVED;
				calibrationStep := X_TO_ZERO;
				isPenUp := TRUE;

				axis := X_AXIS;
				moves := (savedPosX - posX) * stepsPerPixel;
				posX := savedPosX;
			END_IF
			
	END_CASE
			
	
END_ACTION