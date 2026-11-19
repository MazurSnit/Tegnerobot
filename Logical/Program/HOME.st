
ACTION homeAxis: 

	(* ---------------   HOMING   ---------------   
		
		FIND endstops TO calibrate location.	 
	
		HOME_Z  -->  HOME_X  -->  HOME_Y  -->  SHARPEN *)
	
	
	CASE homeStep OF
		
		(* HOME the Z-axis. *)
		HOME_Z:
			axis := Z_AXIS;
			
			(* Add moves towards endstop untill found. *)
			IF isSearchingForEndstop THEN
				moves := -searchMoves;
			END_IF
			
			(* When endstop is found, stop searching and move to offset. 
			   When move to offset is done, start searching X.				*)
			IF (NOT I_Endstop_Z) THEN
				isSearchingForEndstop := FALSE;
				moves := homeOffsetZ;
			ELSIF (NOT isSearchingForEndstop) AND (moves = 0) THEN
				posZ := 0;
				isSearchingForEndstop := TRUE;
				homeStep := HOME_X;
			END_IF

		(* HOME the X-axis. *)
		HOME_X:
			axis := X_AXIS;

			(* Add moves towards endstop untill found. *)
			IF isSearchingForEndstop THEN
				moves := -searchMoves;
			END_IF

			(* When endstop is found, stop searching and move to offset. 
			   When move to offset is done, start searching Y.				*)
			IF (NOT I_Endstop_X) THEN
				isSearchingForEndstop := FALSE;
				moves := originOffsetX;
			ELSIF (NOT isSearchingForEndstop) AND (moves = 0) THEN
				isSearchingForEndstop := TRUE;
				homeStep := HOME_Y;
				posX := 0;
			END_IF

		(* HOME the Y-axis. *)
		HOME_Y:
			axis := Y_AXIS;

			(* Add moves towards endstop untill found. *)
			IF isSearchingForEndstop THEN
				moves := -searchMoves;
			END_IF

			(* When endstop is found, stop searching and move to offset. 
			   When move to offset is done, go to phase SHARPEN. *)
			IF (NOT I_Endstop_Y) THEN
				isSearchingForEndstop := FALSE;
				moves := homeOffsetY;
			ELSIF ((NOT isSearchingForEndstop) AND (moves = 0) ) THEN
				posY := 0;
				isSearchingForEndstop := TRUE;
				phase := SHARPEN;
				sharpenStep := Z_UP_BEFORE_SHARPEN;
			END_IF

	END_CASE
	
	
END_ACTION


