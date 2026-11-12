PROGRAM _INIT

	(*	----------   START CONDITIONS   ----------	*)

	phase := WAITING_FOR_DRAWING;
	
	
	tcpInitial;
	
	homingInitial;
	
	sharpenInitial;
	
	calibrateInitial;
	
	resumeInitial;

	drawInitial;
	
END_PROGRAM



PROGRAM _CYCLIC
	
	
	
	
	(*	----------   STATE MACHINE #1: DECIDE (PHASES AND PHASE-STEPS)  ----------	*)

	(*	This statemachine is a CASE in CASE setup. 
	Outer CASE decides the PHASE. Inner CASE decides the PHASE-STEP.
	Each step sets axis and moves; state machine #2 executes the moves.
	
	HOMING:  HOME_Z  -->  HOME_X  -->  HOME_Y  --> (SHARPEN)
	SHARPEN: Z_UP_BEFORE_SHARPEN  -->  X_TO_SHARPENER  -->  Z_INTO_SHARPENER  -->  SHARPENING  -->  Z_OUT_OF_SHARPENER  -->  (CALIBRATE)
	CALIBRATE: X_TO_ZERO  -->  Y_TO_ZERO  -->  Z_TO_PAPER_STOP  -->  Z_LIFT  -->  (RESUME)
	RESUME:  X_TO_SAVED  -->  Y_TO_SAVED  -->  PEN_TO_SAVED  -->  (DRAW)
	DRAW:    READ_CMD  -->  MOVE_PEN  -->  MOVE_X  -->  MOVE_Y  -->  (READ_CMD) / (SHARPEN) 												*)

	
	CASE (phase) OF
		
		
		WAITING_FOR_DRAWING:
			runTcpServer;
			IF isAllReceived AND tcpState = TCPSTATE_FINISHED THEN
				phase := HOMING;
			END_IF
			
		(*	----- HOMING -----	*)
		
		HOMING:
			homeAxis;

			
		(*	-----   SHARPEN   -----	*)
			
		SHARPEN:
			sharpenPen;

			
		(*	-----   CALIBRATE   -----	*)	
			
		CALIBRATE:
			calibratePen;

			
		(*	-----   RESUME   -----	*)
			
		RESUME:
			resumeDrawing;
			

		(*	-----   DRAW   -----	*)
					
		DRAW:
			drawCommand;
		
		(*	-----   FINISHED   -----	*)
		FINISHED:
			parkPenAndShowDrawing;
		
		
	END_CASE

	
	checkIfMoveIsValid;
	
	executeMove;
	
	
END_PROGRAM


PROGRAM _EXIT
	
	tcpExit;
	
END_PROGRAM
