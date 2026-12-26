-- Session samples have no resale value. Nothing is subtracted from a profile.
-- Calls here are synchronous. Commits consume both samples before notifying peers.
return function(online, eligible, notify)
	local market = {}
	local serial = 0
	local function nextToken()
		serial += 1
		return serial
	end
	function market.view(s)
		local entry = s.listing
		local other = entry and entry.other
		return {
			sample = s.sample,
			token = entry and entry.token,
			accepted = entry and entry.accepted,
			receive = other and other.sample,
			name = other and other.player.Name,
		}
	end
	function market.cancel(s)
		local other = s.listing and s.listing.other
		s.listing = nil
		if other then
			other.listing = nil
			notify(other, "Exchange closed • sample kept")
		end
	end
	function market.tick(s, t)
		if s.listing and (not eligible(s) or s.listing.expires <= t) then
			market.cancel(s)
			notify(s, "Exchange closed • sample kept")
		end
	end
	local function compatible(s, o)
		return s ~= o and s.sample ~= o.sample and s.p.pets[tostring(o.sample)] and o.p.pets[tostring(s.sample)]
	end
	function market.request(s, cmd, token, t)
		if cmd == "List" then
			if s.listing or not s.sample or not eligible(s) or t < (s.nextListing or 0) then
				notify(s, "Bring your latest sample to the sanctuary")
				return
			end
			s.nextListing = t + 4
			for _, other in online do
				local entry = other.listing
				if entry and not entry.other and entry.expires > t and eligible(other) and compatible(s, other) then
					local key = nextToken()
					s.listing = { token = key, expires = t + 60, other = other }
					other.listing = { token = key, expires = t + 60, other = s }
					notify(other, "Match found • review in Trade")
					notify(s)
					return
				end
			end
			s.listing = { token = nextToken(), expires = t + 120 }
			notify(s)
			return
		end
		local entry = s.listing
		if not entry or entry.token ~= token then
			return
		end
		if cmd == "Cancel" then
			market.cancel(s)
			notify(s)
			return
		end
		local other = entry.other
		if cmd ~= "Confirm" or not other or entry.accepted then
			return
		end
		if
			t >= entry.expires
			or not eligible(s)
			or not eligible(other)
			or not compatible(s, other)
			or not other.listing
			or other.listing.token ~= token
			or other.listing.other ~= s
		then
			market.cancel(s)
			notify(s, "Exchange expired")
			return
		end
		entry.accepted = true
		if not other.listing.accepted then
			notify(s)
			return
		end
		local mine = s.p.pets[tostring(other.sample)]
		local theirs = other.p.pets[tostring(s.sample)]
		s.sample, other.sample, s.listing, other.listing = nil, nil, nil, nil
		mine.bonds += 1
		theirs.bonds += 1
		notify(s, "Exchange complete • +1 bond")
		notify(other, "Exchange complete • +1 bond")
	end
	return market
end
