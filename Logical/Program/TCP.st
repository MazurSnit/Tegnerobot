
ACTION tcpInitial:

	(* --- TCP connection to Java  --- *)
	tcpState := TCPSTATE_OPEN_SOCKET;
	isAllReceived := FALSE;
	writeIndex := 1;
	javaMsg := '';
	cmdsReceived := 0;
	
	
END_ACTION
	


ACTION runTcpServer: 

	
	(* ---TCP Talking to java--- *)
	(* Java calls the PLC and then they take turns going back and fourth.
		Every command gets its own box in cmdArray, the first one in cmdArray[1], the next in cmdArray[2] and so on.
		READ_CMD takes them out again and draws them, while new commands keep coming in. And then after DONE| it hangs up. *)
	CASE (tcpState) OF

		TCPSTATE_OPEN_SOCKET:
			tcpOpen.enable := TRUE;
			tcpOpen.port := tcpPort;
			tcpOpen.options := tcpOPT_REUSEADDR;
			tcpOpen();

			IF (tcpOpen.status = ERR_OK) THEN
				tcpState := TCPSTATE_WAIT4CONNECTION;
			END_IF

		TCPSTATE_WAIT4CONNECTION:
			tcpServer.enable := TRUE;
			tcpServer.ident := tcpOpen.ident;
			tcpServer();

			IF (tcpServer.status = ERR_OK) THEN
				tcpState := TCPSTATE_WAIT4ROOM;
			END_IF

		TCPSTATE_WAIT4ROOM:
			(* Asks for the next command as long as cmdArray still has a free slot. *)
			IF (writeIndex <= cmdArraySize) THEN
				tcpState := TCPSTATE_SEND_READY;
			END_IF

		TCPSTATE_SEND_READY:
			(*Tells java to send the next command*)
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

		TCPSTATE_RECEIVE:
			(* Collects the text from java in javaMsg until the | arrives.
				Then it is either DONE| or a command. The command then goes into the next free box of cmdArray
				with its | still on the end because READ_CMD requires it. *)
			barPosition := FIND(javaMsg, '|');

			IF (barPosition > 0) THEN
				IF (javaMsg = 'DONE|') THEN
					isAllReceived := TRUE;
					tcpState := TCPSTATE_CLOSE;
				ELSE
					cmdArray[writeIndex] := LEFT(javaMsg, barPosition);
					writeIndex := writeIndex + 1;
					cmdsReceived := cmdsReceived + 1;
					tcpState := TCPSTATE_WAIT4ROOM;
				END_IF
				javaMsg := '';

			ELSE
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
			(* Close the CLIENT (connection to Java) *)
			tcpCloseClnt.enable := TRUE;
			tcpCloseClnt.ident := tcpServer.identclnt;
			tcpCloseClnt();

			(* Close the SEVER (port is released) *)
			tcpCloseServ.enable := TRUE;
			tcpCloseServ.ident := tcpOpen.ident;
			tcpCloseServ();

			(* Wait until both are done *)
			IF (tcpCloseClnt.status <> ERR_FUB_BUSY) AND (tcpCloseServ.status <> ERR_FUB_BUSY) THEN
				tcpState := TCPSTATE_FINISHED;
			END_IF
	END_CASE
	
	
	
	
END_ACTION


ACTION tcpExit:

	tcpCloseClnt.enable := TRUE;
	tcpCloseClnt.ident := tcpServer.identclnt;
	tcpCloseClnt();
	tcpCloseServ.enable := TRUE;
	tcpCloseServ.ident := tcpOpen.ident;
	tcpCloseServ();
	
END_ACTION

