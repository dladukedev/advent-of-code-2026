local utils = require("utils")

local function parseInput(data)
	local directions = {}

	for _, line in ipairs(data) do
		if string.find(line, "is at") then
			local id, x, y = string.match(line, "(%a*) is at (%d+),(%d+)")
			directions[id] = {
				id = id,
				type = "FIXED",
				x = tonumber(x),
				y = tonumber(y),
			}
		elseif string.find(line, "is between") then
			local id, startId, endId = string.match(line, "(%a*) is between (%a+) and (%a+)")
			directions[id] = {
				id = id,
				type = "BETWEEN",
				startId = startId,
				endId = endId,
			}
		elseif string.find(line, "from") then
			local id, offsetX, offsetY, targetId = string.match(line, "(%a*) is %+?(-?%d+),%+?(-?%d+) from (%a+)")
			directions[id] = {
				id = id,
				type = "OFFSET",
				offsetX = tonumber(offsetX),
				offsetY = tonumber(offsetY),
				targetId = targetId,
			}
		end
	end

	return directions
end

local function find(id, directions)
	if directions[id].type == "OFFSET" then
		local offsetDirection = find(directions[id].targetId, directions)

		directions[id] = {
			type = "FIXED",
			id = id,
			x = offsetDirection.x + directions[id].offsetX,
			y = offsetDirection.y + directions[id].offsetY,
		}
	elseif directions[id].type == "BETWEEN" then
		local startPoint = find(directions[id].startId, directions)
		local endPoint = find(directions[id].endId, directions)

		directions[id] = {
			type = "FIXED",
			id = id,
			x = math.ceil((startPoint.x + endPoint.x) / 2),
			y = math.ceil((startPoint.y + endPoint.y) / 2),
		}
	end

	return directions[id]
end

-- CHAT GPT START
local function buildConstraints(data)
	local locations = {}
	local constraints = {}

	-- Return the variable names for a location.
	-- Repeated references always use the same variables.
	local function point(id)
		if not locations[id] then
			locations[id] = {
				x = "x_" .. id,
				y = "y_" .. id,
			}
		end

		return locations[id]
	end

	local function add(expression)
		table.insert(constraints, "(assert " .. expression .. ")")
	end

	local function absolute(id, x, y)
		local p = point(id)

		add("(= " .. p.x .. " " .. x .. ")")
		add("(= " .. p.y .. " " .. y .. ")")
	end

	local function offset(id, dx, dy, targetId)
		local p = point(id)
		local target = point(targetId)

		add("(= " .. p.x .. " (+ " .. target.x .. " " .. dx .. "))")
		add("(= " .. p.y .. " (+ " .. target.y .. " " .. dy .. "))")
	end

	local function between(id, startId, endId)
		local p = point(id)
		local start = point(startId)
		local finish = point(endId)

		add("(= (* 2 " .. p.x .. ") (+ " .. start.x .. " " .. finish.x .. "))")
		add("(= (* 2 " .. p.y .. ") (+ " .. start.y .. " " .. finish.y .. "))")
	end

	-- Parse every instruction, preserving duplicate definitions.
	for _, line in ipairs(data) do
		local id, x, y = string.match(line, "(%a+) is at (-?%d+),(-?%d+)")

		if id then
			absolute(id, x, y)
		else
			local name, startId, endId = string.match(line, "(%a+) is between (%a+) and (%a+)")

			if name then
				between(name, startId, endId)
			else
				local name, dx, dy, targetId = string.match(line, "(%a+) is %+?(-?%d+),%+?(-?%d+) from (%a+)")

				if name then
					offset(name, dx, dy, targetId)
				end
			end
		end
	end

	return locations, constraints
end

local function z3solve(data)
	local locations, constraints = buildConstraints(data)

	local file = assert(io.open("constraints.smt2", "w"))

	-- All coordinates are integer variables.
	file:write("(set-logic QF_LIA)\n")

	-- Declare every coordinate.
	for _, p in pairs(locations) do
		file:write("(declare-const " .. p.x .. " Int)\n")
		file:write("(declare-const " .. p.y .. " Int)\n")
	end

	-- Add all constraints.
	for _, constraint in ipairs(constraints) do
		file:write(constraint .. "\n")
	end

	-- We want to find X.
	local target = locations["X"]
	assert(target, "X was not found in the input")

	file:write("(check-sat)\n")
	file:write("(get-value (" .. target.x .. " " .. target.y .. "))\n")

	file:close()

	-- Run Z3.
	os.execute("z3 constraints.smt2 > result.txt")

	local result = assert(io.open("result.txt", "r"))
	local output = result:read("*a")
	result:close()

	local status = output:match("^(%S+)")

	assert(status == "sat", "Z3 failed: " .. output)

	local x = output:match("x_X%s+(-?%d+)")
	local y = output:match("y_X%s+(-?%d+)")

	assert(x and y, "Could not read coordinates: " .. output)
	os.remove("constraints.smt2")
	os.remove("result.txt")

	return x .. "," .. y
end
-- CHAT GPT END

local function part1(data)
	local directions = parseInput(data)

	local direction = find("SHOVEL", directions)
	return direction.x .. "," .. direction.y
end

local function part2(data)
	return z3solve(data)
end

local function test()
	local input = {
		"A is at 10606,13707",
		"B is +17,-161 from A",
		"C is -91,+60 from D",
		"E is at 10379,13888",
		"G is +0,-0 from H",
		"SHOVEL is between F and C",
		"F is at 9960,13817",
		"D is between E and B",
	}

	utils.test(7, 1, part1(input), "10185,13797")
end

local function main()
	local data = utils.readFileLines("dec07")

	utils.run(7, 1, part1, data)
	utils.run(7, 2, part2, data)
end

test()
main()
