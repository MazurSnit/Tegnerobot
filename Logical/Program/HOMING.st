

ACTION homingInitial:
	
	(*	---   Homing start conditions   ---   *)
	
	homingStep := HOME_Z;
	
	isHoming := TRUE;
	axis := Z_AXIS;
	moves := 0;
	
	
END_ACTION
	


ACTION homeAxis: 

	(*   ---------------   HOMING   ---------------   *)
	
	CASE (homingStep) OF
		HOME_Z:
			axis := Z_AXIS;

			IF isHoming THEN
				moves := -100;
			END_IF

			IF (NOT I_Endstop_Z) THEN
				isHoming := FALSE;
				moves := 100;
			ELSIF ((NOT isHoming) AND (moves = 0) ) THEN
				isHoming := TRUE;
				homingStep := HOME_X;
			END_IF

		HOME_X:
			axis := X_AXIS;

			IF isHoming THEN
				moves := -100;
			END_IF

			IF (NOT I_Endstop_X) THEN
				isHoming := FALSE;
				moves := 900;
			ELSIF ((NOT isHoming) AND (moves = 0) ) THEN
				isHoming := TRUE;
				homingStep := HOME_Y;
				posX := sharpenerPosX;
			END_IF

		HOME_Y:
			axis := Y_AXIS;

			IF isHoming THEN
				moves := -100;
			END_IF

			IF (NOT I_Endstop_Y) THEN
				isHoming := FALSE;
				moves := 2000;
			ELSIF ((NOT isHoming) AND (moves = 0) ) THEN
				phase := SHARPEN;
				sharpeningStep := Z_UP_BEFORE_SHARPEN;
						
				axis := Z_AXIS;
				isHoming := TRUE;
				posY := 0;
			END_IF
		

	END_CASE
	
	
END_ACTION


