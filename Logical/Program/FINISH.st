
ACTION parkPenAndShowDrawing:

	CASE finishStep OF
		PARK_Z:
			axis := Z_AXIS;

			IF isSearchingForEndstop THEN
				moves := -searchMoves;
			END_IF

			IF (NOT I_Endstop_Z) THEN
				isSearchingForEndstop := FALSE;
				moves := backOffMoves;
			ELSIF ((NOT isSearchingForEndstop) AND (moves = 0) ) THEN
				isSearchingForEndstop := TRUE;
				finishStep := PARK_X;
			END_IF

		PARK_X:
			axis := X_AXIS;

			IF isSearchingForEndstop THEN
				moves := -searchMoves;
			END_IF

			IF (NOT I_Endstop_X) THEN
				isSearchingForEndstop := FALSE;
				moves := backOffMoves;
			ELSIF ((NOT isSearchingForEndstop) AND (moves = 0) ) THEN
				isSearchingForEndstop := TRUE;
				finishStep := PARK_Y;
			END_IF

		PARK_Y:
			axis := Y_AXIS;

			IF isSearchingForEndstop THEN
				moves := -searchMoves;
			END_IF

			IF (NOT I_Endstop_Y) THEN
				isSearchingForEndstop := FALSE;
				moves := parkStepsY;
			ELSIF ((NOT isSearchingForEndstop) AND (moves = 0) ) THEN
				finishStep := PARKED;	
				axis := NO_AXIS;
			END_IF

					
		PARKED:
		
			(* Luk PLC'en *)
			
	END_CASE


END_ACTION
