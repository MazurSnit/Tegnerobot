
ACTION homeAxis: 

	(*   ---------------   HOMING   ---------------   *)
	
	CASE homeStep OF
		HOME_Z:
			axis := Z_AXIS;

			IF isSearchingForEndstop THEN
				moves := -searchMoves;
			END_IF

			IF (NOT I_Endstop_Z) THEN
				isSearchingForEndstop := FALSE;
				moves := homeOffsetZ;
			ELSIF ((NOT isSearchingForEndstop) AND (moves = 0) ) THEN
				isSearchingForEndstop := TRUE;
				homeStep := HOME_X;
				posZ := 0;
			END_IF

		HOME_X:
			axis := X_AXIS;

			IF isSearchingForEndstop THEN
				moves := -searchMoves;
			END_IF

			IF (NOT I_Endstop_X) THEN
				isSearchingForEndstop := FALSE;
				moves := homeOffsetX;
			ELSIF ((NOT isSearchingForEndstop) AND (moves = 0) ) THEN
				isSearchingForEndstop := TRUE;
				homeStep := HOME_Y;
				posX := sharpenerPosX;
			END_IF

		HOME_Y:
			axis := Y_AXIS;

			IF isSearchingForEndstop THEN
				moves := -searchMoves;
			END_IF

			IF (NOT I_Endstop_Y) THEN
				isSearchingForEndstop := FALSE;
				moves := homeOffsetY;
			ELSIF ((NOT isSearchingForEndstop) AND (moves = 0) ) THEN
				phase := SHARPEN;
				sharpenStep := Z_UP_BEFORE_SHARPEN;
						
				axis := Z_AXIS;
				isSearchingForEndstop := TRUE;
				posY := 0;
			END_IF
		

	END_CASE
	
	
END_ACTION


