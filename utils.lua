local M = {}

function M.printTable(t, indent)
	indent = indent or ""
	for k, v in pairs(t) do
		if type(v) == "table" then
			print(indent .. tostring(k) .. ": {")
			M.printTable(v, indent .. "  ")
			print(indent .. "}")
		else
			print(indent .. tostring(k) .. ": " .. tostring(v))
		end
	end
end

function M.readFile(fileName)
	local filePath = "inputs/" .. fileName .. ".txt"
	local file, err = io.open(filePath, "r")

	if not file then
		print("Error opening file: " .. tostring(err))
	else
		local content = file:read("*all")
		file:close()
		return content
	end
end

function M.readFileLines(fileName)
	local content = M.readFile(fileName)

	local lines = {}
	for line in content:gmatch("[^\r\n]*") do
		table.insert(lines, line)
	end

	return lines
end

function M.readFileNumbers(fileName)
	local content = M.readFile(fileName)

	local lines = {}
	for line in content:gmatch("[^\r\n]+") do
		table.insert(lines, tonumber(line))
	end

	return lines
end

function M.test(day, part, actual, expected)
	local name = string.format("Day %d Part %d", day, part)

	if actual ~= expected then
		print(name .. " FAIL: Actual " .. tostring(actual) .. " not equal Expected " .. expected)
	else
		print(name .. " PASS!")
	end
end

function M.run(day, part, func, data)
	local startTime = os.clock()

	local result = func(data)
	local elapsedTime = (os.clock() - startTime) * 1000
	print(string.format("Day %d Part %d %s in %.2fms", day, part, tostring(result), elapsedTime))
end

function M.charAt(str, index)
	return string.sub(str, index, index)
end

function M.pad(str, len, fill)
	return str .. string.rep(fill, len - #str)
end

function M.chunk(str, size)
	local result = {}
	local start = 1
	while start < #str do
		table.insert(result, string.sub(str, start, start + size - 1))
		start = start + size
	end

	if start <= #str then
		table.insert(result, string.sub(str, start, #str))
	end

	return result
end

function M.shallowCopy(tbl)
	local copy = {}
	for k, v in pairs(tbl) do
		copy[k] = v
	end
	return copy
end

function M.replaceAt(str, char, index)
	return string.sub(str, 1, index - 1) .. char .. string.sub(str, index + 1)
end

return M
