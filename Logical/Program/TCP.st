
ACTION runTcpServer: 

	
	(* ---TCP Talking to java--- *)
	(* Java calls the PLC and then they take turns going back and forth.
		Every command gets its own index in cmdArray.
		After DONE| the PLC hangs up and READ_CMD takes the commands out again and draws them. *)
	CASE (tcpState) OF
		
		(* Open port 12345 *)
		TCPSTATE_OPEN_SOCKET:
			tcpOpen.enable := TRUE;
			tcpOpen.port := tcpPort;
			tcpOpen.options := tcpOPT_REUSEADDR;
			tcpOpen();

			IF (tcpOpen.status = ERR_OK) THEN
				tcpState := TCPSTATE_WAIT4CONNECTION;
			END_IF

		(* Wait for Java to connect *)
		TCPSTATE_WAIT4CONNECTION:
			tcpServer.enable := TRUE;
			tcpServer.ident := tcpOpen.ident;
			tcpServer();

			IF (tcpServer.status = ERR_OK) THEN
				tcpState := TCPSTATE_WAIT4ROOM;
			END_IF
		
		(* Wait until there is room in cmdArray *)
		TCPSTATE_WAIT4ROOM:
			(* Asks for the next command as long as cmdArray has a free slot. *)
			IF (writeIndex <= cmdArraySize) THEN
				tcpState := TCPSTATE_SEND_READY;
			END_IF
		
		(* Send READY| to Java and then recieve the next command. If sending fails with a real error then PLC hangs up *)
		TCPSTATE_SEND_READY:
			tcpSend.enable := TRUE;
			tcpSend.ident := tcpServer.identclnt;
			tcpSend.pData := ADR(msgReady);
			tcpSend.datalen := INT_TO_UDINT(LEN(msgReady));
			tcpSend();
			IF (tcpSend.status = ERR_OK) THEN
				tcpState := TCPSTATE_RECEIVE;
			ELSIF (tcpSend.status <> ERR_FUB_BUSY) THEN
				tcpState := TCPSTATE_CLOSE;
			END_IF

		(* Collects the text from java in javaMsg until the | arrives.
			Then it is either DONE| or a command. The command then goes into the next free box of cmdArray
			with its | still on the end because READ_CMD requires it. *)
		TCPSTATE_RECEIVE:
			barPosition := FIND(javaMsg, '|');

			IF (barPosition > 0) THEN
				(* If javaMsg is DONE| then the plc hangs up *)
				IF (javaMsg = 'DONE|') THEN
					isAllReceived := TRUE;
					tcpState := TCPSTATE_CLOSE;
				ELSE
				(* If javaMsg is not equal to DONE|, then the PLC stores a command *)
					cmdArray[writeIndex] := LEFT(javaMsg, barPosition);
					writeIndex := writeIndex + 1;
					cmdsReceived := cmdsReceived + 1;
					tcpState := TCPSTATE_WAIT4ROOM;
				END_IF
				javaMsg := '';

			ELSE
			(* If no | yet then we recieve more from Java and add it to the end of javaMsg *)
				freeSpace := 80 - LEN(javaMsg);
				tcpRecv.enable := TRUE;
				tcpRecv.ident := tcpServer.identclnt;
				tcpRecv.pData := ADR(recvWaitforSeq);
				tcpRecv.datamax := INT_TO_UDINT(freeSpace);
				tcpRecv();

				IF (tcpRecv.status = ERR_OK) THEN
					IF (tcpRecv.recvlen = 0) THEN
						tcpState := TCPSTATE_CLOSE; 
					ELSE
						javaMsg := CONCAT(javaMsg, LEFT(recvWaitforSeq, UDINT_TO_INT(tcpRecv.recvlen)));
					END_IF
				ELSIF (tcpRecv.status <> tcpERR_NO_DATA) AND (tcpRecv.status <> ERR_FUB_BUSY) THEN
					tcpState := TCPSTATE_CLOSE;
				END_IF
			END_IF

		TCPSTATE_CLOSE:
			(* Close the connection to Java *)
			tcpCloseClnt.enable := TRUE;
			tcpCloseClnt.ident := tcpServer.identclnt;
			tcpCloseClnt();
			
			(* Close the server so port 12345 is free again *)
			tcpCloseServ.enable := TRUE;
			tcpCloseServ.ident := tcpOpen.ident;
			tcpCloseServ();

			(* Wait until both are done *)
			IF (tcpCloseClnt.status <> ERR_FUB_BUSY) AND (tcpCloseServ.status <> ERR_FUB_BUSY) THEN
				tcpState := TCPSTATE_FINISHED;
			END_IF
	END_CASE
	
	
	
	
END_ACTION


(* tcpExit runs when the program stops. It closes the connection to Java and the port, so port 12345 is free the next time the program starts. *)
ACTION tcpExit:

	tcpCloseClnt.enable := TRUE;
	tcpCloseClnt.ident := tcpServer.identclnt;
	tcpCloseClnt();
	tcpCloseServ.enable := TRUE;
	tcpCloseServ.ident := tcpOpen.ident;
	tcpCloseServ();
	
END_ACTION

