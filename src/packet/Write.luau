--!strict
--!optimize 2
--!native

--//===---------------------------------===//
--// Functions
--//===---------------------------------===//

const function SCHEMA_WRITE(Buffer: buffer, Offset: number, Data: { x: number, y: number }): ()
	buffer.writeu32(Buffer, Offset, Data.x)
	buffer.writeu32(Buffer, Offset + 4, Data.y)
end

--//===---------------------------------===//
--// Return
--//===---------------------------------===//

return table.freeze({ SCHEMA_WRITE })
