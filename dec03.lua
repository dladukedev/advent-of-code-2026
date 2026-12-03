local utils = require("utils")

local function countSquares(rows)
	local result = {}
	result.alignedSquares = 0
	result.rotatedSquares = 0

	for rowIndex, row in ipairs(rows) do
		for colIndex = 1, #row, 1 do
			local topLeft = utils.charAt(row, colIndex) == "#"

			if topLeft then
				for colIndex2 = colIndex + 1, #row, 1 do
					for rowIndex2 = rowIndex, #rows, 1 do
						local topRight = utils.charAt(rows[rowIndex2], colIndex2) == "#"

						local offset1 = rowIndex2 - rowIndex
						local offset2 = colIndex2 - colIndex

						local col1 = colIndex - offset1
						local row1 = rowIndex + offset2

						if col1 < 1 or row1 > #rows then
							break
						end

						local bottomLeft = utils.charAt(rows[row1], col1) == "#"

						local col2 = colIndex2 - offset1
						local row2 = rowIndex2 + offset2

						if col2 < 1 or row2 > #rows then
							break
						end

						local bottomRight = utils.charAt(rows[row2], col2) == "#"

						if topRight and bottomLeft and bottomRight then
							if rowIndex == rowIndex2 then
								result.alignedSquares = result.alignedSquares + 1
							else
								result.rotatedSquares = result.rotatedSquares + 1
							end
						end
					end
				end
			end
		end
	end

	return result
end

local function part1(data)
	local result = countSquares(data)
	return result.alignedSquares
end

local function part2(data)
	local result = countSquares(data)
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

	utils.test("Day 3 Part 1", part1(testData), 5)

	local testData2 = {
		"..#....",
		"....#..",
		".#....#",
		"...#...",
		"#....#.",
		"..#....",
		"....#..",
	}

	utils.test("Day 3 Part 2", part2(testData2), 6)
end

local function main()
	local data = utils.readFileLines("dec03")

	utils.run(3, 1, part1, data)
	utils.run(3, 2, part2, data)
end

test()
main()
