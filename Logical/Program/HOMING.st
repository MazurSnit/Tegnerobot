
ACTION homeAxis: 

	(*   ---------------   HOMING   ---------------   *)
	
	CASE (homingStep) OF
		HOME_Z:
			axis := Z_AXIS;

			IF isHoming THEN
				moves := -searchingMoves;
			END_IF

			IF (NOT I_Endstop_Z) THEN
				isHoming := FALSE;
				moves := backOffMoves;
			ELSIF ((NOT isHoming) AND (moves = 0) ) THEN
				isHoming := TRUE;
				homingStep := HOME_X;
			END_IF

		HOME_X:
			axis := X_AXIS;

			IF isHoming THEN
				moves := -searchingMoves;
			END_IF

			IF (NOT I_Endstop_X) THEN
				isHoming := FALSE;
				moves := homingOffsetX;
			ELSIF ((NOT isHoming) AND (moves = 0) ) THEN
				isHoming := TRUE;
				homingStep := HOME_Y;
				posX := sharpenerPosX;
			END_IF

		HOME_Y:
			axis := Y_AXIS;

			IF isHoming THEN
				moves := -searchingMoves;
			END_IF

			IF (NOT I_Endstop_Y) THEN
				isHoming := FALSE;
				moves := homingOffsetY;
			ELSIF ((NOT isHoming) AND (moves = 0) ) THEN
				phase := SHARPEN;
				sharpeningStep := Z_UP_BEFORE_SHARPEN;
						
				axis := Z_AXIS;
				isHoming := TRUE;
				posY := 0;
			END_IF
		

	END_CASE
	
	
END_ACTION


