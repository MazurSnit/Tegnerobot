
ACTION executeMove: 

		
	(*	----------   EXECUTE MOVE ONE AXIS  ----------	*)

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
				Q_Move_X := NOT Q_Move_X;
				moves := moves -1;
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
				
				debugZDown := debugZDown +1;
			ELSIF moves > 0 THEN

				Q_Dir_Z := TRUE;
				Q_Move_Z := NOT Q_Move_Z;
				moves := moves -1;
				
				debugZUp := debugZUp +1;
			END_IF
		
	END_CASE
	
	
	
END_ACTION
