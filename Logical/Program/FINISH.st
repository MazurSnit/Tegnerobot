
ACTION parkPenAndShowDrawing:

		(* ---------------   FINISH   ---------------
		
			Park the robot and present the drawing.

			PARK_Z --> PARK_X --> PARK_Y --> PARKED  *)
	
	
	CASE finishStep OF
	
		
		(* Lift the pen to the Z-endstop to clear the sharpener. *)
		PARK_Z:
			axis := Z_AXIS;
			
			IF isSearchingForEndstop THEN
				moves := -searchMoves;
			END_IF
			
			(* When the Z-endstop is reached, initiate X park. *)
			IF (NOT I_Endstop_Z) THEN
				finishStep := PARK_X;
				axis := X_AXIS;
				
				(* Target = Sharpener seen from paper origo in steps, where '-' is closer to endstop.
						  = sharpenerOffsetX - originOffsetX
				   Current = Pen position seen from paper origo in steps
						   = posX * stepsPerPixel
				   moves = target - current															*)
				moves := (sharpenerOffsetX - originOffsetX) - posX * stepsPerPixel;
				isPenUp := TRUE;
			END_IF
			
		(* Move the pen out of the way of the drawing. *)
		PARK_X:
			
			(* If move is complete, then initiate Y park. *)
			IF moves = 0 THEN
				finishStep := PARK_Y;
				axis := Y_AXIS;
				moves := (parkOffsetY - originOffsetY) - posY * stepsPerPixel;
			END_IF
			
		(* Display the finished drawing. *)
		PARK_Y:

			(* If move is complete, then initiate PARKED. *)
			IF moves = 0 THEN
				finishStep := PARKED;
				axis := NO_AXIS;
			END_IF
					
		PARKED:
		
			(* Robot is parked. Nothing happens. *)
			
	END_CASE


END_ACTION
