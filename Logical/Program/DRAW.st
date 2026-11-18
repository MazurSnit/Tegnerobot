
ACTION drawCommand:

	
	(*   ---------------   DRAW   ---------------   *)
	CASE drawStep OF
				
		READ_CMD:
					
			IF needsSharpening THEN
				savedPosX := posX;
				savedPenUp := isPenUp;
				needsSharpening := FALSE;

				drawnPixelCounter(posX := posX, targetPosX := targetPosX, posY := posY, targetPosY := targetPosY, reset := TRUE);
				phase := SHARPEN;
				sharpenStep := Z_UP_BEFORE_SHARPEN;

						
			ELSIF (cmdString = '') AND (cmdIndex <= cmdsReceived) THEN
						
				cmdString := cmdArray[cmdIndex];
				cmdArray[cmdIndex] := '';
				cmdIndex := cmdIndex +1;
													
			ELSIF FIND(cmdString, '|') > 0 THEN
				penAction := LEFT(cmdString, 1);
				commaPos  := FIND(cmdString, ',');
				barPos    := FIND(cmdString, '|');

						(* Target pos is defined with MID(string, length, start).

						X length: Comma pos -2 (Subtract action AND comma pos)
						X start: 2 (After action)

						Y length: Bar pos - comma pos - 1
						Y start: Comma + 1      								*)

				targetPosX := STRING_TO_INT( MID(cmdString, commaPos - 2, 2) );
				targetPosY := STRING_TO_INT( MID(cmdString, barPos - commaPos - 1, commaPos + 1) );

				(* Clear out the string	*)
				cmdString := '';

				drawStep := Z_TO_TARGET;
				
			ELSIF (cmdString = '') AND isAllReceived AND (cmdIndex > cmdsReceived) THEN
				phase := FINISH;
				finishStep := PARK_Z;
						
			END_IF

					
		Z_TO_TARGET:
			axis := Z_AXIS;

			IF (penAction = 'D') AND isPenUp THEN

				IF isSearchingForEndstop THEN
					moves := searchMoves;
				END_IF
				
				IF ( NOT I_Endstop_Pen ) THEN
					isSearchingForEndstop := FALSE;
					// moves := -penBackOff;
					isPenUp := FALSE;
				END_IF	
				
				
			ELSIF (penAction = 'U') AND NOT isPenUp THEN
				moves := -penSteps;
				isPenUp := TRUE;
			END_IF

			IF (moves = 0) THEN
				drawStep := X_TO_TARGET;

				IF (NOT isPenUp) THEN
					drawnPixelCounter(posX := posX, targetPosX := targetPosX, posY := posY, targetPosY := targetPosY, reset := FALSE, pixelLimit := sharpenAfterRows * (paperSizeSteps / stepsPerPixel));
							
					IF drawnPixelCounter.pixelLimitReached THEN
						needsSharpening := TRUE;
					END_IF
				END_IF
						
				isSearchingForEndstop := TRUE;
				moves := (targetPosX - posX) * stepsPerPixel;
				posX := targetPosX;
				axis := X_AXIS;	
							
			END_IF

					
					
		X_TO_TARGET:
			IF (moves = 0) THEN
				drawStep := Y_TO_TARGET;

				moves := (targetPosY - posY) * stepsPerPixel;
				posY := targetPosY;
				axis := Y_AXIS;
			END_IF

		Y_TO_TARGET:
			IF (moves = 0) THEN
				drawStep := READ_CMD;
			END_IF
	END_CASE


END_ACTION
