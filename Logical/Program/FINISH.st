
ACTION parkPenAndShowDrawing:

	CASE finishStep OF
		PARK_Z:
			axis := Z_AXIS;

			moves := 0 - posZ;
			
			IF moves = 0 THEN
				finishStep := PARK_X;
				axis := X_AXIS;
				moves := (sharpenerOffsetX - originOffsetX) - posX * stepsPerPixel;
				isPenUp := TRUE;
			END_IF
			
				

		PARK_X:
			axis := X_AXIS;

			IF moves = 0 THEN
				finishStep := PARK_Y;
				axis := Y_AXIS;
				moves := (parkOffsetY - homeOffsetY) - posY * stepsPerPixel;
			END_IF
			

		PARK_Y:
			axis := Y_AXIS;

			IF moves = 0 THEN
				finishStep := PARKED;
				axis := NO_AXIS;
			END_IF
					
		PARKED:
		
			(* Robot is parked. Nothing happens. *)
			
	END_CASE


END_ACTION
