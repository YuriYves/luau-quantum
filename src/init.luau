--!strict
--!optimize 2
--!native

-- || Yuri || --

--//===---------------------------------===//
--// Types
--//===---------------------------------===//

type packet<T=Player>	= (Name: string) -> {
	SendReliable		: ( Data: any, Player: T ) 	-> (),
	SendUnreliable		: ( Data: any, Player: T ) 	-> (),
	Listen				: ( (...any)->(any) ) 		-> (),
	Encode				: ( buffer, number, any ) 	-> (),
	Decode				: ( buffer, number ) 		-> any,
	Size				: number,
}

--//===---------------------------------===//
--// Services
--//===---------------------------------===//

const RunService		= game:GetService('RunService')

--//===---------------------------------===//
--// Interface
--//===---------------------------------===//

if RunService:IsServer() then
	return require('@self/System/Server')	:: packet
end

return require('@self/System/Client')		:: packet<any>
