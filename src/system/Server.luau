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
const PlayersService			= game:GetService('Players')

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
--// Pooling
--//===---------------------------------===//

const BUFCAP	: size_t		= 0x100

const RELIABLE	: hash<Player, channel>	= {}
const UNRELIABLE: hash<Player, channel>	= {}

const FBUFFERS	: array<buffer>	= table.create(1, buffer.create(BUFCAP)) :: array<buffer>
local FTOP		: size_t		= 1

const DIRTY		: array<Player>	= {}
local DTOP		: size_t		= 0

const UDIRTY	: array<Player>	= {}
local UDTOP		: size_t		= 0

--//===---------------------------------===//
--// Private
--//===---------------------------------===//

const function ACQBUF(): (buffer, size_t)
	if FTOP > 0 then
		const Buffer: buffer = FBUFFERS[FTOP]
		FTOP -= 1
		return Buffer, buffer.len(Buffer)
	end
	return buffer.create(BUFCAP), BUFCAP
end

const function RELBUF(Buffer: buffer): ()
	FTOP += 1
	FBUFFERS[FTOP] = Buffer
end

const function DELIDX(Table: hash<Player, channel>, Dirty: array<Player>, Top: size_t, Player: Player): size_t
	if const Channel: channel = Table[Player] then
		if Channel[2] ~= 0 then
			Dirty[table.find(Dirty, Player) :: size_t]	= Dirty[Top]
			Top	-= 1
		end
		RELBUF(Channel[1])
		Table[Player]	= nil
	end
	return Top
end

const function REALLOC(Channel: channel, Buffer: buffer, Used: size_t, Length: size_t): buffer
	local Capacity: size_t	= 2 * Channel[3]
	while Capacity < Length do Capacity *= 2 end
	
	const Grown: buffer		= buffer.create(Capacity)
	buffer.copy(Grown, 0, Buffer, 0, Used)
	Channel[1], Channel[3]	= Grown, Capacity
	
	FTOP += 1
	FBUFFERS[FTOP] = Buffer
	
	return Grown
end

const function PRCLISTEN(Address: size_t, Data: auto, Sender: Player): ()
	if const Listener: array<callback> = LISTENERS[Address] then
		for _, Callback: callback in Listener do Callback(Data, Sender) end
	end
end

const function PRCINBUF(Sender: Player, Buffer: buffer): ()
	const Length: size_t	= buffer.len(Buffer)
	local Offset: size_t	= 0
	
	while Offset < Length do
		const Address: size_t	= buffer.readu8(Buffer, Offset)		
		if const Read: read		= READ[Address] then
			task.spawn(PRCLISTEN, Address, Read(Buffer, Offset + 1), Sender)
		end
		Offset	+= OFFSET[Address] + 1
	end
end

const function PLAYERADDED(Player: Player): ()
	const RELBUF: buffer,
		RELLEN: size_t		= ACQBUF()
	RELIABLE[Player]	= { RELBUF, 0, RELLEN }
	const UNRELBUF: buffer,
		UNRELLEN: size_t	= ACQBUF()
	UNRELIABLE[Player]	= { UNRELBUF, 0, UNRELLEN }
end

--//===---------------------------------===//
--// Handling
--//===---------------------------------===//

for _, Player: Player in PlayersService:GetPlayers() do
	task.spawn(PLAYERADDED, Player)
end

PlayersService.PlayerAdded:Connect(PLAYERADDED)

PlayersService.PlayerRemoving:Connect(function(Player: Player): ()
	DTOP, UDTOP	= DELIDX(RELIABLE, DIRTY, DTOP, Player), DELIDX(UNRELIABLE, UDIRTY, UDTOP, Player)
end)

--//===---------------------------------===//
--// Flush
--//===---------------------------------===//

Reliable.OnServerEvent:Connect(PRCINBUF)
Unreliable.OnServerEvent:Connect(PRCINBUF)

RunService.Heartbeat:Connect(function(): ()	
	for i: size_t = 1, DTOP do
		const Player: Player	= DIRTY[i]
		const Channel: channel	= RELIABLE[Player]
		const Length: size_t	= Channel[2]
		const Limited: buffer	= buffer.create(Length)
		
		buffer.copy(Limited, 0, Channel[1], 0, Length)
		
		Reliable:FireClient(Player, Limited)
		
		Channel[2]	= 0
	end
	
	for i: size_t = 1, UDTOP do
		const Player: Player	= UDIRTY[i]
		const Channel: channel	= UNRELIABLE[Player]
		const Length: size_t	= Channel[2]
		const Limited: buffer	= buffer.create(Length)
		
		buffer.copy(Limited, 0, Channel[1], 0, Length)
		
		Unreliable:FireClient(Player, Limited)
		
		Channel[2]	= 0
	end
	
	DTOP, UDTOP		= 0, 0
end)

--//===---------------------------------===//
--// Aliases
--//===---------------------------------===//

type reliable	= RemoteEvent
type unreliable	= UnreliableRemoteEvent

type auto		= any
type size_t		= number

type ids		= hash<string, size_t>

type channel	= array<auto>
type callback	= ( auto, Player ) -> ()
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
		if const Packet: packet = PACKETS[Address] then return Packet end
		
		local Count: size_t		= 0
		
		const Size: size_t		= OFFSET[Address]
		const Frame: size_t		= 1 + Size
		
		const Write: write		= WRITE[Address]
		const Read: read		= READ[Address]
				
		const Listener: array<callback>	= {}
		LISTENERS[Address]		= Listener
		
		const PacketObject		= {
			SendReliable		= function(Data: auto, Player: Player): ()
				if const Channel: channel	= RELIABLE[Player] then
					local Buffer: buffer	= Channel[1]
					const Offset: size_t	= Channel[2]
					const Length: size_t	= Offset + Frame
					
					if Length > Channel[3] then
						Buffer	= REALLOC(Channel, Buffer, Offset, Length)
					end
					
					buffer.writeu8(Buffer, Offset, Address)
					Write(Buffer, Offset + 1, Data)
					
					if Offset == 0 then
						const Top: size_t	= DTOP + 1
						DTOP, DIRTY[Top]	= Top, Player
					end
					
					Channel[2]	= Length
				end
			end,
			SendUnreliable	= function(Data: auto, Player: Player): ()
				if const Channel: channel	= UNRELIABLE[Player] then
					local Buffer: buffer	= Channel[1]
					const Offset: size_t	= Channel[2]
					const Length: size_t	= Offset + Frame
					
					if Length > Channel[3] then
						Buffer	= REALLOC(Channel, Buffer, Offset, Length)
					end
					
					buffer.writeu8(Buffer, Offset, Address)
					Write(Buffer, Offset + 1, Data)
					
					if Offset == 0 then
						const Top: size_t	= UDTOP + 1
						UDTOP, UDIRTY[Top]	= Top, Player
					end
					
					Channel[2]	= Length
				end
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
