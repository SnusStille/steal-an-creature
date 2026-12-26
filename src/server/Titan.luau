-- A shared goal, with at most one reward per account per UTC cycle.
return function(C, R)
	local event = { cycle = -1, total = 0, contributors = {} }
	function event:tick(now)
		local active, _, cycle = C.event(now)
		if self.cycle ~= cycle then
			self.cycle = cycle
			self.total = 0
			self.contributors = {}
		end
		return active
	end
	function event:contribute(now, userId, online)
		if not self:tick(now) then
			return {}
		end
		self.contributors[userId] = true
		self.total += 1
		local paid = {}
		if self.total >= C.goal then
			for plr, s in online do
				if self.contributors[plr.UserId] and R.award(s.p, self.cycle) then
					table.insert(paid, plr)
				end
			end
		end
		return paid
	end
	return event
end
