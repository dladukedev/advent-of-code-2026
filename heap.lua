local Heap = {}
Heap.__index = Heap

function Heap.new()
	return setmetatable({ data = {} }, Heap)
end

function Heap:push(value, priority)
	local data = self.data
	local i = #data + 1

	while i > 1 do
		local parent = math.floor(i / 2)

		if data[parent].priority <= priority then
			break
		end

		data[i] = data[parent]
		i = parent
	end

	data[i] = {
		value = value,
		priority = priority,
	}
end

function Heap:pop()
	local data = self.data
	local size = #data

	if size == 0 then
		return nil
	end

	local root = data[1]
	local last = data[size]
	data[size] = nil

	size = size - 1

	if size > 0 then
		local i = 1

		while true do
			local child = i * 2

			if child > size then
				break
			end

			local right = child + 1

			if right <= size and data[right].priority < data[child].priority then
				child = right
			end

			if last.priority <= data[child].priority then
				break
			end

			data[i] = data[child]
			i = child
		end

		data[i] = last
	end

	return root.value, root.priority
end

function Heap:isEmpty()
	return #self.data == 0
end

return Heap
