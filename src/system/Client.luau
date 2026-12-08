--!strict
--!optimize 2
--!native

-- || Yuri || --

--//===---------------------------------===//
--// Instances
--//===---------------------------------===//

const ModuleScript				= script.Parent.Parent

const Reliable	: reliable		= ModuleScript.Reliable
const Unreliable: unreliable	= ModuleScript.Unreliable

--//===---------------------------------===//
--// Services
--//===---------------------------------===//

const RunService				= game:GetService('RunService')

--//===---------------------------------===//
--// Structure of Arrays
--//===---------------------------------===//

const WRITE		: array<write>	= require('../Packet/Write')
const READ		: array<read>	= require('../Packet/Read')
const OFFSET	: array<size_t>	= require('../Packet/Offset')
const NAMES		: ids			= require('../Packet/Names') :: ids

--//===---------------------------------===//
--// Tables
--//===---------------------------------===//

const PACKETS	: array<packet>				= {}
const LISTENERS	: array<array<callback>>	= {}

--//===---------------------------------===//
--// Buffers
--//===---------------------------------===//

const BUFCAP	: size_t	= 0x100

local RELBUF	: buffer,
	RELOFF		: size_t,
	RELCAP		: size_t	= buffer.create(BUFCAP), 0, BUFCAP
local UNRELBUF	: buffer,
	UNRELOFF	: size_t,
	UNRELCAP	: size_t	= buffer.create(BUFCAP), 0, BUFCAP

--//===---------------------------------===//
--// Private
--//===---------------------------------===//

const function REALLOC(Buffer: buffer, Used: size_t, Capacity: size_t): buffer
	const Grown: buffer	= buffer.create(Capacity)
	buffer.copy(Grown, 0, Buffer, 0, Used)
	return Grown
end

const function PRCLISTEN(Address: size_t, Data: auto): ()
	if const Listener: array<callback> = LISTENERS[Address] then
		for _, Callback: callback in Listener do Callback(Data) end
	end
end

const function PRCINBUF(Buffer: buffer): ()
	const Length: size_t	= buffer.len(Buffer)
	local Offset: size_t	= 0
	while Offset < Length do
		const Address: size_t	= buffer.readu8(Buffer, Offset)
		if const Read: read		= READ[Address] then
			task.spawn(PRCLISTEN, Address, Read(Buffer, Offset + 1))
		end
		Offset	+= OFFSET[Address] + 1
	end
end

--//===---------------------------------===//
--// Flush
--//===---------------------------------===//

Reliable.OnClientEvent:Connect(PRCINBUF)
Unreliable.OnClientEvent:Connect(PRCINBUF)

RunService.Heartbeat:Connect(function(): ()
	const RLength: size_t		= RELOFF
	
	if RLength ~= 0 then
		const Limited: buffer	= buffer.create(RLength)
		buffer.copy(Limited, 0, RELBUF, 0, RLength)
		Reliable:FireServer(Limited)
		RELOFF	= 0
	end
	
	const ULength: size_t	= UNRELOFF
	
	if ULength ~= 0 then
		const Limited: buffer	= buffer.create(ULength)
		buffer.copy(Limited, 0, UNRELBUF, 0, ULength)
		Unreliable:FireServer(Limited)
		UNRELOFF	= 0
	end
end)

--//===---------------------------------===//
--// Aliases
--//===---------------------------------===//

type reliable	= RemoteEvent
type unreliable	= UnreliableRemoteEvent

type auto		= any
type size_t		= number

type ids		= hash<string, size_t>

type callback	= ( auto )	-> ()
type write		= ( buffer, size_t, auto ) 	-> ()
type read		= ( buffer, size_t ) -> auto

type packet		= {
	SendReliable	: callback,
	SendUnreliable	: callback,
	Listen			: ( callback ) -> (),
	Encode			: write,
	Decode			: read,
	Size			: size_t,
}

type array<T=size_t>			= { T }
type hash<K=string, V=size_t>	= { [K]: V }

--//===---------------------------------===//
--// Return
--//===---------------------------------===//

return function(Name: string): packet
	if const Address: size_t	= NAMES[Name] then
		if const Packet: packet = PACKETS[Address] then
			return Packet
		end
		
		local Count: size_t		= 0
		
		const Size: size_t		= OFFSET[Address]
		const Frame: size_t		= 1 + Size
		const Write: write		= WRITE[Address]
		const Read: read		= READ[Address]
				
		const Listener: array<callback>	= {}
		LISTENERS[Address]				= Listener
		
		const PacketObject		= {
			SendReliable		= function(Data: auto): ()
				const Offset: size_t	= RELOFF
				const Length: size_t	= Offset + Frame
				
				if Length > RELCAP then
					RELCAP	*= 2
					while RELCAP < Length do RELCAP *= 2 end
					RELBUF	= REALLOC(RELBUF, Offset, RELCAP)
				end
				
				const Buffer: buffer	= RELBUF
				buffer.writeu8(Buffer, Offset, Address)
				
				Write(Buffer, Offset + 1, Data)
				
				RELOFF	= Length
			end,
			SendUnreliable	= function(Data: auto): ()
				const Offset: size_t	= UNRELOFF
				const Length: size_t	= Offset + Frame
				
				if Length > UNRELCAP then
					UNRELCAP	*= 2
					while RELCAP < Length do RELCAP *= 2 end
					UNRELBUF	= REALLOC(UNRELBUF, Offset, UNRELCAP)
				end
				
				const Buffer: buffer	= UNRELBUF
				buffer.writeu8(Buffer, Offset, Address)
				
				Write(Buffer, Offset + 1, Data)
				
				UNRELOFF	= Length
			end,
			Listen			= function(Callback: callback): ()
				Count += 1
				Listener[Count]	= Callback
			end,
			Encode			= Write,
			Decode			= Read,
			Size			= Size,
		}
		
		PACKETS[Address]	= PacketObject
		return PacketObject
	end
	error('Unknown quantum packet name: ' .. Name, 0)
end
