PROGRAM _INIT

	(*	----------   START CONDITIONS   ----------	*)

	phase := HOMING;
	
	
	(*	---   Homing start conditions   ---   *)
	
	homingStep := HOME_Z;
	
	isHoming := TRUE;
	axis := Z_AXIS;
	moves := 0;
	
	
	(*	---   Sharpen   ---	*)
	
	sharpeningStep := Z_UP_BEFORE_SHARPEN;
	
	needsSharpening := FALSE;
	timer(IN := FALSE, PT := T#3s);
	
	
	(*	---   Calibrate   ---	 *)
	
	calibrationStep := X_TO_ZERO;
	
	
	(*	---   Resume (Saved pos)   --- 	*)
		
	resumeStep := X_TO_SAVED;
	
	savedPosX := 0;
	savedPosY := 0;
	savedPenUp := TRUE;
	
	
	(*	---   Draw   --- *)
	
	drawingStep := READ_CMD;
	
	cmdIndex := 1;
	cmdIndexMax := SIZEOF(cmdArray) / SIZEOF(cmdArray[1]);
	cmdString := '';
	isDrawingDone := FALSE;
	
	tcpState :=TCPSTATE_OPEN_SOCKET;
	
END_PROGRAM



PROGRAM _CYCLIC

	(*	----------   SAFETY STOP   ----------	*)

	(*	All endstops are NC (Normally closed = TRUE when no input). 
		This means IF they are FALSE, the endstop is engaged.
		IF the endstop is engaged, then we shut off the axis, so nothing breaks.  *)

	IF(NOT I_Endstop_X)THEN
		Q_Disable_X := TRUE;
	END_IF
	IF(NOT I_Endstop_Y)THEN
		Q_Disable_Y := TRUE;
	END_IF
	IF(NOT I_Endstop_Z)THEN
		Q_Disable_Z := TRUE;
	END_IF
	
	
	
	(*	----------   STATE MACHINE #1: DECIDE (PHASES AND PHASE-STEPS)  ----------	*)

	(*	This statemachine is a CASE in CASE setup. 
		Outer CASE decides the PHASE. Inner CASE decides the PHASE-STEP.
	Each step sets axis and moves; state machine #2 executes the moves.
	
		TCP: Open server --> Wait for client to connect --> Receive msg --> Send same msg back --> Wait for new msg/Close if client disconnects
		HOMING:  HOME_Z  -->  HOME_X  -->  HOME_Y  -->  Z_TO_PAPER  -->  (DRAW)
		SHARPEN: Z_UP_BEFORE_SHARPEN  -->  X_TO_SHARPENER  -->  Z_INTO_SHARPENER  -->  SHARPENING  -->  Z_OUT_OF_SHARPENER  -->  (CALIBRATE)
		CALIBRATE: X_TO_ZERO  -->  Y_TO_ZERO  -->  Z_TO_PAPER_STOP  -->  Z_LIFT  -->  (RESUME)
		RESUME:  X_TO_SAVED  -->  Y_TO_SAVED  -->  PEN_TO_SAVED  -->  (DRAW)
		DRAW:    READ_CMD  -->  MOVE_PEN  -->  MOVE_X  -->  MOVE_Y  -->  (READ_CMD) / (SHARPEN) 												*)

	
	
		 	
	CASE (tcpState) OF
		TCPSTATE_OPEN_SOCKET:
			tcpOpen.enable :=TRUE;
			tcpOpen.port := 12345;
			tcpOpen.options := tcpOPT_REUSEADDR;
			tcpOpen();
			IF (tcpOpen.status = ERR_OK) THEN
				tcpState := TCPSTATE_WAIT4CONNECTION;	
			END_IF  
		TCPSTATE_WAIT4CONNECTION:
			tcpServer.enable :=TRUE;
			tcpServer.ident :=tcpOpen.ident;
			tcpServer();
			IF (tcpServer.status = ERR_OK) THEN
				tcpState := TCPSTATE_RECEIVE;
			END_IF
		TCPSTATE_RECEIVE:
			tcpRecv.enable :=TRUE;
			tcpRecv.ident := tcpServer.identclnt;
			tcpRecv.pData := ADR(msgRecv);
			tcpRecv.datamax := SIZEOF(msgRecv);
			tcpRecv();
			IF (tcpRecv.status = ERR_OK) THEN 
				IF (tcpRecv.recvlen = 0) THEN
					tcpState := TCPSTATE_CLOSE;
				ELSE
					tcpState := TCPSTATE_SEND;
					msgSend := LEFT(msgRecv,UDINT_TO_INT(tcpRecv.recvlen));
				END_IF
			END_IF
		TCPSTATE_SEND:
			tcpSend.enable := TRUE;
			tcpSend.ident := tcpServer.identclnt;
			tcpSend.pData := ADR(msgSend);
			tcpSend.datalen := brsstrlen(ADR(msgSend));
			tcpSend();
			IF (tcpSend.status = ERR_OK) THEN
				tcpState := TCPSTATE_RECEIVE;
				
			END_IF
			 
		TCPSTATE_CLOSE:
			tcpCloseClnt.enable := TRUE;
			tcpCloseClnt.ident := tcpServer.identclnt;
			tcpCloseClnt();
			IF (tcpCloseClnt.status = ERR_OK) THEN
				tcpState := TCPSTATE_WAIT4CONNECTION;
			END_IF
		

	END_CASE
	
	CASE (phase) OF
	
	
		
		
		(*	----- HOMING -----	*)
		
		HOMING:
			CASE (homingStep) OF
				
				HOME_Z:
					axis := Z_AXIS;

					IF isHoming THEN
						moves := -100;
					END_IF

					IF (NOT I_Endstop_Z) THEN
						isHoming := FALSE;
						Q_Disable_Z:= FALSE;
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
						Q_Disable_X:= FALSE;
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
						Q_Disable_Y:= FALSE;
						moves := 2000;
					ELSIF ((NOT isHoming) AND (moves = 0) ) THEN
						phase := SHARPEN;
						sharpeningStep := Z_UP_BEFORE_SHARPEN;
						
						axis := Z_AXIS;
						isHoming := TRUE;
						posY := 0;
					END_IF

			END_CASE

			
		(*	-----   SHARPEN   ---	*)
			
		SHARPEN:
			CASE (sharpeningStep) OF
				
				Z_UP_BEFORE_SHARPEN:
					Q_Disable_Z := FALSE;
					axis := Z_AXIS;

					IF isHoming THEN
						moves := -100;
					END_IF

					IF (NOT I_Endstop_Z) THEN
						isHoming := FALSE;
						Q_Disable_Z:= FALSE;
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
					Q_Disable_Z := FALSE;
					axis := Z_AXIS;

					IF isHoming THEN
						moves := -100;
					END_IF

					IF (NOT I_Endstop_Z) THEN
						isHoming := FALSE;
						Q_Disable_Z:= FALSE;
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

		
			
		(*	-----   CALIBRATE   ---	*)	
			
		CALIBRATE:
			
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
						Q_Disable_Z := FALSE;
						
					END_IF
				
	
				Z_LIFT:
					Q_Disable_Z := FALSE;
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
			

			
		(*	-----   RESUME   ---	*)
			
		RESUME:
			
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
			
			

		(*	-----   DRAW   ---	*)
					
		DRAW:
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
						Q_Disable_Z := FALSE;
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
		
	END_CASE

	
	
	(*	----------   PENCIL FORCE   ----------	*)
	(* 	If the ENDSTOP PEN is engaged and the Z-axis is TRUE (Away from stop) 
	    -->  Turn off the Z-axis, so we don't ruin our pen. *)

	IF (NOT I_Endstop_Pen) AND Q_Dir_Z THEN
		Q_Disable_Z := TRUE;
	END_IF

	
	
	
	(*	----------   STATE MACHINE #2: EXECUTE (MOVE ONE AXIS)  ----------	*)

	(*	Executes the moves decided by state machine #1. One move (toggle) per cycle on the axis in 'axis'.

		IF axis = X_AXIS    -->   Move X-motor.
		IF axis = Y_AXIS    -->   Move Y-motor.
		IF axis = Z_AXIS    -->   Move Z-motor.																*)

	
	CASE(axis) OF
		
		(*	---   X_AXIS MOVE  ---	*)
		(*	If moves < 0  	-->		Direction towards STOP (False)
		Change X-motor once
		Count the move you've made.


		If moves > 0	-->	   	Direction away from STOP (TRUE)
		Change X-motor once
		Count the move you've made.  		*)

		X_AXIS:
			
			IF moves < 0 THEN

				Q_Dir_X := FALSE;
				Q_Move_X := NOT Q_Move_X;
				moves := moves +1;
			ELSIF moves > 0 THEN

				Q_Dir_X := TRUE;
				moves := moves -1;
				Q_Move_X := NOT Q_Move_X;
			END_IF

			
			
		(*	---   Y_AXIS MOVE  ---	*)
			
		Y_AXIS:

			IF moves < 0 THEN

				Q_Dir_Y := FALSE;
				Q_Move_Y := NOT Q_Move_Y;
				moves := moves +1;
			ELSIF moves > 0 THEN

				Q_Dir_Y := TRUE;
				Q_Move_Y := NOT Q_Move_Y;
				moves := moves -1;
			END_IF

		
			
		(*	---   Z_AXIS MOVE  ---	*)
			
		Z_AXIS:
			
			IF moves < 0 THEN

				Q_Dir_Z := FALSE;
				Q_Move_Z := NOT Q_Move_Z;
				moves := moves +1;
			ELSIF moves > 0 THEN

				Q_Dir_Z := TRUE;
				Q_Move_Z := NOT Q_Move_Z;
				moves := moves -1;
			END_IF
		
	END_CASE
	
	
	
END_PROGRAM


PROGRAM _EXIT
	tcpCloseClnt.enable := TRUE;
	tcpCloseClnt.ident := tcpServer.identclnt;
	tcpCloseClnt();
				
	tcpCloseServ.enable := TRUE;
	tcpCloseServ.ident := tcpOpen.ident;
	tcpCloseServ();
	
END_PROGRAM
