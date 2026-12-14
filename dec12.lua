local utils = require("utils")
local heap = require("heap")

local directions = {
	n = { row = -1, col = 0 },
	s = { row = 1, col = 0 },
	e = { row = 0, col = 1 },
	w = { row = 0, col = -1 },
}

local opposites = {
	n = "s",
	s = "n",
	e = "w",
	w = "e",
}

local entranceOrder = { "n", "s", "e", "w" }

local function mundaneRoomSearch(mundane, enter, exit)
	local search = heap.new()
	heap.push(search, enter, 0)

	local visited = {}

	while not heap.isEmpty(search) do
		local current, cost = heap.pop(search)

		local key = current.row .. "," .. current.col

		if not visited[key] then
			visited[key] = true

			if current.row == exit.row and current.col == exit.col then
				return cost
			end

			for _, delta in pairs(directions) do
				local next = {
					row = current.row + delta.row,
					col = current.col + delta.col,
				}

				if
					next.row > 0
					and next.row <= #mundane
					and next.col > 0
					and next.col <= #mundane[1]
					and utils.charAt(mundane[next.row], next.col) == "."
				then
					local nextKey = next.row .. "," .. next.col

					if not visited[nextKey] then
						heap.push(search, next, cost + 1)
					end
				end
			end
		end
	end

	return nil
end

