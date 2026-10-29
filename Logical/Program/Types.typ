
TYPE
	AXIS : 
		( (*What axis are we operating on*)
		X_AXIS, (*Operating on X-axis*)
		Y_AXIS, (*Operating on Y-axis*)
		Z_AXIS, (*Operating on Z-axis*)
		NO_AXIS
		);
	PHASE : 
		(
		HOMING, (*Finding home*)
		SHARPEN,
		CALIBRATE,
		RESUME,
		DRAW (*Drawing on paper*)
		);
	HOMING_STEP : 
		(
		HOME_Z, (*Homing on Z-axis*)
		HOME_X, (*Homing on X-axis*)
		HOME_Y (*Hoiming on Y-axis*)
		);
	SHARPEN_STEP : 
		(
		Z_UP_BEFORE_SHARPEN,
		X_TO_SHARPENER,
		Z_INTO_SHARPENER,
		SHARPENING,
		Z_OUT_OF_SHARPENER
		);
	CALIBRATE_STEP : 
		(
		X_TO_ZERO,
		Y_TO_ZERO,
		Z_TO_PAPER_STOP,
		Z_LIFT
		);
	RESUME_STEP : 
		(
		X_TO_SAVED,
		Y_TO_SAVED,
		PEN_TO_SAVED
		);
	DRAW_STEP : 
		(
		READ_CMD, (*Reading syntax string*)
		MOVE_PEN, (*Correcting height of pen*)
		MOVE_X, (*Moving to X-coordinate*)
		MOVE_Y (*Moving to Y-coordinate*)
		);
END_TYPE
