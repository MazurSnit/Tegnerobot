PROGRAM _INIT

	// Initial values are set in Variables.

END_PROGRAM



PROGRAM _CYCLIC
	
	(* ----------   MAIN CYCLE:  DECIDE -->  CHECK  -->  EXECUTE   ---------- 
		
		Every cycle runs three parts in this order:
	
   		1. DECIDE: 	Axis, and moves (direction).
		2. CHECK: 	Disable axis if moving into an engaged endstop.
   		3. EXECUTE:	Moves one step on axis.								*)
	
	
	

	(* ----------   STATE MACHINE: DECIDE ---------- 
	
		CASE in CASE construction.  
	
		Outer CASE = PHASE, Inner CASE = STEP.

		PHASES:
		WAIT_FOR_DRAWING  -->  HOME  -->  SHARPEN  -->  RESUME  -->  DRAW  --> FINISH
		                                     ^                         |
		                                 drawnPixelCounter.pixelLimitReached 			
	
		All phases are written in ACTION files.										*)
	
	CASE phase OF
		
		(* WAIT FOR DRAWING: Runs TCP with JAVA to receive cmdArray. *)	
		WAIT_FOR_DRAWING:
			runTcpServer;
			IF isAllReceived AND tcpState = TCPSTATE_FINISHED THEN
				phase := HOME;
			END_IF
			
		(* HOME: Find endstops to calibrate location. *)		
		HOME:
			homeAxis;	// HOME_Z  -->  HOME_X  -->  HOME_Y

			
		(* SHARPEN: Sharpen pen at the beginning and when pixel limit is reached. *)   
		SHARPEN:
			sharpenPen;	// Z_UP_BEFORE_SHARPEN  -->  X_TO_SHARPENER  -->  Z_INTO_SHARPENER  -->  SHARPENING  -->  Z_OUT_OF_SHARPENER  -->  RESUME_X 
			
		(* DRAW: Read commands. *)     
		DRAW:
			drawCommand;	// READ_CMD  -->  Z_TO_TARGET  -->  X_TO_TARGET  -->  Y_TO_TARGET  -->  READ_CMD / SHARPEN / FINISH
		
		(* FINISH: Park the robot and present the drawing. *)
		FINISH:
			parkPenAndShowDrawing;	// PARK_Z --> PARK_X --> PARK_Y --> PARKED
		
	END_CASE

	
	
	(* ----------   SAFETY CHECK: Is the move valid ---------- 
		
		Disable axis IF moving into an engaged endstop. Ensures no collisions. *)
	
	checkIfMoveIsValid;
	
	
	
	(* ----------   EXECUTE MOVE: Move the robot ---------- 
		
		Engage the stepper motor ONCE of the given axis, if there is a move to make. *)

	executeMove;
	
	
END_PROGRAM


PROGRAM _EXIT
	
	tcpExit;  // Make sure the TCP is exited, when program is stopped.
	
END_PROGRAM