local function mundaneRoomDistance(mundane)
	local distances = {}

	local middleRow = math.ceil(#mundane / 2)
	local middleCol = math.ceil(#mundane[1] / 2)

	local entrances = {
		n = { row = 1, col = middleCol },
		s = { row = #mundane, col = middleCol },
		e = { row = middleRow, col = #mundane[1] },
		w = { row = middleRow, col = 1 },
	}

	for _, enter in ipairs(entranceOrder) do
		distances[enter] = {}

		for _, exit in ipairs(entranceOrder) do
			if enter == exit then
				distances[enter][exit] = 0
			else
				distances[enter][exit] = mundaneRoomSearch(mundane, entrances[enter], entrances[exit])
			end
		end
	end

	return distances
end

local function getRooms(data)
	local rooms = {}

	for id, recurse, mundane in string.gmatch(data, 'Room "(%w)":\n\n(.-)\n\n(.-)\n\n') do
		local mundaneLines = {}
		for line in mundane:gmatch("[^\r\n]+") do
			table.insert(mundaneLines, line)
		end

		local recursiveLines = {}
		for line in recurse:gmatch("[^\r\n]+") do
			table.insert(recursiveLines, line)
		end

		local distances = mundaneRoomDistance(mundaneLines)

		rooms[id] = {
			id = id,
			distances = distances,
			recursive = recursiveLines,
		}
	end

	return rooms
end

local function recurseRoomSearch(rooms, id, enter, exit, previousDistances)
	local room = rooms[id]

	local height = #room.recursive
	local width = #room.recursive[1]

	local middleRow = math.ceil(height / 2)
	local middleCol = math.ceil(width / 2)

	local entrances = {
		n = { row = 1, col = middleCol },
		s = { row = height, col = middleCol },
		e = { row = middleRow, col = width },
		w = { row = middleRow, col = 1 },
	}

	local start = entrances[enter]
	local target = entrances[exit]

	local search = heap.new()

	heap.push(search, {
		row = start.row,
		col = start.col,
		enter = enter,
	}, 0)

	local visited = {}

	while not heap.isEmpty(search) do
		local current, cost = heap.pop(search)

		local key = current.row .. "," .. current.col .. "," .. current.enter

		if not visited[key] then
			visited[key] = true

			local roomId = utils.charAt(room.recursive[current.row], current.col)

			local distances = previousDistances[roomId]

			for direction, delta in pairs(directions) do
				local distance = distances[current.enter][direction]

				if distance then
					-- Check if this is the requested outer exit.
					if direction == exit and current.row == target.row and current.col == target.col then
						return cost + distance
					end

					-- Move into the adjacent room.
					local nextRow = current.row + delta.row
					local nextCol = current.col + delta.col

					if nextRow > 0 and nextRow <= height and nextCol > 0 and nextCol <= width then
						local next = {
							row = nextRow,
							col = nextCol,
							enter = opposites[direction],
						}

						local nextKey = next.row .. "," .. next.col .. "," .. next.enter

						if not visited[nextKey] then
							heap.push(search, next, cost + distance + 1)
						end
					end
				end
			end
		end
	end

	return nil
end

local function recursiveRoomDistance(rooms, id, previousDistances)
	local distances = {}

	for _, enter in ipairs(entranceOrder) do
		distances[enter] = {}

		for _, exit in ipairs(entranceOrder) do
			if enter == exit then
				distances[enter][exit] = 0
			else
				distances[enter][exit] = recurseRoomSearch(rooms, id, enter, exit, previousDistances)
			end
		end
	end

	return distances
end

local function recurseDistance(rooms, iterations)
	local previousDistances = {}

	-- Start with mundane room distances.
	for id, room in pairs(rooms) do
		previousDistances[id] = room.distances
	end

	-- Recursively calculate room distances.
	for i = 1, iterations do
		local nextDistances = {}

		for id in pairs(rooms) do
			nextDistances[id] = recursiveRoomDistance(rooms, id, previousDistances)
		end

		previousDistances = nextDistances
	end

	-- Enter T from the west, exit east.
	return previousDistances.T.w.e
end

local function part1(data)
	local rooms = getRooms(data)

	return recurseDistance(rooms, 1)
end

local function part2(data)
	local rooms = getRooms(data)

	return recurseDistance(rooms, 9)
end

local function test()
	local input = [[Room "T":

92tt9
2929t
TTt2T
ttt29
99t9t

##.##
##..#
..#..
#...#
##.##


Room "t":

t9tt9
9t2tt
t9t9t
tt22t
9tt29

##.##
##..#
..#..
#..##
##.##


Room "9":

92229
ttt9t
t2ttt
t9t29
9tt9t

##.##
###.#
..#..
#.###
##.##


Room "2":

92299
222t2
222t2
9t222
29229

##.##
#..##
..#..
##..#
##.##

]]

	utils.test(12, 1, part1(input), 40)
	utils.test(12, 2, part2(input), 19472200)
end

local function main()
	local data = utils.readFile("dec12")

	utils.run(12, 1, part1, data)
	utils.run(12, 2, part2, data)
end

test()
main()

-- local utils = require("utils")
-- local heap = require("heap")

-- local function mundaneRoomSearch(mundane, enter, exit)
-- 	local search = heap.new()

-- 	local room = {}
-- 	local middle = math.ceil(#mundane / 2)

-- 	heap.push(search, enter, 1)

-- 	local visited = {}

-- 	while not heap.isEmpty(search) do
-- 		local next, cost = heap.pop(search)

-- 		local key = next.row .. "," .. next.col
-- 		visited[key] = cost

-- 		if next.row == exit.row and next.col == exit.col then
-- 			return cost
-- 		end

-- 		local north = { row = next.row - 1, col = next.col }
-- 		local south = { row = next.row + 1, col = next.col }
-- 		local east = { row = next.row, col = next.col + 1 }
-- 		local west = { row = next.row, col = next.col - 1 }

-- 		if
-- 			north.row > 0
-- 			and utils.charAt(mundane[north.row], north.col) == "."
-- 			and not visited[north.row .. "," .. north.col]
-- 		then
-- 			heap.push(search, north, cost + 1)
-- 		end

-- 		print(south.row .. "," .. south.col)
-- 		if
-- 			south.row <= #mundane
-- 			and utils.charAt(mundane[south.row], south.col) == "."
-- 			and not visited[south.row .. "," .. south.col]
-- 		then
-- 			heap.push(search, south, cost + 1)
-- 		end

-- 		if
-- 			east.col > 0
-- 			and utils.charAt(mundane[east.row], east.col) == "."
-- 			and not visited[east.row .. "," .. east.col]
-- 		then
-- 			heap.push(search, east, cost + 1)
-- 		end

-- 		if
-- 			west.col <= #mundane
-- 			and utils.charAt(mundane[west.row], west.col) == "."
-- 			and not visited[west.row .. "," .. west.col]
-- 		then
-- 			heap.push(search, west, cost + 1)
-- 		end
-- 	end

-- 	return nil
-- end

-- local function mundaneRoomDistance(mundane)
-- 	local distances = {}

-- 	local search = heap.new()

-- 	local room = {}
-- 	local middle = math.ceil(#mundane / 2)

-- 	local east = { row = middle, col = 1 }
-- 	local west = { row = middle, col = #mundane }
-- 	local north = { row = 1, col = middle }
-- 	local south = { row = #mundane, col = middle }

-- 	-- TODO: FIX DISTANCE LOGIC, nested table distances["e"]["n"] == distance
-- 	-- East
-- 	distances.eastWest = mundaneRoomSearch(mundane, east, west)
-- 	distances.eastNorth = mundaneRoomSearch(mundane, east, north)
-- 	distances.eastSouth = mundaneRoomSearch(mundane, east, south)

-- 	-- North
-- 	distances.northSouth = mundaneRoomSearch(mundane, north, south)
-- 	distances.northWest = mundaneRoomSearch(mundane, north, west)
-- 	distances.northEast = distances.eastNorth

-- 	-- South
-- 	distances.southNorth = distances.northSouth
-- 	distances.southEast = distances.eastSouth
-- 	distances.southWest = mundaneRoomSearch(mundane, south, west)

-- 	-- West
-- 	distances.westNorth = distances.northWest
-- 	distances.westEast = distances.eastWest
-- 	distances.westSouth = distances.southWest

-- 	return distances
-- end

-- local function getRooms(data)
-- 	local rooms = {}

-- 	for id, recurse, mundane in string.gmatch(data, 'Room "(%w)":\n\n(.-)\n\n(.-)\n\n') do
-- 		local mundaneLines = {}
-- 		for line in mundane:gmatch("[^\r\n]*") do
-- 			table.insert(mundaneLines, line)
-- 		end

-- 		local recursiveLines = {}
-- 		for line in recurse:gmatch("[^\r\n]*") do
-- 			table.insert(recursiveLines, line)
-- 		end

-- 		local distances = mundaneRoomDistance(mundaneLines)
-- 		print(id)

-- 		rooms[id] = {
-- 			id = id,
-- 			distances = distances,
-- 			recursive = recursiveLines,
-- 		}
-- 	end

-- 	return rooms
-- end

-- -- TODO: Add iteration check
-- local function recurseRoomSearch(rooms, id, enter, exit)
-- 	local search = heap.new()

-- 	local room = rooms[id]
-- 	local middle = math.ceil(#room.recursive / 2)

-- 	-- TODO: FIX DISTANCE LOGIC, maybe make nested table?
-- 	local entrance = nil
-- 	if enter.col == 0 then
-- 		entrance = "E"
-- 	elseif enter.col == #room.recursive then
-- 		entrance = "W"
-- 	elseif enter.row == 0 then
-- 		entrance = "N"
-- 	elseif enter.row == #room.recursive then
-- 		entrance = "S"
-- 	end

-- 	heap.push(search, enter, room.distance)

-- 	local visited = {}

-- 	while not heap.isEmpty(search) do
-- 		local next, cost = heap.pop(search)

-- 		local key = next.row .. "," .. next.col
-- 		visited[key] = cost

-- 		if next.row == exit.row and next.col == exit.col then
-- 			return cost
-- 		end

-- 		local north = { row = next.row - 1, col = next.col }
-- 		local south = { row = next.row + 1, col = next.col }
-- 		local east = { row = next.row, col = next.col + 1 }
-- 		local west = { row = next.row, col = next.col - 1 }

-- 		if
-- 			north.row > 1
-- 			and utils.charAt(room.recursive[north.row], north.col) == "."
-- 			and not visited[north.row .. "," .. north.col]
-- 		then
-- 			heap.push(search, north, cost + rooms[utils.charAt(room.recursive[north.row], north.col)].distance)
-- 		end

-- 		print(south.row .. "," .. south.col)
-- 		if
-- 			south.row <= #room.recursive
-- 			and utils.charAt(room.recursive[south.row], south.col) == "."
-- 			and not visited[south.row .. "," .. south.col]
-- 		then
-- 			heap.push(search, south, cost + rooms[utils.charAt(room.recursive[south.row], south.col)].distance)
-- 		end

-- 		if
-- 			east.col > 0
-- 			and utils.charAt(room.recursive[east.row], east.col) == "."
-- 			and not visited[east.row .. "," .. east.col]
-- 		then
-- 			heap.push(search, east, cost + rooms[utils.charAt(room.recursive[east.row], east.col)].distance)
-- 		end

-- 		if
-- 			west.col <= #room.recursive
-- 			and utils.charAt(room.recursive[west.row], west.col) == "."
-- 			and not visited[west.row .. "," .. west.col]
-- 		then
-- 			heap.push(search, west, cost + rooms[utils.charAt(room.recursive[west.row], west.col)].distance)
-- 		end
-- 	end

-- 	return nil
-- end

-- local function recurseDistance(rooms, id)
-- 	local room = rooms[id]
-- end

-- local function part1(data)
-- 	local rooms = getRooms(data)

-- 	for i = 1, 8 do
-- 	 -- TODO: set ROOMID-# and update recursive to check for iteration
-- 	end

--   -- TODO: print final result
-- end

-- local function part2(data) end

-- local function test()
-- 	local input = [[Room "T":

-- 92tt9
-- 2929t
-- TTt2T
-- ttt29
-- 99t9t

-- ##.##
-- ##..#
-- ..#..
-- #...#
-- ##.##

-- Room "t":

-- t9tt9
-- 9t2tt
-- t9t9t
-- tt22t
-- 9tt29

-- ##.##
-- ##..#
-- ..#..
-- #..##
-- ##.##

-- Room "9":

-- 92229
-- ttt9t
-- t2ttt
-- t9t29
-- 9tt9t

-- ##.##
-- ###.#
-- ..#..
-- #.###
-- ##.##

-- Room "2":

-- 92299
-- 222t2
-- 222t2
-- 9t222
-- 29229

-- ##.##
-- #..##
-- ..#..
-- ##..#
-- ##.##

-- ]]

-- 	utils.test(12, 1, part1(input), 16)
-- end

-- local function main()
-- 	local data = utils.readFile("dec02")

-- 	-- utils.run(12, 1, part1, data)
-- end

-- test()
-- main()
