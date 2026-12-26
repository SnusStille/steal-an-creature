-- Store callbacks must not yield. The token must be unique for every join,
-- including reconnects to the same JobId. Expired writers cannot resurrect a lease.
local Session = {}
Session.lease = 150
function Session.acquire(old, token, now, rules)
	if old == nil then
		old = { data = rules.new() }
	end
	if type(old) ~= "table" or not rules.valid(old.data) then
		return nil
	end
	if old.owner and old.owner ~= token and (type(old.expires) ~= "number" or old.expires > now) then
		return nil
	end
	return { owner = token, expires = now + Session.lease, data = old.data }
end
function Session.commit(old, token, now, data, release, rules)
	if not old or old.owner ~= token or old.expires <= now or not rules.valid(data) then
		return nil
	end
	if release then
		return { data = data }
	end
	return { owner = token, expires = now + Session.lease, data = data }
end
return Session
