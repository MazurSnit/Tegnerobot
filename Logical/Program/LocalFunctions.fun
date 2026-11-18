
{REDUND_OK} FUNCTION_BLOCK DrawnPixelCounter (* *) (*$GROUP=User,$CAT=User,$GROUPICON=User.png,$CATICON=User.png*)
	VAR_INPUT
		posX : INT;
		targetPosX : INT;
		posY : INT;
		targetPosY : INT;
		reset : BOOL;
		pixelLimit : INT;
	END_VAR
	VAR_OUTPUT
		pixelLimitReached : BOOL;
	END_VAR
	VAR
		pixelCount : INT;
	END_VAR
END_FUNCTION_BLOCK
