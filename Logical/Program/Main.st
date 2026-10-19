
PROGRAM _INIT
	
	axis := Z_AXIS; 	
	moves := 0; 		
	isHoming := TRUE; 
	
	(* Startbetingelser: Hvilken akse starter vi med, nulstiller moves og sætter søgning til sand. *)
	
END_PROGRAM

PROGRAM _CYCLIC
	
	(* Alle endestop er NC (Normally closed). DVS. at den i normal tilstand er True. Når de aktiveres er de False *)
	
	IF(NOT I_Endstop_X)THEN
		Q_Disable_X := TRUE;
	END_IF
	IF(NOT I_Endstop_Y)THEN
		Q_Disable_Y := TRUE;
	END_IF
	IF(NOT I_Endstop_Z)THEN
		Q_Disable_Z := TRUE;
	END_IF
	
	(* Hvis XYZ-endestop er aktiveret, så slukkes XYZ-motor *)
	

	
	
	(* Tilstandsmaskine NR.1 ---- Lidt ala: IF axis = Z_AXIS THEN ... ELSIF axis = X_AXIS *)
	
	CASE(axis) OF 		
		
		Z_AXIS:
			IF isHoming THEN
				Q_Dir_Z := FALSE; 
				moves := -100;
			END_IF
			
			(* Hvis vi søger mod stop med isHoming, så sættes retning til false (Mod stop) og tælleren sættes til -100. *)
			
			
			IF(NOT I_Endstop_Z) THEN
				isHoming := FALSE;
				Q_Disable_Z:= FALSE;
				moves := 100; 
				 		
			(* Hvis endestop er trykket, sættes isHoming til FALSE (Da vi har fundet endestoppet). 
			   Motoren aktiveres (Da den er blevet slukket af sikkerhedstjek) og sætter move til 100, så endstop ikke er aktiveret. *)
				
				
			ELSIF moves = 0 THEN 		
				isHoming := TRUE;
				axis := X_AXIS;
			END_IF
		
			(* Hvis moves er 0, er tilbagekørslen færdig. Det er vigtigt at moves aldrig er 0 under søgningen!
			   isHoming gøres klar til næste akse, som bliver indstillet. *)
		
			
		X_AXIS:
			IF isHoming THEN		
				Q_Dir_X := FALSE;
				moves := -100;
			END_IF
			
			(* Hvis vi søger mod stop med isHoming, så sættes retning til false (Mod stop) og tælleren sættes til -100. *)
			
			
			IF(NOT I_Endstop_X) THEN
				isHoming := FALSE;
				Q_Disable_X:= FALSE;
				moves := 9000;
				
			(* Hvis endestop er trykket, sættes isHoming til FALSE (Da vi har fundet endestoppet). 
				Motoren aktiveres (Da den er blevet slukket af sikkerhedstjek) og move sættes til 9000, som er vores X_min. *)
				
				
			ELSIF moves = 0 THEN
				isHoming := TRUE;
				axis := Y_AXIS;	
			END_IF
			
			(* Hvis moves er 0, er tilbagekørslen færdig. Det er vigtigt at moves aldrig er 0 under søgningen!
			   isHoming gøres klar til næste akse, som bliver indstillet. *)
		
		
		Y_AXIS:
			IF isHoming THEN
				Q_Dir_Y := FALSE;
				moves := -100;
			END_IF
			
			(* Hvis vi søger mod stop med isHoming, så sættes retning til false (Mod stop) og tælleren sættes til -100. *)
			
			IF(NOT I_Endstop_Y) THEN 
				isHoming := FALSE;
				Q_Disable_Y:= FALSE;
				moves := 2000;
				
			(* Hvis endestop er trykket, sættes isHoming til FALSE (Da vi har fundet endestoppet). 
			   Motoren aktiveres (Da den er blevet slukket af sikkerhedstjek) og moves sættes til 2000, som er vores Y_min. *)
				
			ELSIF moves = 0 THEN		
				isHoming := TRUE;
				axis := Z_PAPER_AIR;	
			END_IF
			
			(* Hvis moves er 0, er tilbagekørslen færdig. Det er vigtigt at moves aldrig er 0 under søgningen!
			   isHoming gøres klar til næste akse, som bliver indstillet. *)
		
			
		Z_PAPER_AIR:
			IF isHoming THEN
				Q_Dir_Z := FALSE;
				moves := -100;
			END_IF
			
			(* Hvis vi søger mod stop med isHoming, så sættes retning til false (Mod stop) og tælleren sættes til -100. *)
			
		
			IF (NOT I_Endstop_Z) THEN
				isHoming := FALSE;
				Q_Disable_Z := FALSE;
				moves := 9000;
				
			(* Hvis endestop er trykket, sættes isHoming til FALSE (Da vi har fundet endestoppet). 
				Motoren aktiveres (Da den er blevet slukket af sikkerhedstjek) og move sættes til 9000, som er vores Z-højde lige over papiret. *)
			
				
			ELSIF moves = 0 THEN
				isHoming := TRUE;
				axis := NO_AXIS;
				POS_X := 0; 	
				POS_Y := 0;
				POS_Z := 0;
				timer(IN := FALSE, PT:= T#3s); 
				Q_Enable_Sharpner := TRUE;
			END_IF
			
			(*  Hvis moves er 0, er tilbagekørslen færdig. Det er vigtigt at moves aldrig er 0 under søgningen!
			   isHoming sættes til NO_AXIS, da der ikke er flere akser. Vi indstiller vores XYZ koordinater så nuværende position bliver (0,0,0) *)
			
			(* Timer: 
					  IN: (start/stop: tæller hvis true, stoppet hvis false) 
					  PT: (Preset time: Hvor lang tid skal der tælles) 
					  Q:  (Udgang: True når PT har talt færdigt) *)
			
			
		NO_AXIS:
			IF GO THEN
				pointIndex := 0;           // Start fra første punkt
				axis := NEXT_POINT;
			END_IF
			
			(* Hvis GO er true, så sættes index = 0 og vi går til næste punkt *)
			
			
			timer(IN:= TRUE); 
			IF(timer.Q) THEN		
				Q_Enable_Sharpner := FALSE;
			END_IF
			
			(* Timeren startes og hvis den er afsluttet slukkes spidseren. *)
		
		
		NEXT_POINT:                            // Hent næste punkt fra listen
			IF pointIndex <= 4 THEN
				TARGET_X := POINTS_X[pointIndex];
				TARGET_Y := POINTS_Y[pointIndex];
				TARGET_Z := POINTS_Z[pointIndex];
				moves := TARGET_Z - POS_Z;      // Pen op/ned først
				axis := GOTO_Z;
				
			(* Hent næste punkt fra array, hvis index findes og find antal moves mellem Z-pos og Z-target. Start med at flytte Z-aksen. *)
				
			ELSE                             
				GO := FALSE;
				axis := NO_AXIS;
			END_IF
			
			(* Hvis ikke index findes, må vi være færdige. GO og AXIS nulstilles. *)
			
			
		GOTO_Z:
			IF moves = 0 THEN
				POS_Z := TARGET_Z;              
				
				axis := GOTO_X;
				moves := TARGET_X - POS_X;      
			END_IF
			
			(* Hvis moves er 0, så er vi færdige med at bevæge os. Den nye position indstilles og næste akse klargøres. *)
			
			
		GOTO_X:                       
			IF moves = 0 THEN
				POS_X := TARGET_X;            
				
				axis := GOTO_Y;
				moves := TARGET_Y - POS_Y;
			END_IF
			
			(* Hvis moves er 0, så er vi færdige med at bevæge os. Den nye position indstilles og næste akse klargøres. *)
			

		GOTO_Y:
			IF moves = 0 THEN
				POS_Y := TARGET_Y;              
				
				axis := NEXT_POINT;
				pointIndex := pointIndex + 1; 
			END_IF
		
			(* Hvis moves er 0, så er vi færdige med at bevæge os. Den nye position indstilles og næste punkt indlæses. *)
		

	END_CASE
			
	
	IF (NOT I_EndStop_Pen) AND Q_Dir_Z THEN
		Q_Disable_Z := TRUE;
	END_IF
	
	(* Hvis Blyant-endestop er aktiveret og Z-retning er true (væk fra stop) så slukkes Z-motor. *)
	
	
	CASE(axis) OF
		
		X_AXIS, GOTO_X:
			IF moves < 0 THEN
				Q_Dir_X := FALSE;
				
				Q_Move_X := NOT Q_Move_X;
				moves := moves +1;			
				
			(* Hvis moves mindre end 0, så sættes retning til FALSE (mod stop). Vi skifter TRUE/FALSE på motoren og tæller +1. *)
				
			ELSIF moves > 0 THEN		
				Q_Dir_X := TRUE;		
				moves := moves -1;		
				Q_Move_X := NOT Q_Move_X;
			END_IF
	
			(* Hvis moves er større end 0, så sættes retning til TRUE (væk fra stop). Vi skifter TRUE/FALSE på motoren og tæller -1. *)
			
		
		Y_AXIS, GOTO_Y:
			IF moves < 0 THEN
				Q_Dir_Y := FALSE;
				
				Q_Move_Y := NOT Q_Move_Y;
				moves := moves +1;
				
			(* Hvis moves mindre end 0, så sættes retning til FALSE (mod stop). Vi skifter TRUE/FALSE på motoren og tæller +1. *)
				
				
			ELSIF moves > 0 THEN
				Q_Dir_Y := TRUE;
				
				Q_Move_Y := NOT Q_Move_Y;
				moves := moves -1;
			END_IF
			
			(* Hvis moves er større end 0, så sættes retning til TRUE (væk fra stop). Vi skifter TRUE/FALSE på motoren og tæller -1. *)
				
		
		Z_AXIS, Z_PAPER_AIR, GOTO_Z:
			IF moves < 0 THEN
				Q_Dir_Z := FALSE;
				
				Q_Move_Z := NOT Q_Move_Z;
				moves := moves +1;
				
			(* Hvis moves mindre end 0, så sættes retning til FALSE (mod stop). Vi skifter TRUE/FALSE på motoren og tæller +1. *)
				
				
			ELSIF moves > 0 THEN
				Q_Dir_Z := TRUE;
				
				Q_Move_Z := NOT Q_Move_Z;
				moves := moves -1;
			END_IF
		
			(* Hvis moves er større end 0, så sættes retning til TRUE (væk fra stop). Vi skifter TRUE/FALSE på motoren og tæller -1. *)
		
	END_CASE
	
	
	
END_PROGRAM

PROGRAM _EXIT
		
	 
END_PROGRAM