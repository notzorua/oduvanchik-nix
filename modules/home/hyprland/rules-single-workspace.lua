-- Одно окно на столе — без отступов. Было workspace = [ "w[tv1], gapsout:0, gapsin:0" … ].
for _, ws in ipairs({ "w[tv1]", "f[1]" }) do
	hl.workspace_rule({ workspace = ws, gaps_out = 0, gaps_in = 0 })
end
