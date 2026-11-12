
ACTION parkPenAndShowDrawing:

	CASE finishStep OF
		PARK_Z:
			axis := Z_AXIS;

			IF isHoming THEN
				moves := -searchingMoves;
			END_IF

			IF (NOT I_Endstop_Z) THEN
				isHoming := FALSE;
				moves := backOffMoves;
			ELSIF ((NOT isHoming) AND (moves = 0) ) THEN
				isHoming := TRUE;
				finishStep := PARK_X;
			END_IF

		PARK_X:
			axis := X_AXIS;

			IF isHoming THEN
				moves := -searchingMoves;
			END_IF

			IF (NOT I_Endstop_X) THEN
				isHoming := FALSE;
				moves := backOffMoves;
			ELSIF ((NOT isHoming) AND (moves = 0) ) THEN
				isHoming := TRUE;
				finishStep := PARK_Y;
			END_IF

		PARK_Y:
			axis := Y_AXIS;

			IF isHoming THEN
				moves := -searchingMoves;
			END_IF

			IF (NOT I_Endstop_Y) THEN
				isHoming := FALSE;
				moves := parkStepsY;
			ELSIF ((NOT isHoming) AND (moves = 0) ) THEN
				finishStep := PARKED;	
				axis := NO_AXIS;
			END_IF

					
		PARKED:
		
			(* Luk PLC'en *)
			
	END_CASE


END_ACTION
