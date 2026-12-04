local utils = require("utils")

local function getPoints(data)
	local grid = {}

	for rowIndex, row in ipairs(data) do
		grid[rowIndex] = {}
		for colIndex = 1, #row, 1 do
			if utils.charAt(row, colIndex) == "#" then
				grid[rowIndex][colIndex] = 1
			end
		end
	end

	return grid
end

local function findSquare(grid, r1, c1, r2, c2)
	local offset1 = r2 - r1
	local offset2 = c2 - c1

	local col1 = c1 - offset1
	local row1 = r1 + offset2

	local bottomLeft = grid[row1] and grid[row1][col1]

	local col2 = c2 - offset1
	local row2 = r2 + offset2

	local bottomRight = grid[row2] and grid[row2][col2]

	return bottomRight and bottomLeft
end

local function countSquares2(data)
	local grid = getPoints(data)

	local result = {}
	result.alignedSquares = 0
	result.rotatedSquares = 0

	for rowIndex, row in pairs(grid) do
		for colIndex, col in pairs(row) do
			for rowIndex2, row2 in pairs(grid) do
				if rowIndex2 < rowIndex then
					goto NEXT_ROW
				end

				for colIndex2, col2 in pairs(row2) do
					if colIndex2 <= colIndex then
						goto NEXT_COL
					end

					if findSquare(grid, rowIndex, colIndex, rowIndex2, colIndex2) then
						if rowIndex == rowIndex2 then
							result.alignedSquares = result.alignedSquares + 1
						else
							result.rotatedSquares = result.rotatedSquares + 1
						end
					end

					::NEXT_COL::
				end

				::NEXT_ROW::
			end
		end
	end

	return result
end

local function part1(data)
	local result = countSquares2(data)
	return result.alignedSquares
end

local function part2(data)
	local result = countSquares2(data)
	return result.alignedSquares + result.rotatedSquares
end

local function test()
	local testData = {
		"#.#.#",
		".....",
		"#.#.#",
		".....",
		"#.#.#",
	}

	utils.test(3, 1, part1(testData), 5)

	local testData2 = {
		"..#....",
		"....#..",
		".#....#",
		"...#...",
		"#....#.",
		"..#....",
		"....#..",
	}

	utils.test(3, 2, part2(testData2), 6)
end

local function main()
	local data = utils.readFileLines("dec03")

	utils.run(3, 1, part1, data)
	utils.run(3, 2, part2, data)
end

test()
main()
