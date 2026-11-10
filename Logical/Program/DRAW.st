
ACTION drawInitial:

		
	
	(*	---   Draw   --- *)
	
	drawingStep := READ_CMD;
	
	cmdIndex := 1;
	cmdIndexMax := SIZEOF(cmdArray) / SIZEOF(cmdArray[1]);
	cmdString := '';
	isDrawingDone := FALSE;
	
END_ACTION


ACTION drawCommand:

	
	(*   ---------------   DRAW   ---------------   *)
	CASE (drawingStep) OF
				
		READ_CMD:
					
			IF needsSharpening THEN
				savedPosX := posX;
				savedPosY := posY;
				savedPenUp := isPenUp;
				needsSharpening := FALSE;

				phase := SHARPEN;
				drawnPixelCounter(posX := posX, targetPosX := targetPosX, posY := posY, targetPosY := targetPosY, reset := TRUE);
				sharpeningStep := Z_UP_BEFORE_SHARPEN;

						
			ELSIF (cmdString = '') AND (cmdArray[cmdIndex] <> '') THEN
				isDrawingDone := FALSE;
						
				cmdString := cmdArray[cmdIndex];
				cmdArray[cmdIndex] := '';
						
				IF (cmdIndex + 1 <= cmdIndexMax) THEN
					cmdIndex := cmdIndex +1;
				END_IF
													
						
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

				drawingStep := MOVE_PEN;
						(* isAllReceived will only go home when java has said DONE.
							cmdArray can also be emptied for a moment while the next command is on its way and then we just wait for it. *)
			ELSIF (NOT isDrawingDone) AND isAllReceived AND ((cmdArray[cmdIndex] = '') OR (cmdIndex = cmdIndexMax)) THEN
				cmdIndex := 1;
				cmdString := 'U0,0|';
				isDrawingDone := TRUE;
						
			END_IF

					
		MOVE_PEN:
			axis := Z_AXIS;

			IF (penAction = 'D') AND isPenUp THEN

				moves := penSteps;
				isPenUp := FALSE;
			ELSIF (penAction = 'U') AND NOT isPenUp THEN

				moves := -penSteps;
				isPenUp := TRUE;
			END_IF

			IF (moves = 0) THEN
				drawingStep := MOVE_X;

				IF (NOT isPenUp) THEN
					drawnPixelCounter(posX := posX, targetPosX := targetPosX, posY := posY, targetPosY := targetPosY, reset := FALSE);
							
					IF drawnPixelCounter.pixelLimitReached THEN
						needsSharpening := TRUE;
					END_IF
				END_IF
						
						
				moves := (targetPosX - posX) * stepsPerPixel;
				posX := targetPosX;
				axis := X_AXIS;	
							
			END_IF

					
					
		MOVE_X:
			IF (moves = 0) THEN
				drawingStep := MOVE_Y;

				moves := (targetPosY - posY) * stepsPerPixel;
				posY := targetPosY;
				axis := Y_AXIS;
			END_IF

		MOVE_Y:
			IF (moves = 0) THEN
				drawingStep := READ_CMD;
			END_IF
	END_CASE


END_ACTION
