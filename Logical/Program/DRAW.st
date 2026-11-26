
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
			
			ELSIF ( cmdString <> '' ) THEN (* Find the variables in the command. *)
				penAction := LEFT(cmdString, 1);
				commaPos  := FIND(cmdString, ',');
				barPos    := FIND(cmdString, '|');

				(* Target pos is defined with MID(string, length, start).

					X start position: 2 (After action)
					X length: Comma position -2 (Subtract action and comma character)
					
					Y start position: Comma + 1
					Y length: Bar pos - (comma pos + 1) (Subtract comma +1 as the start)						*)
				
				targetPosX := STRING_TO_INT( MID(cmdString, commaPos -2, 2) );
				targetPosY := STRING_TO_INT( MID(cmdString, barPos - (commaPos +1), commaPos +1) );
				
				cmdString := '';
				drawStep := Z_TO_TARGET;
				
			ELSIF manualMode THEN (* Manual mode: Wait for command. *)
				;
				
			ELSIF cmdIndex <= cmdsReceived THEN (* TCP mode: More commands in cmdArray. Load the next one. *)
				cmdString := cmdArray[cmdIndex];
				cmdArray[cmdIndex] := '';
				cmdIndex := cmdIndex +1;
				
			ELSE (* TCP mode: all received commands are drawn. The drawing is done. *)
				phase := FINISH;
				finishStep := PARK_Z;		
			END_IF
				
			
		(* Move pen to Z-height. *)		
		Z_TO_TARGET:
			axis := Z_AXIS;

			(* If action is D and pen is up, move until endstop is engaged. When found lift slightly or do nothing. *)
			IF ( penAction = 'D' ) AND isPenUp THEN
				moves := searchMoves;
			
				IF ( NOT I_Endstop_Pen ) THEN
					moves := -penBackOff;
					isPenUp := FALSE;
				END_IF	
				
			(* If action is U and pen is down, lift the pen up. *)
			ELSIF ( penAction = 'U' ) AND NOT isPenUp THEN
				moves := -penSteps;
				isPenUp := TRUE;
			END_IF

			(* If movement is done, initiate X movement. Count pixels if pen is drawing. *)
			IF moves = 0 THEN
				drawStep := X_TO_TARGET;
				firstCycle := TRUE;
				
				IF (NOT isPenUp) THEN
					drawnPixelCounter(posX := posX, targetPosX := targetPosX, posY := posY, targetPosY := targetPosY, 
									  reset := FALSE, pixelLimit := sharpenAfterRows * (paperSizeSteps / stepsPerPixel));
				END_IF
				
			END_IF

		(* Move pen to X target. *)
		X_TO_TARGET:
			axis := X_AXIS;	
			
			IF firstCycle THEN
				moves := (targetPosX - posX) * stepsPerPixel;
				posX := targetPosX;
				firstCycle := FALSE;
			END_IF
						
			(* If move is complete, initiate Y movement. *)
			IF moves = 0 THEN
				drawStep := Y_TO_TARGET;
				firstCycle := TRUE;
			END_IF

		(* Move pen to Y target. *)
		Y_TO_TARGET:
			axis := Y_AXIS;
			
			IF firstCycle THEN
				moves := (targetPosY - posY) * stepsPerPixel;
				posY := targetPosY;
				firstCycle := FALSE;
			END_IF
			
			(* If move is complete, read another command. *)
			IF moves = 0 THEN
				drawStep := READ_CMD;
				firstCycle := TRUE;
			END_IF
	END_CASE

END_ACTION
