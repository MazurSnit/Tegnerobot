PROGRAM _INIT

	(* Initial values are set in Variables *)

END_PROGRAM



PROGRAM _CYCLIC
	
	(* ----------   MAIN CYCLE: DECIDE -> CHECK -> EXECUTE   ---------- *)
	(* Every cycle runs three parts in this order:
   		1. DECIDE  (state machine): sets axis and moves for the current step.
		2. CHECK   (checkIfMoveIsValid): disables an axis moving into a pressed endstop.
   		3. EXECUTE (executeMove): moves one step on axis.

   		State machine = CASE in CASE. Outer CASE = PHASE, inner CASE = STEP.

   		WAIT_FOR_DRAWING --> HOME --> SHARPEN --> CALIBRATE --> RESUME --> DRAW --> FINISH
        	                            ^                                   |
            	                        |---------- needsSharpening --------|				*)

	
	CASE phase OF
		
		
		(* WAIT_FOR_DRAWING:      
			Runs TCP with JAVA to receive cmdArray *)	
		WAIT_FOR_DRAWING:
			runTcpServer;
			IF isAllReceived AND tcpState = TCPSTATE_FINISHED THEN
				phase := HOME;
			END_IF
			
		(* HOME:      
			HOME_Z --> HOME_X --> HOME_Y *)		
		HOME:
			homeAxis;

			
		(* SHARPEN:   
			Z_UP_BEFORE_SHARPEN --> X_TO_SHARPENER --> Z_INTO_SHARPENER --> SHARPENING --> Z_OUT_OF_SHARPENER   *)
		SHARPEN:
			sharpenPen;

			
		(* CALIBRATE: 
			X_TO_ZERO --> Y_TO_ZERO --> Z_TO_PAPER_STOP --> Z_LIFT	*)	
		CALIBRATE:
			calibratePen;

			
		(* RESUME:    
			X_TO_SAVED --> Y_TO_SAVED --> Z_TO_SAVED	*)
		RESUME:
			resumeDrawing;
			

		(* DRAW:      
			READ_CMD --> Z_TO_TARGET --> X_TO_TARGET --> Y_TO_TARGET --> (READ_CMD)/SHARPEN/FINISH	*)
		DRAW:
			drawCommand;
		
		(* FINISH:    
			PARK_Z --> PARK_X --> PARK_Y --> PARKED	*)
		FINISH:
			parkPenAndShowDrawing;
		
		
	END_CASE

	(* CHECK: Does the move cause a collision? *)
	checkIfMoveIsValid;
	
	(* EXECUTE the move, if a move and axis is chosen *)
	executeMove;
	
	
END_PROGRAM


PROGRAM _EXIT
	
	(* EXIT TCP when program is stopped *)
	tcpExit;
	
END_PROGRAM
