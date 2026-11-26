
ACTION sharpenPen: 
	
	(* ---------------   SHARPEN   ---------------   
		
		Sharpens the pen. Runs after HOME and after DRAW when when pixel limit is reached.	 
	
		Z_UP_BEFORE_SHARPEN  -->  X_TO_SHARPENER  -->  Z_INTO_SHARPENER  -->  SHARPENING  -->  Z_OUT_OF_SHARPENER  -->  RESUME_X  -->  DRAW *)
	
	
	CASE sharpenStep OF
		
		(* Lift the pen to the Z-endstop, so it clears the sharpener. *)
		Z_UP_BEFORE_SHARPEN:
			axis := Z_AXIS;
			moves := -searchMoves; // Add moves towards endstop untill found.
			
			(* When endstop is found, start searching X. *)
			IF (NOT I_Endstop_Z) THEN
				moves := 0;
				isPenUp := TRUE;
				sharpenStep := X_TO_ENDSTOP; 
			END_IF
		
			
		X_TO_ENDSTOP:
			axis := X_AXIS;
			moves := -searchMoves; // Add moves towards endstop untill found.
			
			(* When endstop is found, start searching X. *)
			IF (NOT I_Endstop_X) THEN
				moves := 0;
				sharpenStep := X_TO_SHARPENER;
				firstCycle := TRUE;
			END_IF
			
			
		(* Move pen's X to sharpener. *)
		X_TO_SHARPENER:
			axis := X_AXIS;
			
			IF firstCycle THEN
				moves := sharpenerOffsetX;
				firstCycle := FALSE;
			END_IF
			
			(* When endstop is found, start going into the sharpener. *)
			IF moves = 0 THEN
				sharpenStep := Z_INTO_SHARPENER;
			END_IF
		
			
		(* Search down until the pen endstop is pressed *)		
		Z_INTO_SHARPENER:
			axis := Z_AXIS;
			moves := searchMoves;  // Add moves towards endstop untill found.
			timerBeforeStart(IN := TRUE, PT := beforeStartTime);
			
			IF timerBeforeStart.Q THEN
				Q_Enable_Sharpener := TRUE;
			END_IF
		
			(* When endstop is engaged, start the sharpener and move to SHARPENING. *)
			IF ( NOT I_Endstop_Pen ) THEN
				moves := 0;
				sharpenStep := SHARPENING;
				timerBeforeStart(IN := FALSE);
			END_IF

		
		(* Sharpen pen while timerSharpen is on. *)
		SHARPENING:
			Q_Enable_Sharpener := TRUE;
			timerSharpen(IN := TRUE, PT := sharpenTime);
			
			(* When timer is done, initiate Z out of sharpener. *)
			IF timerSharpen.Q THEN
				Q_Enable_Sharpener := FALSE;
				timerSharpen(IN := FALSE);
				sharpenStep := Z_OUT_OF_SHARPENER;
			END_IF

		
		(* Move pen out of sharpener. *)
		Z_OUT_OF_SHARPENER:
			axis := Z_AXIS;
			moves := -searchMoves;  // Add moves towards endstop untill found.
		
			(* When the Z-endstop is reached, initiate X movement back to drawing. *)
			IF (NOT I_Endstop_Z) THEN
				moves := 0;
				sharpenStep := RESUME_X;
				firstCycle := TRUE;
			END_IF
	
		
		(* Move pen's X back to the drawing. *)
		RESUME_X:
			axis := X_AXIS;
			
			IF firstCycle THEN
				moves := posX * movesPerPixel - (sharpenerOffsetX - originOffsetX);
				firstCycle := FALSE;
			END_IF
			
			(* When back at drawing, go to phase DRAW. *)
			IF moves = 0 THEN		
				sharpenStep := Z_UP_BEFORE_SHARPEN;
				
				phase := DRAW;
				drawStep := READ_CMD;
			END_IF	
		
	END_CASE
	
	
END_ACTION