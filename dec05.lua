local utils = require("utils")

local function parseButtons(data)
	local buttons = {}

	for buttonMatch in string.gmatch(data, "%[(.-)]") do
		local button = {}
		button.key = "[" .. buttonMatch .. "]"

		if string.match(buttonMatch, "%*%d") then
			button.type = "MULT"
			button.val = tonumber(string.match(buttonMatch, "%d"))
		elseif string.match(buttonMatch, "/%d") then
			button.type = "DIVD"
			button.val = tonumber(string.match(buttonMatch, "%d"))
		elseif string.match(buttonMatch, "%d->%d") then
			local digitIterator = string.gmatch(buttonMatch, "%d")
			button.type = "REPL"
			button.from = tonumber(digitIterator())
			button.to = tonumber(digitIterator())
		elseif string.match(buttonMatch, "oct") then
			button.type = "OCTA"
		elseif string.match(buttonMatch, "bksp") then
			button.type = "BKSP"
		else
			button.type = "VALU"
			button.val = tonumber(string.match(buttonMatch, "%d"))
		end

		table.insert(buttons, button)
	end

	return buttons
end

local function compute(value, key)
	local newValue = tostring(value)

	if key.type == "VALU" then
		if newValue == "0" then
			newValue = tostring(key.val)
		else
			newValue = newValue .. tostring(key.val)
		end
	elseif key.type == "MULT" then
		newValue = tostring(tonumber(newValue) * key.val)
	elseif key.type == "DIVD" then
		newValue = tostring(math.floor(tonumber(newValue) / key.val))
	elseif key.type == "REPL" then
		newValue = string.gsub(newValue, tostring(key.from), tostring(key.to))
	elseif key.type == "OCTA" then
		newValue = string.format("%o", tonumber(newValue))
	elseif key.type == "BKSP" then
		newValue = string.sub(newValue, 0, #newValue - 1)

		if #newValue == 0 then
			newValue = "0"
		end
	end

	if #newValue <= 4 then
		value = newValue
	end

	return tonumber(value)
end

local function search(buttons, value, values)
	local newValues = {}

	for _, button in ipairs(buttons) do
		local compValue = compute(value, button)

		if not values[compValue] then
			values[compValue] = compValue
			newValues[compValue] = compValue
		end
	end

	for _, newValue in pairs(newValues) do
		search(buttons, newValue, values)
	end

	return
end

local function part1(data)
	local buttons = parseButtons(data)

	local result = {}

	for _, button in ipairs(buttons) do
		local value1 = compute(0, button)
		result[value1] = value1

		for _, button2 in ipairs(buttons) do
			local value2 = compute(value1, button2)
			result[value2] = value2

			for _, button3 in ipairs(buttons) do
				local value3 = compute(value2, button3)
				result[value3] = value3
			end
		end
	end

	local total = 0
	for _, value in pairs(result) do
		total = total + value
	end

	return total
end

local function part2(data)
	local values = {}
	local buttons = parseButtons(data)

	local result = {}
	search(buttons, 0, values)

	local total = 0
	for _, value in pairs(values) do
		total = total + value
	end

	return total
end

local function test()
	utils.test(5, 1, part1("[9] [*9] [/2] [1->9] [oct] [bksp]"), 4268)
	utils.test(5, 2, part2("[9] [*9] [/2] [1->9] [oct] [bksp]"), 35332647)
end

local function main()
	local data = utils.readFile("dec05")

	utils.run(5, 1, part1, data)
	utils.run(5, 2, part2, data)
end

test()
main()
