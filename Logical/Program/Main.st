PROGRAM _INIT
	
	(*	----------   START CONDITIONS   ----------	*)
	
	(*	Always start with homing sequence, before we do anything else.
			- Start with the Z-axis (Move pen fully up, so we don't collide with the sharpener
			- We dont know how many moves to move yet
			- We are homing
			- We are not done homing															*)
	
	axis := Z_AXIS; 	
	moves := 0; 		
	isHoming := TRUE; 
	isHomingDone := FALSE;
	
	
	phase := HOMING;
	homingStep := HOME_Z;
	drawingStep := READ_CMD;
	
	
END_PROGRAM



PROGRAM _CYCLIC
	
	(*	----------   SAFETY STOP   ----------	*)
	
	(*	All endstops are NC (Normally closed = TRUE when no input). This means IF they are FALSE, the endstop is engaged. 
		IF the endstop is engaged, then we shut off the axis, so nothing breaks.											*)
	
	IF(NOT I_Endstop_X)THEN
		Q_Disable_X := TRUE;
	END_IF
	IF(NOT I_Endstop_Y)THEN
		Q_Disable_Y := TRUE;
	END_IF
	IF(NOT I_Endstop_Z)THEN
		Q_Disable_Z := TRUE;
	END_IF
	
	

	(*	----------   STATE MACHINE #1 FOR AXIS  ----------	*)
	
	(*	Basically a glorified IF statement. 
		
		IF axis = X_AXIS    -->   Run code in X_AXIS block.
		IF axis = Y_AXIS    -->   Run code in Y_AXIS block.
		IF axis = Z_AXIS    -->   Run code in Z_AXIS block.
		IF axis = NO_AXIS   -->   Run code in NO_AXIS block.	*)
	
	CASE (phase) OF 		
	
		HOMING:
			
			CASE (homingStep) OF
				
				HOME_Z:
					axis := Z_AXIS;
					
					IF isHoming THEN
						moves := -100;
					END_IF
					
					
					
					IF (NOT I_Endstop_Z) THEN
						isHoming := FALSE;
						Q_Disable_Z:= FALSE;
						moves := 100;
						
						
					ELSIF ((NOT isHoming) AND (moves = 0) ) THEN
						isHoming := TRUE;
						homingStep := HOME_X;
					END_IF
					
						
					
					
					
				HOME_X:
					axis := X_AXIS;
					
					IF isHoming THEN
						moves := -100;
					END_IF
					
					
					
					IF (NOT I_Endstop_X) THEN
						isHoming := FALSE;
						Q_Disable_X:= FALSE;
						moves := 9000;
						
						
					ELSIF ((NOT isHoming) AND (moves = 0) ) THEN
						isHoming := TRUE;
						homingStep := HOME_Y;
					END_IF
				
					
					
				HOME_Y:
					axis := Y_AXIS;
					
					IF isHoming THEN
						moves := -100;
					END_IF
					
					
					
					IF (NOT I_Endstop_Y) THEN
						isHoming := FALSE;
						Q_Disable_Y:= FALSE;
						moves := 2000;
						
						
					ELSIF ((NOT isHoming) AND (moves = 0) ) THEN
						homingStep := Z_TO_PAPER;
						axis := Z_AXIS;
						moves := 8900;
						
						posX := 0;
						posY := 0;
						isPenUp := TRUE;
						isHoming := TRUE;
					END_IF
					
					
				Z_TO_PAPER:
					axis := Z_AXIS;
					
					IF (moves = 0) THEN
						phase := DRAW;
						drawingStep := READ_CMD;
					END_IF
							
				
				
			END_CASE
		
			
		DRAW:
			
			CASE (drawingStep) OF
			
			
			
			
			END_CASE
		
	END_CASE
	
				
			
			
		(*Z_AXIS:
				---   Z-HOMING SEQUENCE   ---	
				IF isHoming = TRUE   -->   Define direction, so we MOVE towards the endstop.
				Add negative moves, as we move towards endstop.  								
			
			IF isHoming THEN
				Q_Dir_Z := FALSE; 
				moves := -100;
			END_IF
				
			
				---   Z-END STOP SEQUENCE   ---	
				IF Z-ENDSTOP is engaged  -->   Stop homing, enable axis again (Was disabled in safety), add 100 moves. 
			
			IF(NOT I_Endstop_Z) THEN
				isHoming := FALSE;
				Q_Disable_Z:= FALSE;
				moves := 100; 
				 		

				---  Z-AXIS: MOVES = 0   ---	
				IF Homing is NOT done   -->   We need TO home X-axis
				IF Homing is done 	    -->   Calculate next X position and change to X-axis   
				
			ELSIF moves = 0 THEN
				IF isHomingDone THEN
					moves := (targetPosX - posX) * stepsPerPixel;
					posX := targetPosX;
					axis := X_AXIS;
				ELSE
					isHoming := TRUE;
					axis := X_AXIS;
				END_IF
			END_IF


			
		X_AXIS:
				---   X-HOMING SEQUENCE   ---	
				IF isHoming = TRUE   -->   Define direction, so we MOVE towards the endstop.
				Add negative moves, as we move towards endstop.  								
			
			IF isHoming THEN		
				Q_Dir_X := FALSE;
				moves := -100;
			END_IF
			

				---   X-END STOP SEQUENCE   ---	
				IF X-ENDSTOP is engaged  -->   Stop homing, enable axis again (Was disabled in safety), add 9000 moves.
				9000 moves is our new Y = 0, defined when homing is done.  
			
			IF(NOT I_Endstop_X) THEN
				isHoming := FALSE;
				Q_Disable_X:= FALSE;
				moves := 9000;
				
	
				---  X-AXIS: MOVES = 0   --- 
				IF Homing is NOT done   -->   We need TO home Y-axis
				IF Homing is done 	    -->   Calculate next Y position and change to Y-axis   
			
			ELSIF moves = 0 THEN
				IF isHomingDone THEN
					moves := (targetPosY - posY) * stepsPerPixel;
					posY := targetPosY;
					axis := Y_AXIS;
				ELSE
					isHoming := TRUE;
					axis := Y_AXIS;
				END_IF
			END_IF
			
		
		
		Y_AXIS:
				---   Y-HOMING SEQUENCE   ---	
				IF isHoming = TRUE   -->   Define direction, so we MOVE towards the endstop.
				Add negative moves, as we move towards endstop.  								
			
			IF isHoming THEN
				Q_Dir_Y := FALSE;
				moves := -100;
			END_IF
			
			
				---   Y-END STOP SEQUENCE   ---	
				IF X-ENDSTOP is engaged  -->   Stop homing, enable axis again (Was disabled in safety), add 9000 moves.
				2000 moves is our new Y = 0. 
			
			IF(NOT I_Endstop_Y) THEN 
				isHoming := FALSE;
				Q_Disable_Y:= FALSE;
				moves := 2000;
				
			
				---  Y-AXIS: MOVES = 0   --- 
				IF Homing is NOT done   -->   X & Y are now at starting positions: posX=0, posY=0.
											  Move 8900 steps down on Z-axis, so the pen is just above the paper.
											  Set this position to posZ=0 and define tagert positions.
											  Start pencil sharpener
				
				IF Homing is done   -->   Change axis to NO_AXIS and begin to draw.   
				
			ELSIF moves = 0 THEN
				IF isHomingDone THEN
					axis := NO_AXIS;
				ELSE
					isHoming := FALSE;
					isHomingDone := TRUE;
					posX := 0;
					posY := 0;
					timer(IN := FALSE, PT := T#3s);
					Q_Enable_Sharpner := TRUE;
					moves := 9000;
					axis := Z_AXIS;
					isPenUp := TRUE;
					targetPosX := 0;
					targetPosY := 0;
				END_IF
			END_IF
			
			
			
		NO_AXIS:
				---   NO_AXIS READ STRING   ---	
				Define penAction, commaPos AND barPos from the string, IF the syntax is complete segment (Includes a |).	
			
			IF FIND(syntaxSeq, '|') > 0 THEN
				penAction := LEFT(syntaxSeq, 1);
				commaPos  := FIND(syntaxSeq, ',');
				barPos    := FIND(syntaxSeq, '|');
				
					Target pos is defined with MID(string, length, start).
				
					X length: Comma pos -2 (Subtract action and comma pos)
					X start: 2 (After action)
				
					Y length: Bar pos - comma pos - 1
					Y start: Comma + 1      								
				
				targetPosX := STRING_TO_INT( MID(syntaxSeq, commaPos - 2, 2) );
				targetPosY := STRING_TO_INT( MID(syntaxSeq, barPos - commaPos - 1, commaPos + 1) );
				
					Clear out the string	
				syntaxSeq := DELETE(syntaxSeq, barPos, 1);
			

				 Checks AND corrects the height OF the pen.  
		
				IF (penAction = 'D') AND isPenUp THEN
					
					moves := penSteps;
					isPenUp := FALSE;

				ELSIF (penAction = 'U') AND NOT isPenUp THEN
					
					moves := -penSteps;
					isPenUp := TRUE;
					Q_Disable_Z := FALSE;
				END_IF
				
		
				axis := Z_AXIS;
			END_IF
		

			 D: Down (Away from stop = postive moves).
   			   U: UP (Towards stop = negative moves).
   			   IF the pen is already at the right height, then do nothing. *) 
		
		
		

			
	
	(*	----------   PENCIL SHARPENER   ----------	*)
	(* 	The timer runs as long as the sharpener is on.
		After 3s the sharpener is shut off and the timer is reset. *)
	
	IF Q_Enable_Sharpner THEN
		timer(IN := TRUE);
		IF timer.Q THEN
			Q_Enable_Sharpner := FALSE;
			timer(IN := FALSE);
		END_IF
	END_IF


	(*	----------   PENCIL FORCE   ----------	*)
	(* 	If the ENDSTOP PEN is engaged and the Z-axis is true (Away from stop) -->   Turn off the Z-axis, so we don't ruin our pen. *)
	
	IF (NOT I_EndStop_Pen) AND Q_Dir_Z THEN
		Q_Disable_Z := TRUE;
	END_IF

	
	
	(*	----------   STATE MACHINE #2 FOR AXIS  ----------	*)
	
	(*	Basically a glorified IF statement. 
		
		IF axis = X_AXIS    -->   Run code in X_AXIS block.
		IF axis = Y_AXIS    -->   Run code in Y_AXIS block.
		IF axis = Z_AXIS    -->   Run code in Z_AXIS block.	*)
	
	
	
	CASE(axis) OF
		
	
		X_AXIS:
			
			(*	---   X_AXIS MOVE  ---	*)
			(*	If moves < 0  	-->		Direction towards STOP (False)
										Change X-motor once
										Count the move you've made.
		
		
				If moves > 0	-->	   	Direction away from STOP (TRUE)
										Change X-motor once
										Count the move you've made.  		*)
			
			IF moves < 0 THEN
				
				Q_Dir_X := FALSE;
				Q_Move_X := NOT Q_Move_X;
				moves := moves +1;			
				
			ELSIF moves > 0 THEN		
				
				Q_Dir_X := TRUE;		
				moves := moves -1;		
				Q_Move_X := NOT Q_Move_X;
				
			END_IF
	

			
		Y_AXIS:
			
			(*	---   X_AXIS MOVE  ---	*)
			(*	If moves < 0  	-->		Direction towards STOP (False)
										Change Y-motor once
										Count the move you've made.
		
		
				If moves > 0	-->	   	Direction away from STOP (TRUE)
										Change Y-motor once
										Count the move you've made.  		*)
			
			IF moves < 0 THEN
				
				Q_Dir_Y := FALSE;
				Q_Move_Y := NOT Q_Move_Y;
				moves := moves +1;
				
			ELSIF moves > 0 THEN
				
				Q_Dir_Y := TRUE;
				Q_Move_Y := NOT Q_Move_Y;
				moves := moves -1;
				
			END_IF
	
				
		
		Z_AXIS:
			
			(*	---   X_AXIS MOVE  ---	*)
			(*	If moves < 0  	-->		Direction towards STOP (False)
										Change Z-motor once
										Count the move you've made.
		
		
				If moves > 0	-->	   	Direction away from STOP (TRUE)
										Change Z-motor once
										Count the move you've made.  		*)
			
			IF moves < 0 THEN
				
				Q_Dir_Z := FALSE;
				Q_Move_Z := NOT Q_Move_Z;
				moves := moves +1;				
				
			ELSIF moves > 0 THEN
				
				Q_Dir_Z := TRUE;
				Q_Move_Z := NOT Q_Move_Z;
				moves := moves -1;
				
			END_IF
		
	END_CASE
	
	
END_PROGRAM



PROGRAM _EXIT
		
	 
END_PROGRAM