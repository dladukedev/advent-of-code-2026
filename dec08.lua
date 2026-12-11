local utils = require("utils")

local function parseInput(data)
	local seed, startStr, lenStr = string.match(data, "Seed: (.*)\nPassword start: (%d*)\nPassword length: (%d*)")
	local start = tonumber(startStr)
	local len = tonumber(lenStr)

	return seed, start, len
end

local function find(seed, start, len)
	local startPos = start
	local result = ""

	while #result < len do
		startPos = start + #result

		while true do
			local targetStep = math.ceil((math.sqrt(1 + 8 * (startPos - #seed)) - 1) / 2)

			local stepLen = #seed + targetStep * (targetStep - 1) / 2

			startPos = 2 * targetStep - (startPos - stepLen)

			if startPos <= #seed then
				result = result .. utils.charAt(seed, startPos)
				break
			end
		end
	end

	return result
end

local function part1(data)
	local seed, start, len = parseInput(data)

	return find(seed, start, len)
end

local function part2(data)
	local seed, start, len = parseInput(data)
	start = start + 100000000000000

	return find(seed, start, len)
end

local function test()
	local input = [[Seed: abcde
Password start: 60
Password length: 8]]

	utils.test(8, 1, part1(input), "dceacbed")
	utils.test(8, 2, part2(input), "edebcaac")
end

local function main()
	local data = utils.readFile("dec08")

	utils.run(8, 1, part1, data)
	utils.run(8, 2, part2, data)
end

test()
main()
