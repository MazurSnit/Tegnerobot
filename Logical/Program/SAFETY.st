
ACTION checkIfMoveIsValid: 

	(* ---------------   SAFETY CHECK   ---------------
		
		An axis is disabled when it moves towards an endstop that is engaged.
		Moving away from an endstop is always allowed.
		All endstops are NC: FALSE = engaged.
	
		Direction is read from the sign of moves:
	
			moves < 0  -->  towards X/Y/Z endstop
			moves > 0  -->  towards pen stop (pen moves down)		*)
	

	(*	---   X-axis   ---  *)
	IF (NOT I_Endstop_X) AND (moves < 0) THEN
		Q_Disable_X := TRUE;
	ELSE
		Q_Disable_X := FALSE;
	END_IF

	
	(*	---   Y-axis   ---	*)
	IF (NOT I_Endstop_Y) AND (moves < 0) THEN
		Q_Disable_Y := TRUE;
	ELSE
		Q_Disable_Y := FALSE;
	END_IF

	
	(*	---   Z-axis   ---	*)
	IF (NOT I_Endstop_Z) AND (moves < 0) THEN
		Q_Disable_Z := TRUE;
	ELSIF (NOT I_Endstop_Pen) AND (moves > 0) THEN
		Q_Disable_Z := TRUE;
	ELSE
		Q_Disable_Z := FALSE;
	END_IF
	
	
END_ACTION
