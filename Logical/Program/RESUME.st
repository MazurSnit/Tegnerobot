
ACTION resumeDrawing:

	(*   ---------------   RESUME   ---------------   *)

	IF (moves = 0) THEN		
		phase := DRAW;
		drawStep := READ_CMD;
		isSearchingForEndstop := TRUE;
	END_IF	
	
END_ACTION