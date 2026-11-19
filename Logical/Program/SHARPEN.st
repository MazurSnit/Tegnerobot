
ACTION sharpenPen: 
	
(*   ---------------   SHARPEN   ---------------   *)
	CASE sharpenStep OF
				
		Z_UP_BEFORE_SHARPEN:
			axis := Z_AXIS;
			moves := 0 - posZ;
			
			IF  moves = 0 THEN
				sharpenStep := X_TO_SHARPENER;
						
				axis := X_AXIS;
				moves := (sharpenerOffsetX - originOffsetX) - posX * stepsPerPixel;
				isPenUp := TRUE;
			END_IF
					
		X_TO_SHARPENER:
					
			IF (moves = 0) THEN
				sharpenStep := Z_INTO_SHARPENER;
				axis := Z_AXIS;
			END_IF
					
				
		Z_INTO_SHARPENER:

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
				axis := Z_AXIS;
			END_IF

			
		Z_OUT_OF_SHARPENER:
			moves := 0 - posZ;
			
			IF moves = 0 THEN
				sharpenStep := RESUME_X;
				axis := X_AXIS;
				moves := posX * stepsPerPixel - (sharpenerOffsetX - originOffsetX);
			END_IF
		
		RESUME_X:
			axis := X_AXIS;
			
			IF (moves = 0) THEN		
				phase := DRAW;
				drawStep := READ_CMD;
				isSearchingForEndstop := TRUE;
				
				sharpenStep := Z_UP_BEFORE_SHARPEN;
			END_IF	
		
		
	END_CASE
	
	
END_ACTION