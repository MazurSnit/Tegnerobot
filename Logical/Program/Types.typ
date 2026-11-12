
TYPE
	AXIS : 
		( (*What AXIS we are currently using*)
		X_AXIS, (*Operating on X-axis*)
		Y_AXIS, (*Operating on Y-axis*)
		Z_AXIS, (*Operating on Z-axis*)
		NO_AXIS
		);
	PHASE : 
		( (*What PHASE we are currently in*)
		WAITING_FOR_DRAWING, (*Wait for PLC to receive commands from JAVA*)
		HOMING, (*Finding home (Endstops)*)
		SHARPEN, (*Sharpening pen*)
		CALIBRATE, (*Calibrating Z-height*)
		RESUME, (*Resuming to location where we left off*)
		DRAW, (*Drawing on paper*)
		FINISHED (*Finished the drawing*)
		);
	HOMING_STEP : 
		(
		HOME_Z, (*Homing on Z-axis*)
		HOME_X, (*Homing on X-axis*)
		HOME_Y (*Hoiming on Y-axis*)
		);
	SHARPEN_STEP : 
		(
		Z_UP_BEFORE_SHARPEN, (*Moving pen up ensuring no collision with the sharpener*)
		X_TO_SHARPENER, (*Moving pen to above the sharpener*)
		Z_INTO_SHARPENER, (*Moving pen into sharpener*)
		SHARPENING, (*Sharpening pen (Sharpener is ON)*)
		Z_OUT_OF_SHARPENER (*Moving pen out of sharpener*)
		);
	CALIBRATE_STEP : 
		(
		X_TO_ZERO, (*Moving pen to X = 0*)
		Y_TO_ZERO, (*Moving pen to Y = 0*)
		Z_TO_PAPER_STOP, (*Moving pen down the paper*)
		Z_LIFT (*Moving pen up from the paper*)
		);
	RESUME_STEP : 
		(
		X_TO_SAVED, (*Moving pen back to X-position where we left off*)
		Y_TO_SAVED, (*Moving pen back to Y-position where we left off*)
		PEN_TO_SAVED
		);
	DRAW_STEP : 
		(
		READ_CMD, (*Reading syntax string*)
		MOVE_PEN, (*Correcting height of pen*)
		MOVE_X, (*Moving to X-coordinate*)
		MOVE_Y (*Moving to Y-coordinate*)
		);
	FINISHED_STEP : 
		(
		PARK_Z,
		PARK_X,
		PARK_Y,
		PARKED
		);
	TCPSTATE : 
		( (*What the TCP connection to Java is doing*)
		TCPSTATE_OPEN_SOCKET,
		TCPSTATE_WAIT4CONNECTION,
		TCPSTATE_WAIT4ROOM,
		TCPSTATE_SEND_READY, (*Send READY| to Java*)
		TCPSTATE_RECEIVE,
		TCPSTATE_CLOSE,
		TCPSTATE_FINISHED
		);
END_TYPE
