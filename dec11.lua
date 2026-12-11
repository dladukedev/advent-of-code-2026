local utils = require("utils")

local function parseLines(data)
	local lines = {}
	for _, item in ipairs(data) do
		local line = {}

		if string.find(item, "acc %+ ") then
			line.operation = "ADD"
			line.operationAmt = tonumber(string.match(item, "acc %+ (-?%d+)"))
		else
			line.operation = "SUB"
			line.operationAmt = tonumber(string.match(item, "(-?%d+) %- acc"))
		end

		if string.find(item, "if") then
			local sign, amount = string.match(item, "if acc ([><]) (-?%d+)")
			line.conditional = sign
			line.conditionalAmt = tonumber(amount)
		end

		table.insert(lines, line)
	end

	return lines
end

local function calc(lines, start)
	local acc = start

	for _, line in ipairs(lines) do
		if line.conditional then
			if line.conditional == ">" and acc <= line.conditionalAmt then
				goto continue
			elseif line.conditional == "<" and acc >= line.conditionalAmt then
				goto continue
			end
		end

		if line.operation == "ADD" then
			acc = acc + line.operationAmt
		elseif line.operation == "SUB" then
			acc = line.operationAmt - acc
		end

		::continue::
	end

	return acc
end

local function mergeRanges(ranges)
	table.sort(ranges, function(a, b)
		return a[1] < b[1]
	end)

	local merged = {}

	for _, range in ipairs(ranges) do
		local last = merged[#merged]

		if last and range[1] <= last[2] + 1 then
			last[2] = math.max(last[2], range[2])
		else
			table.insert(merged, { range[1], range[2] })
		end
	end

	return merged
end

local function reverseCalc(lines, target)
	local ranges = { { target, target } }

	for i = #lines, 1, -1 do
		local line = lines[i]
		local nextRanges = {}

		for _, range in ipairs(ranges) do
			local min, max = range[1], range[2]

			-- Reverse the operation
			local prevMin, prevMax

			if line.operation == "ADD" then
				prevMin = min - line.operationAmt
				prevMax = max - line.operationAmt
			elseif line.operation == "SUB" then
				prevMin = line.operationAmt - max
				prevMax = line.operationAmt - min
			end

			if not line.conditional then
				table.insert(nextRanges, { prevMin, prevMax })
			else
				-- Executed path
				local execMin = prevMin
				local execMax = prevMax

				if line.conditional == ">" then
					execMin = math.max(execMin, line.conditionalAmt + 1)
				elseif line.conditional == "<" then
					execMax = math.min(execMax, line.conditionalAmt - 1)
				end

				if execMin <= execMax then
					table.insert(nextRanges, { execMin, execMax })
				end

				-- Skipped path: accumulator remains unchanged
				local skipMin = min
				local skipMax = max

				if line.conditional == ">" then
					skipMax = math.min(skipMax, line.conditionalAmt)
				elseif line.conditional == "<" then
					skipMin = math.max(skipMin, line.conditionalAmt)
				end

				if skipMin <= skipMax then
					table.insert(nextRanges, { skipMin, skipMax })
				end
			end
		end

		ranges = mergeRanges(nextRanges)
	end

	return ranges
end

local function part1(data)
	local lines = parseLines(data)
	return calc(lines, 2026)
end

local function part2(data)
	local lines = parseLines(data)
	local ranges = reverseCalc(lines, 2026)

	local count = 0

	for _, range in ipairs(ranges) do
		count = count + range[2] - range[1] + 1
	end

	return count
end

local function test()
	local input = {
		"acc = acc + 48 if acc < 460",
		"acc = 1538 - acc",
		"acc = 2109 - acc if acc > 1055",
		"acc = acc + 513",
		"acc = acc + -8 if acc > 1554",
		"acc = 3937 - acc",
		"acc = 4773 - acc if acc > 2385",
		"acc = acc + 1 if acc > 2380",
		"acc = 4765 - acc if acc < 2382",
		"acc = acc + -1 if acc < 2384",
		"acc = 4769 - acc if acc < 2385",
		"acc = acc + -359",
	}

	utils.test(11, 1, part1(input), 3545)
	utils.test(11, 2, part2(input), 40)
end

local function main()
	local data = utils.readFileLines("dec11")

	utils.run(2, 1, part1, data)
	utils.run(2, 2, part2, data)
end

test()
main()
