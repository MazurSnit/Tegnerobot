
TYPE
	AXIS : 
		( (*What AXIS we are currently using*)
		X_AXIS, (*Operating on X-axis*)
		Y_AXIS, (*Operating on Y-axis*)
		Z_AXIS, (*Operating on Z-axis*)
		NO_AXIS (*No axis moves*)
		);
	PHASE : 
		( (*What PHASE we are currently in*)
		WAIT_FOR_DRAWING, (*Wait for PLC to receive commands from JAVA*)
		HOME, (*Find ENDSTOPS*)
		SHARPEN, (*Sharpen the pen*)
		CALIBRATE, (*Find the paper height on Z-axis*)
		RESUME, (*Return to saved location before SHARPEN*)
		DRAW, (*Draw on paper*)
		FINISH (*Park pen and show drawing*)
		);
	TCPSTATE : 
		( (*What the TCP connection to Java is doing*)
		TCPSTATE_OPEN_SOCKET, (*Open server socket on tcpPort*)
		TCPSTATE_WAIT4CONNECTION, (*Wait for Java to connect*)
		TCPSTATE_WAIT4ROOM, (*Wait for a free slot in cmdArray*)
		TCPSTATE_SEND_READY, (*Send READY| to Java*)
		TCPSTATE_RECEIVE, (*Receive one command or DONE|*)
		TCPSTATE_CLOSE, (*Close CLIENT (Java) and SERVER*)
		TCPSTATE_FINISHED (*TCP closed and all commands are received*)
		);
	HOME_STEP : 
		( (*STEPS in HOME phase*)
		HOME_Z, (*Find Z-ENDSTOP and back off*)
		HOME_X, (*Find X-ENDSTOP and back off to SHARPENER*)
		HOME_Y (*Find Y-ENDSTOP and back off to Y=0 in coordinate system*)
		);
	SHARPEN_STEP : 
		( (*STEPS in SHARPEN phase*)
		Z_UP_BEFORE_SHARPEN, (*Lift pen to Z-ENDSTOP to ensure no collision with the sharpener*)
		X_TO_SHARPENER, (*Moving pen to above the sharpener*)
		Z_INTO_SHARPENER, (*Moving pen into the sharpener until PEN-ENDSTOP is engaged*)
		SHARPENING, (*Sharpening pen for sharpenTime*)
		Z_OUT_OF_SHARPENER (*Moving pen out of sharpener*)
		);
	CALIBRATE_STEP : 
		( (*STEPS in CALIBRATE phase*)
		X_TO_ZERO, (*Moving pen to X = 0*)
		Y_TO_ZERO, (*Moving pen to Y = 0*)
		Z_TO_PAPER_STOP, (*Moving pen down the paper*)
		Z_LIFT (*Moving pen up from the paper*)
		);
	RESUME_STEP : 
		( (*STEPS in RESUME phase*)
		X_TO_SAVED, (*Moving pen back to X-position where we left off*)
		Y_TO_SAVED, (*Moving pen back to Y-position where we left off*)
		Z_TO_SAVED (*Moving pen back to Z-position where we left off*)
		);
	DRAW_STEP : 
		( (*STEPS in DRAW phase*)
		READ_CMD, (*Reading syntax string*)
		Z_TO_TARGET, (*Correcting height of pen*)
		X_TO_TARGET, (*Moving to X-coordinate*)
		Y_TO_TARGET (*Moving to Y-coordinate*)
		);
	FINISH_STEP : 
		( (*STEPS in FINISH phase*)
		PARK_Z, (*Lift pen to Z-endstop*)
		PARK_X, (*Find X-ENDSTOP and back off*)
		PARK_Y, (*Move Y away from endstop to present drawing*)
		PARKED (*Robot parked. No more action*)
		);
END_TYPE
