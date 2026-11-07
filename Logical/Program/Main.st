PROGRAM _INIT

	(*	----------   START CONDITIONS   ----------	*)
	
	(*   PHASE   *)
	phase := TCPSERVER;
	
	(*   TCP   *)
	tcpState := TCPSTATE_OPEN_SOCKET;
	
	
	(*   ---   STATE MACHINE #1   ---   *)
	
	(*   Homing   *)
	homingStep := HOME_Z;
	
	isHoming := TRUE;
	axis := Z_AXIS;
	moves := 0;
	
	(*   Sharpen   *)
	sharpeningStep := Z_UP_BEFORE_SHARPEN;
	
	needsSharpening := FALSE;
	timer(IN := FALSE, PT := T#3s);
	
	(*   Calibrate   *)
	calibrationStep := X_TO_ZERO;
	
	(*   Resume   *)
	resumeStep := X_TO_SAVED;
	
	savedPosX := 0;
	savedPosY := 0;
	savedPenUp := TRUE;
	
	(*   Draw   *)
	drawingStep := READ_CMD;
	
	cmdIndex := 1;
	cmdIndexMax := SIZEOF(cmdArray) / SIZEOF(cmdArray[1]);
	cmdString := '';
	isDrawingDone := FALSE;
	
END_PROGRAM



PROGRAM _CYCLIC


												
	(*   ---   RUN TCP (AND SAVE COMMANDS IN ARRAY LATER)   ---   *)
	RunTcpServer;
		 	
	
	(*	---  STATE MACHINE #1: DECIDE MOVES AND AXIS   ---   *)
	(*	HOMING  -->  SHARPEN  -->  CALIBRATE  -->  RESUME  -->  DRAW  -->  DRAW / SHARPEN -->  (...)	*)
	
	CASE (phase) OF
	
		HOMING:
			HomeAxes;
			
		SHARPEN:
			SharpenPen;
			
		CALIBRATE:
			CalibratePen;
			
		RESUME:
			ResumeDrawing;
					
		DRAW:
			DrawCommands;
		
	END_CASE


	(*   ---   	CHECK IF THE MOVE IS SAFE   ---   *)
	CheckIfMoveIsValid;
	
	
	
	(*   ---   STATE MACHINE #2: EXECUTE MOVE ON AXIS   ---   *)
	ExecuteMove;
	
	
	
END_PROGRAM


PROGRAM _EXIT
	
	(*   TCP   *)
	tcpCloseClnt.enable := TRUE;
	tcpCloseClnt.ident := tcpServer.identclnt;
	tcpCloseClnt();
				
	tcpCloseServ.enable := TRUE;
	tcpCloseServ.ident := tcpOpen.ident;
	tcpCloseServ();
	
END_PROGRAM
