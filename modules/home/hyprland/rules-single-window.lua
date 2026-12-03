-- Одно окно на столе — без рамки и скругления (вместе с правилами рабочих столов ниже).
-- Было match:float 0 → float = false.
for _, ws in ipairs({ "w[tv1]", "f[1]" }) do
	rule({ float = false, workspace = ws }, { border_size = 0, rounding = 0 })
end
