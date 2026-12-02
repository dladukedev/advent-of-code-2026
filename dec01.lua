local utils = require("utils")

local function getTopItems(data, sort)
	local result = {}

	for _, item in ipairs(data) do
		local curr = result[item] or 0
		result[item] = curr + 1
	end

	local values = {}
	for key, value in pairs(result) do
		table.insert(values, { key = key, value = value })
	end

	table.sort(values, sort)

	return values[1].key * values[2].key * values[3].key
end

local function part1(data)
	local function sortDescending(a, b)
		return a.value > b.value
	end

	return getTopItems(data, sortDescending)
end

local function part2(data)
	local function sortAscending(a, b)
		return a.value < b.value
	end

	return getTopItems(data, sortAscending)
end

local function test()
	local testData = {
		57,
		57,
		55,
		57,
		76,
		78,
		57,
		45,
		43,
		78,
		43,
		76,
		43,
		78,
		57,
		45,
		57,
		76,
		43,
		43,
		76,
	}

	utils.test("Day 1 Part 1", part1(testData), 186276)
	utils.test("Day 1 Part 2", part2(testData), 193050)
end

local function main()
	local data = utils.readFileNumbers("dec01")

	print("Day 1 Part 1 " .. part1(data))
	print("Day 1 Part 2 " .. part2(data))
end

test()
main()
