local utils = require("utils")
local heap = require("heap")

local function parseData(data)
	local mazes = {}
	local maze = {}
	for _, line in ipairs(data) do
		if #line == 0 then
			table.insert(mazes, maze)
			maze = {}
		else
			table.insert(maze, line)
		end
	end

	if #maze > 0 then
		table.insert(mazes, maze)
	end

	return mazes
end

local function isMazeSolved(maze)
	return not string.match(maze[#maze - 1], "S")
end

local function findRobot(maze)
	for row, line in ipairs(maze) do
		local col = string.find(line, "@")
		if col then
			return { row = row, col = col }
		end
	end

	return nil
end

local function mazeAt(maze, point)
	return utils.charAt(maze[point.row], point.col)
end

local function getMoves(maze, point)
	local row = point.row
	local col = point.col

	local moves = {}

	local downMove = { row = row + 1, col = col }
	local rightMove = { row = row, col = col + 1 }
	local leftMove = { row = row, col = col - 1 }
	local upMove = { row = row - 1, col = col }

	local down = mazeAt(maze, downMove)
	local right = mazeAt(maze, rightMove)
	local left = mazeAt(maze, leftMove)
	local up = mazeAt(maze, upMove)

	if down == "S" then
		return { downMove }
	elseif right == "S" then
		return { rightMove }
	elseif left == "S" then
		return { leftMove }
	elseif up == "S" then
		return { upMove }
	end

	if down == "." then
		table.insert(moves, downMove)
	end

	if right == "." then
		table.insert(moves, rightMove)
	end

	-- if #moves > 0 then
	-- 	return moves
	-- end

	if left == "." then
		table.insert(moves, leftMove)
	end

	if up == "." then
		table.insert(moves, upMove)
	end

	return moves
end

local function updateMaze(maze, from, to)
	local space = mazeAt(maze, to)
	if space == "#" then
		return maze
	end

	local next = utils.shallowCopy(maze)
	if mazeAt(maze, from) == "X" then
		next[from.row] = utils.replaceAt(next[from.row], "S", from.col)
	else
		next[from.row] = utils.replaceAt(next[from.row], "_", from.col)
	end

	if space == "." or space == "_" then
		space = "@"
	elseif space == "S" then
		space = "X"
	end

	next[to.row] = utils.replaceAt(next[to.row], space, to.col)

	return next
end

local function heuristic(to, from)
	if to.col < from.col or to.row < from.row then
		return 10
	else
		return 1
	end
end

local directions = {
	{ row = -1, col = 0 },
	{ row = 1, col = 0 },
	{ row = 0, col = -1 },
	{ row = 0, col = 1 },
}

local function part1(data)
	local mazes = parseData(data)

	local total = 1
	for _, maze in ipairs(mazes) do
		local search = heap.new()
		heap.push(search, { maze = maze, cost = 0 }, 0)

		while not heap.isEmpty(search) do
			local check, priority = heap.pop(search)

			if isMazeSolved(check.maze) then
				total = total * check.cost
				break
			end

			local from = findRobot(check.maze)

			local moves = getMoves(check.maze, from)
			for _, move in ipairs(moves) do
				local updated = updateMaze(check.maze, from, move)
				priority = priority + heuristic(move, from)
				heap.push(search, { maze = updated, cost = check.cost + 1 }, priority)
			end
		end
	end

	return total
end

local function positionKey(positions)
	return table.concat(positions, ",")
end

local function buildTravelCache(maze)
	local tiles = {}
	local tileIds = {}
	local start = {}
	local queue = {}

	for row, line in ipairs(maze) do
		tileIds[row] = {}
		for col, symbol in string.gmatch(line, "()([.@S])") do
			local id = #tiles + 1
			local tile = { row = row, col = col, moves = {} }
			tiles[id] = tile
			tileIds[row][col] = id
			if symbol == "@" then
				table.insert(start, id)
			elseif symbol == "S" then
				tile.distance = 0
				table.insert(queue, id)
			end
		end
	end

	for id, tile in ipairs(tiles) do
		for direction, move in ipairs(directions) do
			local row = tileIds[tile.row + move.row]
			tile.moves[direction] = row and row[tile.col + move.col] or id
		end
	end

	-- Wall boundaries keep each BFS inside its robot's component.
	local head = 1
	while head <= #queue do
		local tile = tiles[queue[head]]
		head = head + 1
		for _, nextId in ipairs(tile.moves) do
			local neighbor = tiles[nextId]
			if neighbor.distance == nil then
				neighbor.distance = tile.distance + 1
				table.insert(queue, nextId)
			end
		end
	end

	return tiles, start
end

local function remainingDistance(tiles, positions)
	-- A broadcast can advance each robot by at most one tile.
	local remaining = 0
	for _, id in ipairs(positions) do
		remaining = math.max(remaining, tiles[id].distance or math.huge)
	end
	return remaining
end

local function part2(data)
	local mazes = parseData(data)

	local total = 1
	for region, maze in ipairs(mazes) do
		local tiles, start = buildTravelCache(maze)
		local startKey = positionKey(start)
		local startDistance = remainingDistance(tiles, start)
		local search = heap.new()
		heap.push(search, { positions = start, cost = 0, key = startKey, remaining = startDistance }, startDistance)
		local visited = { [startKey] = 0 }
		local solutionCost

		while not heap.isEmpty(search) do
			local check = heap.pop(search)

			if check.cost > visited[check.key] then
				goto continue
			end

			if check.remaining == 0 then
				solutionCost = check.cost
				break
			end

			local nextCost = check.cost + 1
			for direction = 1, #directions do
				local positions = {}
				for robot, id in ipairs(check.positions) do
					positions[robot] = tiles[id].moves[direction]
				end
				local nextKey = positionKey(positions)
				if not visited[nextKey] or nextCost < visited[nextKey] then
					visited[nextKey] = nextCost
					local remaining = remainingDistance(tiles, positions)
					heap.push(search, {
						positions = positions,
						cost = nextCost,
						key = nextKey,
						remaining = remaining,
					}, nextCost + remaining)
				end
			end
			::continue::
		end

		assert(solutionCost, ("No broadcast sequence solves region %d"):format(region))
		total = total * solutionCost
	end

	return total
end

local function test()
	local input = {
		"###################",
		"#@#...#@....#@....#",
		"#.#.#.#.###.#.#####",
		"#...#.#.#.#.#.#...#",
		"#.#####.#.#.#.#.#.#",
		"#....S#...#S#...#S#",
		"###################",
		"",
		"#########################",
		"#@..#.#@....#@..#.#@....#",
		"#.###.#.#####.#.#.#####.#",
		"#.....#.#...#.#.#.#.#...#",
		"#####.#.#.###.###.#.#.###",
		"#....S#....S#....S#....S#",
		"#########################",
		"",
		"#########################",
		"#@..#...#@....#.#@......#",
		"#.#.#.#.#.#####.#.#.#####",
		"#.#...#.#.#.....#.#.....#",
		"#.#######.#.###.#.#####.#",
		"#...#...#.#...#.#.#...#.#",
		"#.#.#.###.###.#.#.###.#.#",
		"#.#....S#.....#S#...#..S#",
		"#########################",
	}

	utils.test(10, 1, part1(input), 48384)
	utils.test(10, 2, part2(input), 11424)
end

local function main()
	local data = utils.readFileLines("dec10")

	utils.run(10, 1, part1, data)
	utils.run(10, 2, part2, data)
end

test()
main()
