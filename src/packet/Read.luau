--!strict
--!optimize 2
--!native

--//===---------------------------------===//
--// Functions
--//===---------------------------------===//

const function SCHEMA_READ(Buffer: buffer, Offset: number): { x: number, y: number }
	return {
		x = buffer.readu32(Buffer, Offset),
		y = buffer.readu32(Buffer, Offset + 4)
	}
end

--//===---------------------------------===//
--// Return
--//===---------------------------------===//

return table.freeze({ SCHEMA_READ })
