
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
		DRAW (*Drawing on paper*)
		);
	HOMING_STEP : 
		(
		HOME_Z, (*Homing on Z-axis*)
		HOME_X, (*Homing on X-axis*)
		HOME_Y, (*Hoiming on Y-axis*)
		Z_TO_PAPER (*Setting Z-axis so pen is at the right hight*)
		);
	DRAW_STEP : 
		(
		READ_CMD, (*Reading syntax string*)
		MOVE_PEN, (*Correcting height of pen*)
		MOVE_X, (*Moving to X-coordinate*)
		MOVE_Y (*Moving to Y-coordinate*)
		);
END_TYPE
