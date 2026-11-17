
ACTION resumeDrawing:

	(*   ---------------   RESUME   ---------------   *)

	CASE resumeStep OF
				
				
		X_TO_SAVED:
			axis := X_AXIS;
					
			IF (moves = 0) THEN
				resumeStep := Z_TO_SAVED;
				axis := Z_AXIS;
			END_IF	
				
		Z_TO_SAVED:
			axis := Z_AXIS;
					
			(* Pen was down before SHARPEN: search down to pen endstop, then back off *)
			IF (NOT savedPenUp) AND isPenUp THEN

				IF isSearchingForEndstop THEN
					moves := searchMoves;
				END_IF

				IF (NOT I_Endstop_Pen) THEN
					isSearchingForEndstop := FALSE;
					moves := -penBackOff;
					isPenUp := FALSE;
				END_IF
			END_IF

			IF (moves = 0) THEN
				phase := DRAW;
				drawStep := READ_CMD;
				resumeStep := X_TO_SAVED;
				isSearchingForEndstop := TRUE;
			END_IF
				
	END_CASE
	
END_ACTION