

	(*	This statemachine is a CASE in CASE setup. 
	Outer CASE decides the PHASE. Inner CASE decides the PHASE-STEP.
	Each step sets axis and moves; state machine #2 executes the moves.
	

	HOMING:  HOME_Z  -->  HOME_X  -->  HOME_Y  -->  (SHARPEN)
	SHARPEN: Z_UP_BEFORE_SHARPEN  -->  X_TO_SHARPENER  -->  Z_INTO_SHARPENER  -->  SHARPENING  -->  Z_OUT_OF_SHARPENER  -->  (CALIBRATE)
	CALIBRATE: X_TO_ZERO  -->  Y_TO_ZERO  -->  Z_TO_PAPER_STOP  -->  Z_LIFT  -->  (RESUME)
	RESUME:  X_TO_SAVED  -->  Y_TO_SAVED  -->  PEN_TO_SAVED  -->  (DRAW)
	DRAW:    READ_CMD  -->  MOVE_PEN  -->  MOVE_X  -->  MOVE_Y  -->  (READ_CMD) / (SHARPEN) *)



ACTION HomeAxes: 
	
	
	CASE (homingStep) OF
				
		HOME_Z:
			axis := Z_AXIS;

			IF isHoming THEN
				moves := -100;
			END_IF

			IF (NOT I_Endstop_Z) THEN
				isHoming := FALSE;
				moves := 100;
			ELSIF ((NOT isHoming) AND (moves = 0) ) THEN
				isHoming := TRUE;
				homingStep := HOME_X;
			END_IF

		HOME_X:
			axis := X_AXIS;

			IF isHoming THEN
				moves := -100;
			END_IF

			IF (NOT I_Endstop_X) THEN
				isHoming := FALSE;
				moves := 900;
			ELSIF ((NOT isHoming) AND (moves = 0) ) THEN
				isHoming := TRUE;
				homingStep := HOME_Y;
				posX := sharpenerPosX;
			END_IF

		HOME_Y:
			axis := Y_AXIS;

			IF isHoming THEN
				moves := -100;
			END_IF

			IF (NOT I_Endstop_Y) THEN
				isHoming := FALSE;
				moves := 2000;
			ELSIF ((NOT isHoming) AND (moves = 0) ) THEN
				phase := SHARPEN;
				sharpeningStep := Z_UP_BEFORE_SHARPEN;
						
				axis := Z_AXIS;
				isHoming := TRUE;
				posY := 0;
			END_IF

	END_CASE
	

END_ACTION



ACTION SharpenPen: 
	
	
	CASE (sharpeningStep) OF
				
		Z_UP_BEFORE_SHARPEN:
			axis := Z_AXIS;

			IF isHoming THEN
				moves := -100;
			END_IF

			IF (NOT I_Endstop_Z) THEN
				isHoming := FALSE;
				moves := 100;
			ELSIF ((NOT isHoming) AND (moves = 0) ) THEN
				isHoming := TRUE;
				sharpeningStep := X_TO_SHARPENER;
						
				axis := X_AXIS;
				moves := (sharpenerPosX - posX) * stepsPerPixel;
				posX := sharpenerPosX;
			END_IF
					
		X_TO_SHARPENER:
			axis := X_AXIS;
					
			IF (moves = 0) THEN
				sharpeningStep := Z_INTO_SHARPENER;
			END_IF
					
				
		Z_INTO_SHARPENER:
			axis := Z_AXIS;

			IF (I_Endstop_Pen) THEN
				moves := 100;
			ELSE
				moves := 0;
				sharpeningStep := SHARPENING;
				Q_Enable_Sharpner := TRUE;
			END_IF

		SHARPENING:

			IF Q_Enable_Sharpner THEN
				timer(IN := TRUE);
				IF timer.Q THEN
					Q_Enable_Sharpner := FALSE;
					timer(IN := FALSE);
				END_IF
			ELSE
				sharpeningStep := Z_OUT_OF_SHARPENER;
			END_IF

		Z_OUT_OF_SHARPENER:
			axis := Z_AXIS;

			IF isHoming THEN
				moves := -100;
			END_IF

			IF (NOT I_Endstop_Z) THEN
				isHoming := FALSE;
				moves := 100;
			ELSIF ((NOT isHoming) AND (moves = 0) ) THEN
				phase := CALIBRATE;
						
				isHoming := TRUE;
				sharpeningStep := Z_UP_BEFORE_SHARPEN;
				calibrationStep := X_TO_ZERO;
						
				axis := X_AXIS;
				moves := (0 - posX) * stepsPerPixel;
				posX := 0;
			END_IF
	END_CASE

	
	

END_ACTION


ACTION CalibratePen: 
	
	
	CASE (calibrationStep) OF
				
		X_TO_ZERO:
					
			axis := X_AXIS;
					
			IF (moves = 0) THEN
				calibrationStep := Y_TO_ZERO;
						
				axis := Y_AXIS;
				moves := (0 - posY) * stepsPerPixel;
				posY := 0;
			END_IF
					
						
		Y_TO_ZERO:
					
			axis := Y_AXIS;
					
			IF (moves = 0) THEN
				calibrationStep := Z_TO_PAPER_STOP;
			END_IF
									
				
		Z_TO_PAPER_STOP:
				
			axis := Z_AXIS;

			IF (I_Endstop_Pen) THEN
				moves := 100;
			ELSE
				moves := -230;
				calibrationStep := Z_LIFT;
						
			END_IF
				
	
		Z_LIFT:
			axis := Z_AXIS;

			IF (moves = 0) THEN
				phase := RESUME;
				resumeStep := X_TO_SAVED;
				calibrationStep := X_TO_ZERO;
				isPenUp := TRUE;

				axis := X_AXIS;
				moves := (savedPosX - posX) * stepsPerPixel;
				posX := savedPosX;
			END_IF
			
	END_CASE
	

END_ACTION


ACTION ResumeDrawing: 
	
	CASE (resumeStep) OF
				
				
		X_TO_SAVED:
			axis := X_AXIS;
					
			IF (moves = 0) THEN
				resumeStep := Y_TO_SAVED;
				axis := Y_AXIS;
				moves := (savedPosY - posY) * stepsPerPixel;
				posY := savedPosY;
			END_IF
					
						
		Y_TO_SAVED:	
			axis := Y_AXIS;
						
			IF (moves = 0) THEN
				resumeStep := PEN_TO_SAVED;
				axis := Z_AXIS;
						
				IF (NOT savedPenUp) THEN
					moves := penSteps;
					isPenUp := FALSE;
				END_IF
						
			END_IF
						
				
		PEN_TO_SAVED:
			axis := Z_AXIS;
					
			IF (moves = 0) THEN
				phase := DRAW;
				drawingStep := READ_CMD;
				resumeStep := X_TO_SAVED;
			END_IF
				
	END_CASE

END_ACTION


ACTION DrawCommands: 
	
	
	CASE (drawingStep) OF
				
		READ_CMD:
			cmdString:=msgSend;
			IF needsSharpening THEN
				savedPosX := posX;
				savedPosY := posY;
				savedPenUp := isPenUp;
				needsSharpening := FALSE;

				phase := SHARPEN;
				drawnPixelCounter(posX := posX, targetPosX := targetPosX, reset := TRUE);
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
						
			ELSIF (NOT isDrawingDone) AND ((cmdArray[cmdIndex] = '') OR (cmdIndex = cmdIndexMax)) THEN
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
					drawnPixelCounter(posX := posX, targetPosX := targetPosX, reset := FALSE);
							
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

