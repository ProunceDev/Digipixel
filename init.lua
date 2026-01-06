local MOD = "digipixel"

local textures = {
	["0000"] = "digipixel_0000.png",
	["0001"] = "digipixel_0001.png",
	["0010"] = "digipixel_0010.png",
	["0011"] = "digipixel_0011.png",
	["0100"] = "digipixel_0100.png",
	["0101"] = "digipixel_0101.png",
	["0110"] = "digipixel_0110.png",
	["0111"] = "digipixel_0111.png",
	["1000"] = "digipixel_1000.png",
	["1001"] = "digipixel_1001.png",
	["1010"] = "digipixel_1010.png",
	["1011"] = "digipixel_1011.png",
	["1100"] = "digipixel_1100.png",
	["1101"] = "digipixel_1101.png",
	["1110"] = "digipixel_1110.png",
	["1111"] = "digipixel_1111.png",
}

local function valid_pixel_value(v)
	return type(v) == "string"
		and #v == 4
		and v:match("^[01]+$")
end

local function get_formspec(address)
	return table.concat({
		"formspec_version[4]",
		"size[6,3]",
		"field[0.5,0.5;5,1;address;Node Address;" .. core.formspec_escape(address) .. "]",
		"button_exit[0.5,1.75;5,1;save;Save]",
	})
end

for value, texture in pairs(textures) do
	local in_creative = (value == "0000")

	core.register_node(MOD .. ":digipixel_" .. value, {
		description = "Digipixel",
		tiles = {"digipixel_0000.png","digipixel_0000.png", texture },

		light_source = 14,

		groups = {
			cracky = 3,
			oddly_breakable_by_hand = 3,
			not_in_creative_inventory = in_creative and 0 or 1,
		},

		drop = MOD .. ":digipixel_0000",

		digiline = {
			receptor = {},
			effector = {
				action = function(pos, node, channel, msg)
					local meta = core.get_meta(pos)

					if channel ~= meta:get_string("channel") then return end
					if type(msg) ~= "table" then return end

					for i, packet in ipairs(msg) do
						if type(packet) ~= "table" then return end
						if packet.address == nil or packet.value == nil then return end
						if packet.address == meta:get_string("address") then
							if valid_pixel_value(packet.value) then 
								core.swap_node(pos, {
									name = MOD .. ":digipixel_" .. packet.value,
								})
							end
						end
					end
				end
			}
		},

		on_construct = function(pos)
			local meta = core.get_meta(pos)
			meta:set_string("address", "")
			meta:set_string("channel", "pixel")
			meta:set_string("formspec", get_formspec( meta:get_string("address")))
		end,

		on_receive_fields = function(pos, formname, fields, sender)
			if not fields.save then return end
			local meta = core.get_meta(pos)
			meta:set_string("address", fields.address)
			meta:set_string("formspec", get_formspec(meta:get_string("address")))
		end,
	})
end

core.register_alias(
	MOD .. ":pixel",
	MOD .. ":digipixel_0000"
)

core.register_craft({
	output = MOD .. ":digipixel_0000 4",
	recipe = {
		{"default:glass", "default:glass"},
		{"default:glass", "default:glass"},
	}
})

-- Auto learner node 
-- to pragmatically set all pixel address in ajacent nodes to specific pattern

core.register_node(MOD .. ":auto_learner", {
	description = "Digipixel Auto Learner",
	tiles = {"digipixel_auto_learner.png"},

	groups = {
		cracky = 3,
		oddly_breakable_by_hand = 3,
	},

	on_construct = function(pos)
		-- Check for adjecent digipixel nodes, if only one is found, save direction and start setting addresses
		local directions = {
			{x=1,y=0,z=0},
			{x=-1,y=0,z=0},
			{x=0,y=0,z=1},
			{x=0,y=0,z=-1},
		}
		local found_nodes = {}
		for _, dir in ipairs(directions) do
			local check_pos = {
				x = pos.x + dir.x,
				y = pos.y + dir.y,
				z = pos.z + dir.z,
			}
			local node = core.get_node(check_pos)
			if node and node.name:find(MOD .. ":digipixel_") then
				table.insert(found_nodes, {pos = check_pos, dir = dir})
			end
		end

		if #found_nodes == 1 then
			local start_pos = found_nodes[1].pos
			local dir = found_nodes[1].dir

			-- Start setting addresses
			local current_pos = {x = start_pos.x, y = start_pos.y, z = start_pos.z}
			local address_value = 0
			while true do
				local node = core.get_node(current_pos)
				if not node or not node.name:find(MOD .. ":digipixel_") then
					-- If at end of node chain, scan upwards to see if screen continues
					current_pos.x = start_pos.x
					current_pos.y = current_pos.y + 1
					current_pos.z = start_pos.z
					
					node = core.get_node(current_pos)
					if not node or not node.name:find(MOD .. ":digipixel_") then
						-- End of screen
						break
					end
				end

				local meta = core.get_meta(current_pos)
				meta:set_string("address", address_value)
				meta:set_string("formspec", get_formspec(address_value))
				core.swap_node(current_pos, {name = MOD .. ":digipixel_1111"})

				-- Move to next position
				current_pos.x = current_pos.x + dir.x
				current_pos.y = current_pos.y + dir.y
				current_pos.z = current_pos.z + dir.z

				address_value = address_value + 1
			end
		end
	end,
})