local utils = require("utils")

local function printBoard(rows)
	for row = 1, #rows do
		print(rows[row])
	end
end

local function getValidInputs(rows, row, col)
	local north = (row - 1 > 0 and utils.charAt(rows[row - 1], col)) or "#"
	local west = (col - 1 > 0 and utils.charAt(rows[row], col - 1)) or "#"
	local south = (row + 1 <= #rows and utils.charAt(rows[row + 1], col)) or "#"
	local east = (col + 1 <= #rows[row] and utils.charAt(rows[row], col + 1)) or "#"

	local rules = {
		up = nil,
		down = nil,
		left = nil,
		right = nil,
	}

	if north == "#" or north == "-" or north == "J" or north == "L" then
		rules.up = "blocked"
	elseif north == "F" or north == "|" or north == "7" then
		rules.up = "required"
	else
		rules.up = "allowed"
	end

	if south == "#" or south == "-" or south == "7" or south == "F" then
		rules.down = "blocked"
	elseif south == "J" or south == "|" or south == "L" then
		rules.down = "required"
	else
		rules.down = "allowed"
	end

	if east == "#" or east == "|" or east == "L" or east == "F" then
		rules.right = "blocked"
	elseif east == "J" or east == "-" or east == "7" then
		rules.right = "required"
	else
		rules.right = "allowed"
	end

	if west == "#" or west == "|" or west == "7" or west == "J" then
		rules.left = "blocked"
	elseif west == "L" or west == "-" or west == "F" then
		rules.left = "required"
	else
		rules.left = "allowed"
	end

	if
		(rules.up == "required" and rules.down == "required" and rules.left ~= "required" and rules.right ~= "required")
		or (rules.right == "blocked" and rules.left == "blocked")
			and (rules.up ~= "blocked" and rules.down ~= "blocked")
	then
		return { "|" }
	end

	if
		(rules.right == "required" and rules.left == "required" and rules.up ~= "required" and rules.down ~= "required")
		or (rules.up == "blocked" and rules.down == "blocked")
			and (rules.right ~= "blocked" and rules.left ~= "blocked")
	then
		return { "-" }
	end

	if
		(rules.right == "required" and rules.down == "required" and rules.up ~= "required" and rules.left ~= "required")
		or (rules.up == "blocked" and rules.left == "blocked")
			and (rules.right ~= "blocked" and rules.down ~= "blocked")
	then
		return { "F" }
	end

	if
		(rules.left == "required" and rules.down == "required" and rules.up ~= "required" and rules.right ~= "required")
		or (rules.up == "blocked" and rules.right == "blocked")
			and (rules.left ~= "blocked" and rules.down ~= "blocked")
	then
		return { "7" }
	end

	if
		(rules.left == "required" and rules.up == "required" and rules.down ~= "required" and rules.right ~= "required")
		or (rules.down == "blocked" and rules.right == "blocked")
			and (rules.left ~= "blocked" and rules.up ~= "blocked")
	then
		return { "J" }
	end

	if
		(rules.right == "required" and rules.up == "required" and rules.down ~= "required" and rules.left ~= "required")
		or (rules.down == "blocked" and rules.left == "blocked")
			and (rules.right ~= "blocked" and rules.up ~= "blocked")
	then
		return { "L" }
	end

	local validInputs = {}

	if rules.up ~= "blocked" and rules.down ~= "blocked" and rules.left ~= "required" and rules.right ~= "required" then
		table.insert(validInputs, "|")
	end

	if rules.right ~= "blocked" and rules.left ~= "blocked" and rules.up ~= "required" and rules.down ~= "required" then
		table.insert(validInputs, "-")
	end

	if rules.right ~= "blocked" and rules.down ~= "blocked" and rules.left ~= "required" and rules.up ~= "required" then
		table.insert(validInputs, "F")
	end

	if rules.left ~= "blocked" and rules.down ~= "blocked" and rules.up ~= "required" and rules.right ~= "required" then
		table.insert(validInputs, "7")
	end

	if rules.left ~= "blocked" and rules.up ~= "blocked" and rules.down ~= "required" and rules.right ~= "required" then
		table.insert(validInputs, "J")
	end

	if rules.right ~= "blocked" and rules.up ~= "blocked" and rules.left ~= "required" and rules.down ~= "required" then
		table.insert(validInputs, "L")
	end

	return validInputs
end

local function placeTraces(rows)
	local result = utils.shallowCopy(rows)

	local placedTrace = true
	while placedTrace do
		placedTrace = false

		for row = 1, #result do
			for col = 1, #result[row] do
				if utils.charAt(result[row], col) == "." then
					local validOptions = getValidInputs(result, row, col)

					if #validOptions == 1 then
						result[row] = utils.replaceAt(result[row], validOptions[1], col)
						placedTrace = true
					end

					if #validOptions == 0 then
						return nil
					end
				end
			end
		end
	end

	return result
end

local function findEmpty(rows)
	local minOpts = { "", "", "", "", "", "", "", "", "", "" }

	local point = nil

	for row = 1, #rows do
		for col = 1, #rows[row] do
			if utils.charAt(rows[row], col) == "." then
				local opts = getValidInputs(rows, row, col)

				if #opts == 0 then
					return { row = row, col = col }, opts
				end

				if #opts < #minOpts then
					point = { row = row, col = col }
					minOpts = opts
				end
			end
		end
	end

	return point, minOpts
end

local function getRules(row, point) end

local function boardComplete(rows)
	for row = 1, #rows do
		for col = 1, #rows[row] do
			if utils.charAt(rows[row], col) == "." then
				return false
			end
		end
	end

	return true
end

local function hasNoLoops(rows, row, col)
	if boardComplete(rows) then
		return true
	end

	local priorPoint = { row = row, col = col }
	local point = {}
	local startTrace = utils.charAt(rows[row], col)

	if startTrace == "." then
		return true
	elseif startTrace == "-" then
		if utils.charAt(rows[row], col + 1) == "." or utils.charAt(rows[row], col - 1) == "." then
			return true
		end
		point = { row = row, col = col + 1 }
	elseif startTrace == "|" then
		if utils.charAt(rows[row + 1], col) == "." or utils.charAt(rows[row - 1], col) == "." then
			return true
		end
		point = { row = row + 1, col = col }
	elseif startTrace == "F" then
		if utils.charAt(rows[row], col + 1) == "." or utils.charAt(rows[row + 1], col) == "." then
			return true
		end
		point = { row = row, col = col + 1 }
	elseif startTrace == "7" then
		if utils.charAt(rows[row + 1], col) == "." or utils.charAt(rows[row], col - 1) == "." then
			return true
		end
		point = { row = row + 1, col = col }
	elseif startTrace == "L" then
		if utils.charAt(rows[row - 1], col) == "." or utils.charAt(rows[row], col + 1) == "." then
			return true
		end
		point = { row = row, col = col + 1 }
	elseif startTrace == "J" then
		if utils.charAt(rows[row - 1], col) == "." or utils.charAt(rows[row], col - 1) == "." then
			return true
		end
		point = { row = row - 1, col = col }
	end

	repeat
		local currentPoint = { row = point.row, col = point.col }
		local trace = utils.charAt(rows[point.row], point.col)

		if trace == "." then
			return true
		end

		if trace == "-" then
			if priorPoint.col > point.col then
				point = { row = point.row, col = point.col - 1 }
			else
				point = { row = point.row, col = point.col + 1 }
			end
		elseif trace == "|" then
			if priorPoint.row > point.row then
				point = { row = point.row - 1, col = point.col }
			else
				point = { row = point.row + 1, col = point.col }
			end
		elseif trace == "F" then
			if priorPoint.col == point.col then
				point = { row = point.row, col = point.col + 1 }
			else
				point = { row = point.row + 1, col = point.col }
			end
		elseif trace == "7" then
			if priorPoint.col == point.col then
				point = { row = point.row, col = point.col - 1 }
			else
				point = { row = point.row + 1, col = point.col }
			end
		elseif trace == "L" then
			if priorPoint.col == point.col then
				point = { row = point.row, col = point.col + 1 }
			else
				point = { row = point.row - 1, col = point.col }
			end
		elseif trace == "J" then
			if priorPoint.col == point.col then
				point = { row = point.row, col = point.col - 1 }
			else
				point = { row = point.row - 1, col = point.col }
			end
		end

		priorPoint = currentPoint
	until point.row == row and point.col == col

	return false
end

local function validateBoard(rows)
	local traceCount = #rows * #rows[1]
	for row = 1, #rows do
		for col = 1, #rows[row] do
			if utils.charAt(rows[row], col) == "#" then
				traceCount = traceCount - 1
			end
		end
	end

	local priorPoint = { row = 1, col = 1 }
	local point = { row = 1, col = 2 }
	local touched = 1
	repeat
		local currentPoint = { row = point.row, col = point.col }
		local trace = utils.charAt(rows[point.row], point.col)

		if trace == "-" then
			if priorPoint.col > point.col then
				point = { row = point.row, col = point.col - 1 }
			else
				point = { row = point.row, col = point.col + 1 }
			end
		elseif trace == "|" then
			if priorPoint.row > point.row then
				point = { row = point.row - 1, col = point.col }
			else
				point = { row = point.row + 1, col = point.col }
			end
		elseif trace == "F" then
			if priorPoint.col == point.col then
				point = { row = point.row, col = point.col + 1 }
			else
				point = { row = point.row + 1, col = point.col }
			end
		elseif trace == "7" then
			if priorPoint.col == point.col then
				point = { row = point.row, col = point.col - 1 }
			else
				point = { row = point.row + 1, col = point.col }
			end
		elseif trace == "L" then
			if priorPoint.col == point.col then
				point = { row = point.row, col = point.col + 1 }
			else
				point = { row = point.row - 1, col = point.col }
			end
		elseif trace == "J" then
			if priorPoint.col == point.col then
				point = { row = point.row, col = point.col - 1 }
			else
				point = { row = point.row - 1, col = point.col }
			end
		end

		priorPoint = currentPoint
		touched = touched + 1
	until point.row == 1 and point.col == 1

	return touched == traceCount
end

local function completeTraces(rows)
	if boardComplete(rows) then
		if validateBoard(rows) then
			return rows
		else
			return nil
		end
	end

	local replacePoint, options = findEmpty(rows)

	for _, option in ipairs(options) do
		local result = utils.shallowCopy(rows)

		result[replacePoint.row] = utils.replaceAt(result[replacePoint.row], option, replacePoint.col)

		if result and hasNoLoops(result, replacePoint.row, replacePoint.col) then
			local complete = completeTraces(result)
			if complete then
				return complete
			end
		end
	end

	return nil
end

local function calculateCost(rows)
	local cost = 0

	for row = 1, #rows do
		for col = 1, #rows[row] do
			local trace = utils.charAt(rows[row], col)

			local traceCost = 0
			if trace == "|" then
				traceCost = 2
			elseif trace == "-" then
				traceCost = 3
			elseif trace == "F" then
				traceCost = 5
			elseif trace == "7" then
				traceCost = 7
			elseif trace == "L" then
				traceCost = 11
			elseif trace == "J" then
				traceCost = 13
			end

			cost = cost + traceCost * (1 + (row - 1) + ((col - 1) * 1000))
		end
	end

	return cost
end

local function part1(data)
	local rows = placeTraces(data)
	local time = calculateCost(rows)
	return time
end

local function part2(data)
	local rows = placeTraces(data)
	rows = completeTraces(rows)
	local time = calculateCost(rows)
	return time
end

local function test()
	local input = {
		"..........",
		".|.F..|...",
		"..|....-..",
		"...L.F-..J",
		"L...#...-.",
		".....-...|",
		"..7#L..|..",
		"|.........",
		"..||..-.-.",
		"..........",
	}

	utils.test(9, 1, part1(input), 1853455)
	utils.test(9, 2, part2(input), 2663193)
end

local function main()
	local data = utils.readFileLines("dec09")

	utils.run(9, 1, part1, data)
	utils.run(9, 2, part2, data)
end

test()
main()
