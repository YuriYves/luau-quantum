--!strict
--!optimize 2
--!native

-- || Yuri || --

--//===---------------------------------===//
--// Types
--//===---------------------------------===//

type packet			= (Name: string) -> {
	SendReliable	: ( Data: any, Player: any ) -> (),
	SendUnreliable	: ( Data: any, Player: any ) -> (),
	Listen			: ( (...any)->(any) ) -> (),
	Encode			: ( buffer, number, any ) -> (),
	Decode			: ( buffer, number ) -> any,
	Size			: number,
}

--//===---------------------------------===//
--// Services
--//===---------------------------------===//

const RunService		= game:GetService('RunService')

--//===---------------------------------===//
--// Interface
--//===---------------------------------===//

if RunService:IsServer() then return require('@self/System/Server') :: packet end

return require('@self/System/Client') :: packet
