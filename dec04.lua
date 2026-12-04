local utils = require("utils")

local function chunkMatch(barcode, size)
	local chunks = utils.chunk(barcode, size)
	chunks[#chunks] = utils.pad(chunks[#chunks], size, "?")

	local match = true
	for charIndex = 1, size, 1 do
		local importantChar = nil

		for _, item in ipairs(chunks) do
			local char = utils.charAt(item, charIndex)

			if char ~= "?" then
				if importantChar and char ~= importantChar then
					return false
				else
					importantChar = char
				end
			end
		end
	end

	return true
end

local function minCharMatch(str)
	for len = 1, #str, 1 do
		if chunkMatch(str, len) then
			return len
		end
	end

	return nil
end

local function part1(data)
	local result = 0
	for _, barcode in ipairs(data) do
		result = result + minCharMatch(barcode)
	end

	return result
end

local function part2(data)
	local barcode = table.concat(data, "")

	return minCharMatch(barcode)
end

local function test()
	local input = {
		"rgbrgbrgbr",
		"?rv",
		"o??v???y",
		"??bg?v??",
		"??b?????",
		"???",
	}

	utils.test("Day 4 Part 1", part1(input), 16)

	local input2 = {
		"rro??",
		"?g",
		"?g???",
		"??r?????",
		"??g?",
		"??",
		"yy?v?o",
		"???v",
		"b?g??",
		"?y??v?or",
		"????r?o",
		"??",
		"?????",
		"?r??v?r",
	}

	utils.test("Day 4 Part 2", part2(input2), 16)
end

local function main()
	local data = utils.readFileLines("dec04")

	utils.run(4, 1, part1, data)
	utils.run(4, 2, part2, data)
end

test()
main()
