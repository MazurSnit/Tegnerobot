
	(*   TCP Steps: 
					Open server --> Wait for client to connect --> Receive msg --> Send same msg back --> Wait for new msg/Close if client disconnects   *)


ACTION RunTcpServer: 
	

	CASE (tcpState) OF
		TCPSTATE_OPEN_SOCKET:
			tcpOpen.enable :=TRUE;
			tcpOpen.port := 12345;
			tcpOpen.options := tcpOPT_REUSEADDR;
			tcpOpen();
			IF (tcpOpen.status = ERR_OK) THEN
				tcpState := TCPSTATE_WAIT4CONNECTION;	
			END_IF  
		TCPSTATE_WAIT4CONNECTION:
			tcpServer.enable :=TRUE;
			tcpServer.ident :=tcpOpen.ident;
			tcpServer();
			IF (tcpServer.status = ERR_OK) THEN
				tcpState := TCPSTATE_RECEIVE;
			END_IF
		TCPSTATE_RECEIVE:
			tcpRecv.enable :=TRUE;
			tcpRecv.ident := tcpServer.identclnt;
			tcpRecv.pData := ADR(msgRecv);
			tcpRecv.datamax := SIZEOF(msgRecv);
			tcpRecv();
			IF (tcpRecv.status = ERR_OK) THEN 
				IF (tcpRecv.recvlen = 0) THEN
					tcpState := TCPSTATE_CLOSE;
				ELSE
					tcpState := TCPSTATE_SEND;
					msgSend := LEFT(msgRecv,UDINT_TO_INT(tcpRecv.recvlen));
				END_IF
			END_IF
		TCPSTATE_SEND:
			tcpSend.enable := TRUE;
			tcpSend.ident := tcpServer.identclnt;
			tcpSend.pData := ADR(msgSend);
			tcpSend.datalen := brsstrlen(ADR(msgSend));
			tcpSend();
			IF (tcpSend.status = ERR_OK) THEN
				tcpState := TCPSTATE_RECEIVE;
				
			END_IF
			 
		TCPSTATE_CLOSE:
			tcpCloseClnt.enable := TRUE;
			tcpCloseClnt.ident := tcpServer.identclnt;
			tcpCloseClnt();
			IF (tcpCloseClnt.status = ERR_OK) THEN
				tcpState := TCPSTATE_WAIT4CONNECTION;
			END_IF
		

	END_CASE
	
END_ACTION

