-- Пустые служебные окна XWayland (часто — меню и значки в трее у Wine) — прозрачные и плавающие.
-- Было в extraConfig файла hyprland.nix одной строкой windowrule.
rule(
	{ xwayland = true, title = "^$", class = "^$", initial_class = "^$", initial_title = "^$" },
	{ opacity = "0.0", float = true, no_blur = true }
)

---------------------------------------------------------------------------
-- Слои (панели, меню) и рабочие столы
---------------------------------------------------------------------------

hl.layer_rule({ match = { namespace = "swaync-control-center" }, dim_around = true })
