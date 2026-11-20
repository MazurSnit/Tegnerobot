
ACTION sharpenPen: 
	
	(* ---------------   SHARPEN   ---------------   
		
		Sharpens the pen. Runs after HOME and after DRAW when when pixel limit is reached.	 
	
		Z_UP_BEFORE_SHARPEN  -->  X_TO_SHARPENER  -->  Z_INTO_SHARPENER  -->  SHARPENING  -->  Z_OUT_OF_SHARPENER  -->  RESUME_X  -->  DRAW *)
	
	
	CASE sharpenStep OF
		
		(* Lift the pen to the Z-endstop, so it clears the sharpener. *)
		Z_UP_BEFORE_SHARPEN:
			axis := Z_AXIS;
			
			IF isSearchingForEndstop THEN
				moves := -searchMoves;
			END_IF

			(* When the Z-endstop is reached, the pen is at the top. Initiate X movement. *)
			IF (NOT I_Endstop_Z) THEN
				isPenUp := TRUE;
				sharpenStep := X_TO_SHARPENER;
				axis := X_AXIS;
				
				(* Target = Sharpener seen from paper origo in steps, where '-' is closer to endstop.
						  = sharpenerOffsetX - originOffsetX
				   Current = Pen position seen from paper origo in steps
						   = posX * stepsPerPixel
				   moves = target - current															*)
				moves := (sharpenerOffsetX - originOffsetX) - posX * stepsPerPixel;  
			END_IF
			
		(* Move pen's X to sharpener. *)
		X_TO_SHARPENER:
			
			(* When above sharpener, initiate Z lowering to sharpener. *)
			IF (moves = 0) THEN
				sharpenStep := Z_INTO_SHARPENER;
			END_IF
					
			(* Search down until the pen endstop is pressed *)		
		Z_INTO_SHARPENER:
			axis := Z_AXIS;
			
			(* When endstop is engaged, start the sharpener and move to SHARPENING. *)
			IF (I_Endstop_Pen) THEN
				moves := searchMoves;
			ELSE
				moves := 0;
				sharpenStep := SHARPENING;
				Q_Enable_Sharpener := TRUE;
			END_IF

		(* Sharpen pen while timer is on. *)
		SHARPENING:
			timer(IN := TRUE, PT := sharpenTime);
			
			(* When timer is done, initiate Z out of sharpener. *)
			IF timer.Q THEN
				Q_Enable_Sharpener := FALSE;
				timer(IN := FALSE);
				sharpenStep := Z_OUT_OF_SHARPENER;
			END_IF

		(* Move pen out of sharpener. *)
		Z_OUT_OF_SHARPENER:
			axis := Z_AXIS;
			
			IF isSearchingForEndstop THEN
				moves := -searchMoves;
			END_IF
			
			(* When the Z-endstop is reached, initiate X movement back to drawing. *)
			IF (NOT I_Endstop_Z) THEN
				sharpenStep := RESUME_X;
				axis := X_AXIS;
				moves := posX * stepsPerPixel - (sharpenerOffsetX - originOffsetX);
			END_IF
	
		(* Move pen's X back to the drawing. *)
		RESUME_X:
			
			(* When back at drawing, go to phase DRAW. *)
			IF (moves = 0) THEN		
				phase := DRAW;
				drawStep := READ_CMD;
				sharpenStep := Z_UP_BEFORE_SHARPEN;
			END_IF	
		
	END_CASE
	
	
END_ACTION