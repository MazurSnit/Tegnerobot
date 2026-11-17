
ACTION sharpenPen: 
	
(*   ---------------   SHARPEN   ---------------   *)
	CASE sharpenStep OF
				
		Z_UP_BEFORE_SHARPEN:
			axis := Z_AXIS;

			IF isSearchingForEndstop THEN
				moves := -searchMoves;
			END_IF

			IF (NOT I_Endstop_Z) THEN
				isSearchingForEndstop := FALSE;
				moves := backOffMoves;
			ELSIF ((NOT isSearchingForEndstop) AND (moves = 0) ) THEN
				isSearchingForEndstop := TRUE;
				sharpenStep := X_TO_SHARPENER;
						
				axis := X_AXIS;
				moves := (sharpenerPosX - posX) * stepsPerPixel;
				posX := sharpenerPosX;
			END_IF
					
		X_TO_SHARPENER:
			axis := X_AXIS;
					
			IF (moves = 0) THEN
				sharpenStep := Z_INTO_SHARPENER;
			END_IF
					
				
		Z_INTO_SHARPENER:
			axis := Z_AXIS;

			IF (I_Endstop_Pen) THEN
				moves := searchMoves;
			ELSE
				moves := 0;
				sharpenStep := SHARPENING;
				Q_Enable_Sharpener := TRUE;
			END_IF

		SHARPENING:

			IF Q_Enable_Sharpener THEN
				timer(IN := TRUE, PT := sharpenTime);
				IF timer.Q THEN
					Q_Enable_Sharpener := FALSE;
					timer(IN := FALSE);
				END_IF
			ELSE
				sharpenStep := Z_OUT_OF_SHARPENER;
			END_IF

		Z_OUT_OF_SHARPENER:
			axis := Z_AXIS;

			IF isSearchingForEndstop THEN
				moves := -searchMoves;
			END_IF

			IF (NOT I_Endstop_Z) THEN
				isSearchingForEndstop := FALSE;
				moves := backOffMoves;
			ELSIF ((NOT isSearchingForEndstop) AND (moves = 0) ) THEN
				phase := RESUME;
						
				isSearchingForEndstop := TRUE;
				sharpenStep := Z_UP_BEFORE_SHARPEN;
				resumeStep := X_TO_SAVED;
						
				axis := X_AXIS;
				moves := (0 - posX) * 100;  // Var stepsPerPixel
				posX := 0;
			END_IF
	END_CASE
	
	
END_ACTION