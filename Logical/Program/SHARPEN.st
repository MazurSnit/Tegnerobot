

ACTION sharpenInitial:

		(*  ---   Sharpen   ---	*)
	
	sharpeningStep := Z_UP_BEFORE_SHARPEN;
	
	needsSharpening := FALSE;
	timer(IN := FALSE, PT := T#3s);
	
END_ACTION
	



ACTION sharpenPen: 
	
(*   ---------------   SHARPEN   ---------------   *)
	CASE (sharpeningStep) OF
				
		Z_UP_BEFORE_SHARPEN:
			axis := Z_AXIS;

			IF isHoming THEN
				moves := -100;
			END_IF

			IF (NOT I_Endstop_Z) THEN
				isHoming := FALSE;
				moves := 100;
			ELSIF ((NOT isHoming) AND (moves = 0) ) THEN
				isHoming := TRUE;
				sharpeningStep := X_TO_SHARPENER;
						
				axis := X_AXIS;
				moves := (sharpenerPosX - posX) * stepsPerPixel;
				posX := sharpenerPosX;
			END_IF
					
		X_TO_SHARPENER:
			axis := X_AXIS;
					
			IF (moves = 0) THEN
				sharpeningStep := Z_INTO_SHARPENER;
			END_IF
					
				
		Z_INTO_SHARPENER:
			axis := Z_AXIS;

			IF (I_Endstop_Pen) THEN
				moves := 100;
			ELSE
				moves := 0;
				sharpeningStep := SHARPENING;
				Q_Enable_Sharpner := TRUE;
			END_IF

		SHARPENING:

			IF Q_Enable_Sharpner THEN
				timer(IN := TRUE);
				IF timer.Q THEN
					Q_Enable_Sharpner := FALSE;
					timer(IN := FALSE);
				END_IF
			ELSE
				sharpeningStep := Z_OUT_OF_SHARPENER;
			END_IF

		Z_OUT_OF_SHARPENER:
			axis := Z_AXIS;

			IF isHoming THEN
				moves := -100;
			END_IF

			IF (NOT I_Endstop_Z) THEN
				isHoming := FALSE;
				moves := 100;
			ELSIF ((NOT isHoming) AND (moves = 0) ) THEN
				phase := CALIBRATE;
						
				isHoming := TRUE;
				sharpeningStep := Z_UP_BEFORE_SHARPEN;
				calibrationStep := X_TO_ZERO;
						
				axis := X_AXIS;
				moves := (0 - posX) * stepsPerPixel;
				posX := 0;
			END_IF
	END_CASE
	
	
END_ACTION