-- render, image, font, shader and projection showcase
cs2.extend()
local svg = "<svg xmlns='http://www.w3.org/2000/svg' width='64' height='64'><circle cx='32' cy='32' r='28' fill='#ff8c6b'/><rect x='18' y='28' width='28' height='8' fill='#ffffff'/></svg>"
local img_svg = render.LoadSVG(svg, 64, 64)
local img_raw = render.LoadImageRGBA(2, 2, string.char(255, 0, 0, 255, 0, 255, 0, 255, 0, 0, 255, 255, 255, 255, 0, 255))
local img_file = files.exists("example.png") and render.LoadImage("example.png", { async = true }) or nil
local img_gif = files.exists("anim.gif") and render.LoadGIF("anim.gif") or nil
local img_game = render.LoadGameTexture("panorama/images/overheadmaps/de_dust2_radar_psd.vtex_c")
local img_avatar = render.LoadAvatar(1)
local font_default = render.LoadFont("bundled:quicksand", { size = 16 })
local font_file = files.exists("example.ttf") and render.LoadFont("file:example.ttf", { size = 16, outline = 1 }) or nil
local font_system = render.LoadFont("system:Segoe UI", { size = 16, hinting = "auto" })
local font_msdf = render.LoadFont("bundled:quicksand", { size = 16, msdf = true })

local shader = render.CreateShader([[
cbuffer UserParams : register(b0) { float4 params[8]; };
cbuffer ShaderGlobals : register(b1) { float4 rect; float4 screen; float4 timing; };
Texture2D texture0 : register(t0);
Texture2D backdrop : register(t1);
SamplerState sampler0 : register(s0);
struct PS_INPUT { float4 pos : SV_POSITION; float4 col : COLOR0; float2 uv : TEXCOORD0; };
float4 main(PS_INPUT input) : SV_Target {
    float4 c = texture0.Sample(sampler0, input.uv);
    float2 p = input.uv - 0.5;
    float d = smoothstep(0.5, 0.35, length(p));
    float pulse = 0.65 + 0.35 * sin(timing.x * 3.0 + params[0].x);
    return float4(c.rgb * pulse, c.a * d) * input.col;
}
]], function(s, ok, err)
	print(ok and "shader compiled" or ("shader failed: " .. tostring(err)))
end)

local frame = 0
events.render:set(function()
	frame = frame + 1
	local screen = render.screen_size()
	local w = 360
	local h = 300
	local x = 40
	local y = 60
	render.backdrop(vector(x, y), vector(x + w, y + h), { blur = 10, rounding = 8, opacity = 0.85 })
	render.rect_filled(vector(x, y), vector(x + w, y + h), color(12, 14, 20, 200), 8)
	render.rect_gradient(vector(x + 12, y + 12), vector(x + w - 12, y + 46), color(255, 140, 107, 220), color(120, 90, 255, 220), color(60, 180, 255, 220), color(40, 90, 200, 220))
	render.line_gradient(vector(x + 12, y + 54), vector(x + w - 12, y + 54), color(255, 255, 255, 220), color(255, 140, 107, 0), 2)
	render.rect_shadow(vector(x + 170, y + 70), vector(x + 230, y + 130), color(0, 0, 0, 220), 8, 10)
	render.rect(vector(x + 170, y + 70), vector(x + 230, y + 130), color(255, 255, 255, 255), 8, 2)
	render.glow(vector(x + 330, y + 90), 26, color(255, 140, 107, 255), 1.2)
	render.glow_rect(vector(x + 300, y + 110), vector(x + 350, y + 140), color(90, 180, 255, 255), 4, 10)
	render.arc(vector(x + 330, y + 130), 14, 0, 270, color(255, 255, 255, 230), 2)
	render.capsule(vector(x + 30, y + 90), vector(x + 90, y + 120), 8, color(80, 255, 140, 255), 2, false)

	render.text(18, vector(x + 22, y + 20), color(20, 20, 26, 255), "", "Pyrodisc render showcase")
	render.text_ex(14, vector(x + 22, y + 74), color(255, 255, 255, 240), "l", "Outlined / shadowed / rotated", {
		font = font_default and font_default:valid() and font_default or nil,
		outline = 1, outline_color = color(0, 0, 0, 255), shadow = true, shadow_offset = vector(2, 2),
		rotation = -6, wrap = 150,
	})
	render.text_ex(13, vector(x + 22, y + 132), color(255, 210, 120, 255), "l", "System font sample", { font = font_system and font_system:valid() and font_system or nil })
	if img_svg and img_svg:loaded() then render.DrawImage(img_svg, vector(x + 170, y + 70), vector(x + 230, y + 130)) end
	if img_raw and img_raw:loaded() then render.DrawImage(img_raw, vector(x + 240, y + 76), vector(x + 266, y + 102), color(255, 255, 255, 255)) end
	if img_file and img_file:loaded() then render.DrawImage(img_file, vector(x + 270, y + 66), vector(x + 310, y + 106), color(255, 255, 255, 255)) end
	if img_gif and img_gif:loaded() then render.DrawImage(img_gif, vector(x + 300, y + 156), vector(x + 340, y + 196)) end
	if shader and shader:loaded() then
		render.DrawShader(shader, vector(x + 14, y + 160), vector(x + 150, y + 230), {
			params = { common.time() }, image = img_svg, backdrop = true, color = color(255, 255, 255, 255),
		})
	end
	if img_game and img_game:loaded() then render.DrawImage(img_game, vector(x + 160, y + 160), vector(x + 220, y + 220)) end
	render.text(11, vector(x + 14, y + 245), color(190, 195, 210, 255), "", (img_game and img_game:loaded()) and "game texture: loaded" or "game texture: loading or missing")
	render.text(11, vector(x + 14, y + 262), color(190, 195, 210, 255), "", (img_avatar and img_avatar:failed()) and ("avatar failed: " .. img_avatar:error()) or "avatar")

	render.push_transform({ translate = vector(4, 0), rotate = 4 })
	render.push_clip(vector(x + 12, y + 260), vector(x + 340, y + 292))
	render.rect_filled(vector(x + 12, y + 258), vector(x + 340, y + 296), color(255, 140, 107, 60), 4)
	render.pop_clip()
	render.pop_transform()

	local local_player = entity.local_player()
	if local_player and frame % 10 == 0 then
		local box = projection.bounds(vector(local_player.x - 16, local_player.y - 16, local_player.z), vector(local_player.x + 16, local_player.y + 16, local_player.z + 72))
		if box.valid then
			render.rect(vector(box.left, box.top), vector(box.right, box.bottom), color(90, 220, 255, 180), 2, 1)
		end
		local sph = projection.sphere(vector(local_player.x, local_player.y, local_player.z + 64), 8)
		if sph.valid then render.circle(vector(sph.x, sph.y), sph.rx, color(255, 255, 255, 200), 1) end
	end
end)

print("render_showcase loaded")
