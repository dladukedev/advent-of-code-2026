local utils = require("utils")

local function buildGrid(data)
	local grid = {}
	grid.items = {}

	for _, line in ipairs(data) do
		local matches = string.gmatch(line, "%d+")

		local source = matches()
		if not grid.items[source] then
			grid.items[source] = {}
			grid.items[source].destinations = {}
			grid.items[source].point = nil
		end

		for match in matches do
			table.insert(grid.items[source].destinations, match)

			if not grid.items[match] then
				grid.items[match] = {}
				grid.items[match].destinations = {}
				grid.items[match].point = nil
			end

			table.insert(grid.items[match].destinations, source)
		end
	end

	local start = nil
	for id, point in pairs(grid.items) do
		if #point.destinations == 2 then
			start = id
		end
	end

	grid.items[start].point = { x = 1, y = 1 }

	local xStart = grid.items[start].destinations[1]
	grid.items[xStart].point = { x = 2, y = 1 }

	local yStart = grid.items[start].destinations[2]
	grid.items[yStart].point = { x = 1, y = 2 }

	local neighbors = {}
	for _, xStartDestination in ipairs(grid.items[xStart].destinations) do
		if not grid.items[xStartDestination].point then
			neighbors[xStartDestination] = xStartDestination
		end
	end
	for _, yStartDestination in ipairs(grid.items[yStart].destinations) do
		if not grid.items[yStartDestination].point then
			neighbors[yStartDestination] = yStartDestination
		end
	end

	local height = 2
	local width = 2
	while next(neighbors) do
		local newNeighbors = {}
		local updates = {}

		for id in pairs(neighbors) do
			local knownNeighbors = {}

			for _, checkId in ipairs(grid.items[id].destinations) do
				if grid.items[checkId].point then
					table.insert(knownNeighbors, grid.items[checkId].point)
				else
					newNeighbors[checkId] = checkId
				end
			end

			if #knownNeighbors == 1 then
				if knownNeighbors[1].x > knownNeighbors[1].y then
					updates[id] = { x = knownNeighbors[1].x + 1, y = knownNeighbors[1].y }
				else
					updates[id] = { x = knownNeighbors[1].x, y = knownNeighbors[1].y + 1 }
				end
			elseif #knownNeighbors == 2 then
				local x = math.max(knownNeighbors[1].x, knownNeighbors[2].x)
				local y = math.max(knownNeighbors[1].y, knownNeighbors[2].y)
				updates[id] = { x = x, y = y }
			else
				print("Something went wrong")
			end

			if updates[id].x > width then
				width = updates[id].x
			end

			if updates[id].y > height then
				height = updates[id].y
			end
		end

		for id, point in pairs(updates) do
			grid.items[id].point = point
		end

		neighbors = newNeighbors
	end

	grid.height = height
	grid.width = width

	return grid
end

local function findCenter(grid)
	local center = math.ceil(grid.height / 2)

	for id, item in pairs(grid.items) do
		if item.point.x == center and item.point.y == center then
			return id
		end
	end

	return 0
end

local function orientPoint(point, swap, negateX, negateY, translateX, translateY)
	local updatedPoint = { x = point.x, y = point.y }

	if swap then
		updatedPoint = { x = updatedPoint.y, y = updatedPoint.x }
	end

	if negateX then
		updatedPoint.x = -updatedPoint.x
	end

	if negateY then
		updatedPoint.y = -updatedPoint.y
	end

	updatedPoint.x = updatedPoint.x + translateX
	updatedPoint.y = updatedPoint.y + translateY

	return updatedPoint
end

local function orientGrid(grid, target)
	local p1 = grid.items["1"].point
	local p2 = grid.items["2"].point
	local p3 = grid.items["3"].point

	local t1 = target[1]
	local t2 = target[2]
	local t3 = target[3]

	-- Rotate
	local rotate = false
	local gridSignedTriangleArea = (p2.x - p1.x) * (p3.y - p1.y) - (p2.y - p1.y) * (p3.x - p1.x)
	local targetSignedTriangleArea = (t2.x - t1.x) * (t3.y - t1.y) - (t2.y - t1.y) * (t3.x - t1.x)

	if gridSignedTriangleArea + targetSignedTriangleArea == 0 then
		rotate = true
	end

	local swap = false
	local negateX = false
	local negateY = false

	local gridVector = { x = p2.x - p1.x, y = p2.y - p1.y }
	local targetVector = { x = t2.x - t1.x, y = t2.y - t1.y }

	if math.abs(gridVector.x) ~= math.abs(targetVector.x) then
		swap = true
		if gridVector.x + targetVector.y == 0 then
			negateY = true
		end

		if gridVector.y + targetVector.x == 0 then
			negateX = true
		end
	else
		if gridVector.x + targetVector.x == 0 then
			negateX = true
		end

		if gridVector.y + targetVector.y == 0 then
			negateY = true
		end
	end

	-- Translate
	local translateX = 0
	local translateY = 0

	local p1Update = orientPoint(p1, swap, negateX, negateY, translateX, translateY)

	translateX = t1.x - p1Update.x
	translateY = t1.y - p1Update.y

	for id, item in pairs(grid.items) do
		grid.items[id].point = orientPoint(grid.items[id].point, swap, negateX, negateY, translateX, translateY)
	end
end

local function part1(data)
	local grid = buildGrid(data.lines)
	return findCenter(grid)
end

local function part2(data)
	local grid = buildGrid(data.lines)

	orientGrid(grid, data.target)

	return grid.items[data.point].point.x .. "," .. grid.items[data.point].point.y
end

local function test()
	local input = {}
	input.lines = {
		"7-8",
		"6-9,8",
		"1-4,6",
		"5-7,6,2",
		"9-2,4",
		"3-1",
		"8-3",
	}

	input.target = {
		{ x = 11, y = 20 },
		{ x = 10, y = 22 },
		{ x = 12, y = 20 },
	}
	input.point = "7"

	utils.test(6, 1, part1(input), "6")

	utils.test(6, 2, part2(input), "12,22")
end

local function main()
	local data = {}
	data.lines = utils.readFileLines("dec06")
	data.target = {
		{ x = 47, y = 30 },
		{ x = 29, y = 59 },
		{ x = 56, y = 35 },
	}
	data.point = "2026"

	utils.run(6, 1, part1, data)
	utils.run(6, 2, part2, data)
end

test()
main()
