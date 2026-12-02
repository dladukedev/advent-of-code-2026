local utils = require("utils")

local function part1(data)
	data = "r" .. data
	local result = 0
	local search = "roygbvroygbv"

	for i = 2, #data, 1 do
		local first = utils.charAt(data, i - 1)
		local last = utils.charAt(data, i)

		local matchStart, matchEnd = string.find(search, first .. ".-" .. last)
		result = result + (matchEnd - matchStart)
	end

	return result
end

local function part2(data)
	local opts = { r = 0, o = 0, y = 0, g = 0, b = 0, v = 0 }
	for i = 1, #data, 1 do
		local opt = utils.charAt(data, i)
		opts[opt] = opts[opt] + 1
	end

	opts.hasOptions = function()
		local remaining = opts.r + opts.o + opts.y + opts.g + opts.b + opts.v
		return remaining ~= 0
	end

	local last = "r"
	local search = "roygbvroygbv"
	local result = 0
	while opts.hasOptions() do
		local startIndex, endIndex = string.find(search, last .. ".+" .. last)

		for i = endIndex, startIndex, -1 do
			local opt = utils.charAt(search, i)

			if opts[opt] ~= 0 then
				result = result + (i - startIndex)
				opts[opt] = opts[opt] - 1
				last = opt
				break
			end
		end
	end

	return result
end

local function test()
	utils.test("Day 2 Part 1", part1("obbvb"), 16)
	utils.test("Day 2 Part 2", part2("rybryb"), 32)
end

local function main()
	local data = utils.readFile("dec02")

	print("Day 2 Part 1 " .. part1(data))
	print("Day 2 Part 2 " .. part2(data))
end

test()
main()
