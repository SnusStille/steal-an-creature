-- 15-pixel field portraits. Each row runs from the left edge to the midline.
-- Coat, shadow, trim, cream, eye ink, catchlight, blush, and empty.
local sheets = {
	-- mushroom hood, raised frog eyes
	[[
......tt
....ttcc
...tttcc
..tctttt
.ttttctt
.ccccccc
..aaaass
.acccaaa
.a#@#aaa
sa###aaa
saaaaaa#
.saacccc
..sscccc
]],
	-- oak leaves, ear tufts, fox mask
	[[
.a....tt
.aa..ttt
.aca..ts
.accaatt
.acaaaaa
.saaataa
.aassaaa
aa#@#aaa
.a###acc
aaccacc#
.ccccccc
..sccc##
....sccc
]],
	[[
...tt...
..tst.tt
...sttta
..aaaaaa
.aacca##
.acaaaaa
.aaasssa
sa##cc##
sa##tt##
.sa####a
..aacaca
..saasaa
....ssss
]],
	[[
......tt
.t...ttc
.at.ttcc
.catctcc
.ccaaccc
aaccaaaa
.aa#saaa
.ac#@#ac
.cc###cc
..cccttt
.tccctts
..ctcct#
....tccs
]],
	[[
.t..t...
.t..t...
.tt.t...
..ttt...
....ttcc
aa..taac
.acaataa
..aaaaac
..a#@#aa
..a###ac
...aaccc
....acc#
....sccc
]],
	[[
..t.....
..at....
..aat..t
.a#aattt
.a##aact
.aaaaaaa
as##saac
.aa#@t#a
..as##ac
t.saaaat
.ttaacc#
..ttaccc
...staas
]],
	[[
a.......
aa...t..
ata..tt.
atta.ata
atttaata
.attaaaa
.asaaaat
.sa#@#aa
..a###aa
..aaaat#
..sac#c#
..asacaa
.a..sssa
]],
	[[
...tt..t
..tcc.tc
..tct.tc
..tt.att
.a.taaaa
.acaacac
..aaaaaa
...a#@#a
...a###a
....aacc
....sac#
.....scc
......sa
]],
	[[
....tttt
..tttcct
.tctttct
.tctctct
.ttctttt
...ttttt
.a..sss.
a@#....a
a##...aa
.a..aaaa
..aaaccc
.aacccc#
..ssssss
]],
	[[
.......t
......ta
a....taa
aa..taac
ataataaa
actaaaca
.aa#@#aa
..a###ac
...saaac
....sccc
.....saa
......at
.......t
]],
	[[
..t.....
..ta..t.
..taa.tt
.ataaaaa
.actaaat
.aaaaata
.sa#aaaa
.aa#@#aa
taaa##ac
.ttaacc#
..sacccc
..atsscc
..t..ssa
]],
	[[
.c.....c
.ca..cac
.cca.acc
.sccaaaa
.tsaataa
..aaaaat
t.a#saaa
.taa#@t#
..tsa##a
.taaaccc
..taccc#
...tacca
....sscc
]],
	[[
.....aa.
....acaa
.....aca
...taaaa
..taacaa
..aaaaac
..a#@#aa
..a###at
.aaccatt
.aacctts
..acccca
...saaca
....tsss
]],
	[[
...tt...
..tcat..
..tccaaa
..taaaac
..aaaccc
.aattacc
.at#@#tc
aat###ta
.aatttac
..aaccct
...acc##
....sacc
.....tss
]],
	[[
.t......
..t..a..
...taca.
...aacta
.aacaaaa
aca#@#aa
.ac###ac
..a##acc
...saatt
.tt..att
.tcct.aa
..tcct.a
...ttt.s
]],
	[[
.....ttt
..aaatta
.acaataa
acaaaaat
aaasaaat
aasa#@#a
asaas##a
.aaaacaa
..s.caaa
...cc.sa
....c.sa
......aa
......ss
]],
	[[
......tt
..tttaac
.tctaaaa
.taacaaa
taaa#saa
taca#@#a
taaaa##a
.tacaacc
.ttsacct
..tssacc
...tsaac
....tssa
.....tts
]],
	[[
......t.
....ttta
...taaaa
.aaaaatt
.aaattct
.aattaaa
taat#@#t
tcat###t
.taattcc
..aatcc#
..aatccc
...aats#
....satt
]],
	[[
..a.....
.aca.t..
.aca.tt.
.aca.ttt
.aca.at.
..aaatta
..aataac
..a#@#aa
..a###ac
.aataacc
..acccc#
...scccc
....sssa
]],
	-- Guardian masks
	[[
t...a...
at.aa..c
aatta.cc
.aatatca
a.aaaaat
taas##aa
.at#@ct#
..aa###s
.taaasac
..atac##
..a.ac#c
....asac
.....s.a
]],
	[[
.......c
.c....ct
.ct..ctt
..ctctta
..taaaas
.ta#####
tt##c@cc
.ta#####
..taaaas
..ctctta
.ct..ctt
.c....ct
.......c
]],
	[[
c..c...t
.t.ca.tt
..taactt
ttaaaccc
.taa#aaa
..tt##ac
tta#@ct#
.aa####t
..taaaca
tttaaccc
..aa##c#
.ta.ac#c
.a..aasa
]],
}
local G = {}
function G.rows(id)
	local rows = {}
	for line in string.gmatch(sheets[id], "[^%s]+") do
		assert(#line == 8, "Check portrait " .. id .. ": " .. line)
		table.insert(rows, line .. string.reverse(string.sub(line, 1, 7)))
	end
	return rows
end
-- Batch contiguous pixels, then merge identical spans down columns.
function G.spans(id)
	local rows = G.rows(id)
	local spans, prev = {}, {}
	for y, row in rows do
		local active = {}
		local x = 1
		while x <= #row do
			local symbol = row:sub(x, x)
			local stop = x + 1
			while row:sub(stop, stop) == symbol do
				stop += 1
			end
			if symbol ~= "." then
				local key = symbol .. x .. ":" .. stop
				local span = prev[key]
				if span then
					span[4] += 1
				else
					span = { x - 1, y - 1, stop - x, 1, symbol }
					table.insert(spans, span)
				end
				active[key] = span
			end
			x = stop
		end
		prev = active
	end
	return spans
end
return G
