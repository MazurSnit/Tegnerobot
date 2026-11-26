
ACTION homeAxis: 

	(* ---------------   HOMING   ---------------   
		
		FIND endstops TO calibrate location.	 
	
		HOME_Z  -->  HOME_X  -->  HOME_Y  -->  SHARPEN *)
	
	
	CASE homeStep OF
		
		HOME_Z:
			axis := Z_AXIS;
			moves := -searchMoves; // Add moves towards endstop untill found.
			
			(* When endstop is found, start homing X. *)
			IF (NOT I_Endstop_Z) THEN
				moves := 0;
				homeStep := HOME_X;
			END_IF

		HOME_X:
			axis := X_AXIS;
			moves := -searchMoves; // Add moves towards endstop untill found.
			
			(* When endstop is found, start homing Y. *)
			IF (NOT I_Endstop_X) THEN
				moves := 0;
				posX := -originOffsetX / movesPerPixel;  // Calculate X-coordinate for endstop in coordinate system, seen from origin.
				
				homeStep := HOME_Y;
			END_IF				
		
		HOME_Y:
			axis := Y_AXIS;
			moves := -searchMoves;  // Add moves towards endstop untill found.

			(* When endstop is found, start phase SHARPEN. *)
			IF (NOT I_Endstop_Y) THEN
				moves := 0;
				posY := -originOffsetY / movesPerPixel;  // Calculate Y-coordinate for endstop in coordinate system, seen from origin.
				
				phase := SHARPEN;
				sharpenStep := Z_UP_BEFORE_SHARPEN;
			END_IF
			
	END_CASE
	
	
END_ACTION


