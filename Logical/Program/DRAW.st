
ACTION drawCommand:
	
	(* ---------------   DRAW   ---------------
		
		Read commands.

		READ_CMD  -->  Z_TO_TARGET  -->  X_TO_TARGET  -->  Y_TO_TARGET  -->  (READ_CMD / SHARPEN / FINISH) *)
		
	
	
	CASE drawStep OF
				
		(* Read the command and check if the pixelLimit is reached. *)
		READ_CMD:
			
			(* If pixelLimit is reached, initiate SHARPEN and reset counter. *)
			IF drawnPixelCounter.pixelLimitReached THEN
				phase := SHARPEN;
				sharpenStep := Z_UP_BEFORE_SHARPEN;
				
				drawnPixelCounter(posX := posX, targetPosX := targetPosX, 
					posY := posY, targetPosY := targetPosY, reset := TRUE);
			
			(* If current command index does not exeed commands received index, then read the command. *)
			
			(*
			ELSIF cmdIndex <= cmdsReceived THEN
				cmdString := cmdArray[cmdIndex];
				cmdArray[cmdIndex] := '';
				
				 Find the variables in the command. 
				penAction := LEFT(cmdString, 1);
				commaPos  := FIND(cmdString, ',');
				barPos    := FIND(cmdString, '|');

				 Target pos is defined with MID(string, length, start).

					X length: Comma pos -2 (Subtract action AND comma pos)
					X start: 2 (After action)

					Y length: Bar pos - comma pos - 1
					Y start: Comma + 1      								
				targetPosX := STRING_TO_INT( MID(cmdString, commaPos - 2, 2) );
				targetPosY := STRING_TO_INT( MID(cmdString, barPos - commaPos - 1, commaPos + 1) );
				
				cmdIndex := cmdIndex +1;
				drawStep := Z_TO_TARGET;
			
			 IF current command index does exeed commands received index, THEN the drawing is done. 
			ELSE
				phase := FINISH;
				finishStep := PARK_Z;
						
			END_IF
			*)
			
			ELSIF cmdString <> '' THEN
				penAction := LEFT(cmdString, 1);
				commaPos  := FIND(cmdString, ',');
				barPos    := FIND(cmdString, '|');

 								
				targetPosX := STRING_TO_INT( MID(cmdString, commaPos - 2, 2) );
				targetPosY := STRING_TO_INT( MID(cmdString, barPos - commaPos - 1, commaPos + 1) );				
				drawStep := Z_TO_TARGET;
			END_IF
			
		(* Move pen to Z-height. *)		
		Z_TO_TARGET:
			axis := Z_AXIS;

			(* If action is D and pen is up, move until endstop is engaged. When found lift slightly or do nothing. *)
			IF (penAction = 'D') AND isPenUp THEN

				IF isSearchingForEndstop THEN
					moves := searchMoves;
				END_IF
				
				IF ( NOT I_Endstop_Pen ) THEN
					isSearchingForEndstop := FALSE;
					moves := -penBackOff;
					isPenUp := FALSE;
				END_IF	
				
			(* If action is U and pen is down, lift the pen up. *)
			ELSIF (penAction = 'U') AND NOT isPenUp THEN
				moves := -penSteps;
				isPenUp := TRUE;
			END_IF

			(* If movement is done, initiate X movement. Count pixels if pen is drawing. *)
			IF (moves = 0) THEN
				drawStep := X_TO_TARGET;

				IF (NOT isPenUp) THEN
					drawnPixelCounter(posX := posX, targetPosX := targetPosX, posY := posY, targetPosY := targetPosY, reset := FALSE, pixelLimit := sharpenAfterRows * (paperSizeSteps / stepsPerPixel));
							
				END_IF
						
				isSearchingForEndstop := TRUE;
				moves := (targetPosX - posX) * stepsPerPixel;
				posX := targetPosX;
				axis := X_AXIS;	
							
			END_IF

		(* Move pen to X target. *)
		X_TO_TARGET:
			
			(* If move is complete, initiate Y movement. *)
			IF (moves = 0) THEN
				drawStep := Y_TO_TARGET;

				moves := (targetPosY - posY) * stepsPerPixel;
				posY := targetPosY;
				axis := Y_AXIS;
			END_IF

		(* Move pen to Y target. *)
		Y_TO_TARGET:
			
			(* If move is complete, read another command. *)
			IF (moves = 0) THEN
				drawStep := READ_CMD;
			END_IF
	END_CASE

END_ACTION
