minetest.register_node("bf_turtle:left", {
    description = "<",
    tiles = {"left.png"},
    groups = {cracky=3, oddly_breakable_by_hand=3},
})

minetest.register_node("bf_turtle:right", {
    description = ">",
    tiles = {"right.png"},
    groups = {cracky=3, oddly_breakable_by_hand=3},
})

minetest.register_node("bf_turtle:plus", {
    description = "+",
    tiles = {"plus.png"},
    groups = {cracky=3, oddly_breakable_by_hand=3},
})

minetest.register_node("bf_turtle:minus", {
    description = "-",
    tiles = {"minus.png"},
    groups = {cracky=3, oddly_breakable_by_hand=3},
})

minetest.register_node("bf_turtle:open", {
    description = "[",
    tiles = {"open.png"},
    groups = {cracky=3, oddly_breakable_by_hand=3},
})

minetest.register_node("bf_turtle:close", {
    description = "]",
    tiles = {"close.png"},
    groups = {cracky=3, oddly_breakable_by_hand=3},
})

minetest.register_node("bf_turtle:print", {
    description = ".",
    tiles = {"print.png"},
    groups = {cracky=3, oddly_breakable_by_hand=3},
})

local command_nodes = {
    ["bf_turtle:right"] = ">",
    ["bf_turtle:left"]  = "<",
    ["bf_turtle:plus"]  = "+",
    ["bf_turtle:minus"] = "-",
    ["bf_turtle:print"] = ".",
    ["bf_turtle:open"]  = "[",
    ["bf_turtle:close"] = "]",
}

local function move_and_execute(pos, node)
    local meta = minetest.get_meta(pos)
    local tape = minetest.deserialize(meta:get_string("array")) or {}
    local pointer = meta:get_int("pointer") or 1
    local unmatched_brackets = meta:get_int("unmatched_brackets") or 0
    local moving_back = meta:get_int("moving_back") or 0

    local dir = minetest.facedir_to_dir(node.param2)

    local below_pos = vector.add(pos, {x=0, y=-1, z=0})
    local below_node = minetest.get_node_or_nil(below_pos)
    if not below_node or not command_nodes[below_node.name] then return end
    local cmd = command_nodes[below_node.name]

    if moving_back == 1 then
        if cmd == "]" then
            unmatched_brackets = unmatched_brackets + 1
        elseif cmd == "[" then
            unmatched_brackets = unmatched_brackets - 1
        end

        if unmatched_brackets == 0 and (tape[pointer] or 0) ~= 0 then
            moving_back = 0
        else
            local prev_pos = vector.subtract(pos, dir)
            minetest.set_node(pos, {name="air"})
            minetest.set_node(prev_pos, node)

            local new_meta = minetest.get_meta(prev_pos)
            new_meta:set_string("array", minetest.serialize(tape))
            new_meta:set_int("pointer", pointer)
            new_meta:set_int("unmatched_brackets", unmatched_brackets)
            new_meta:set_int("moving_back", moving_back)

            minetest.after(0.05, function()
                move_and_execute(prev_pos, node)
            end)
            return
        end
    elseif skipping_forward == 1 then
        if cmd == "[" then
            unmatched_brackets = unmatched_brackets + 1
        elseif cmd == "]" then
            unmatched_brackets = unmatched_brackets - 1
        end

        if unmatched_brackets == 0 then
            skipping_forward = 0  -- stop skipping
        else
            local next_pos = vector.add(pos, dir)
            minetest.set_node(pos, {name="air"})
            minetest.set_node(next_pos, node)

            local new_meta = minetest.get_meta(next_pos)
            new_meta:set_string("array", minetest.serialize(tape))
            new_meta:set_int("pointer", pointer)
            new_meta:set_int("unmatched_brackets", unmatched_brackets)
            new_meta:set_int("moving_back", moving_back)
            new_meta:set_int("skipping_forward", skipping_forward)

            minetest.after(0.05, function()
                move_and_execute(next_pos, node)
            end)
            return
        end
    else
        if cmd == ">" then
            pointer = pointer + 1
            if pointer > #tape then tape[pointer] = 0 end
        elseif cmd == "<" then
            pointer = math.max(pointer - 1, 1)
        elseif cmd == "+" then
            tape[pointer] = ((tape[pointer] or 0) + 1) % 256
        elseif cmd == "-" then
            tape[pointer] = ((tape[pointer] or 0) - 1) % 256
        elseif cmd == "." then
            minetest.chat_send_all("<BF> " .. string.char(tape[pointer] or 0))
        elseif cmd == "[" then
            if (tape[pointer] or 0) == 0 then
                skipping_forward = 1
                unmatched_brackets = 1

                local next_pos = vector.add(pos, dir)
                minetest.set_node(pos, {name="air"})
                minetest.set_node(next_pos, node)

                local new_meta = minetest.get_meta(next_pos)
                new_meta:set_string("array", minetest.serialize(tape))
                new_meta:set_int("pointer", pointer)
                new_meta:set_int("unmatched_brackets", unmatched_brackets)
                new_meta:set_int("moving_back", moving_back)
                new_meta:set_int("skipping_forward", skipping_forward)

                minetest.after(0.05, function()
                    move_and_execute(next_pos, node)
                end)
                return
            end
        elseif cmd == "]" then
            if (tape[pointer] or 0) ~= 0 then
                moving_back = 1
                unmatched_brackets = 1

                local prev_pos = vector.subtract(pos, dir)
                minetest.set_node(pos, {name="air"})
                minetest.set_node(prev_pos, node)

                local new_meta = minetest.get_meta(prev_pos)
                new_meta:set_string("array", minetest.serialize(tape))
                new_meta:set_int("pointer", pointer)
                new_meta:set_int("unmatched_brackets", unmatched_brackets)
                new_meta:set_int("moving_back", moving_back)

                minetest.after(0.05, function()
                    move_and_execute(prev_pos, node)
                end)
                return
            end
        end
    end

    meta:set_string("array", minetest.serialize(tape))
    meta:set_int("pointer", pointer)
    meta:set_int("unmatched_brackets", unmatched_brackets)
    meta:set_int("moving_back", moving_back)

    local next_pos = vector.add(pos, dir)
    minetest.set_node(pos, {name="air"})
    minetest.set_node(next_pos, node)

    local new_meta = minetest.get_meta(next_pos)
    new_meta:set_string("array", minetest.serialize(tape))
    new_meta:set_int("pointer", pointer)
    new_meta:set_int("unmatched_brackets", unmatched_brackets)
    new_meta:set_int("moving_back", moving_back)

    minetest.after(0.05, function()
        move_and_execute(next_pos, node)
    end)
end



minetest.register_node("bf_turtle:turtle", {
    description = "Turtle",
    tiles = {
        "brain.png",       -- top
        "brain.png",       -- bottom
        "brain.png",       -- right
        "brain.png",       -- left
        "brain_front.png", -- back
        "brain.png",       -- front
    },
    paramtype2 = "facedir",
    groups = {cracky=3, oddly_breakable_by_hand=3},
    on_rightclick = function(pos, node, clicker, itemstack, pointed_thing)
        move_and_execute(pos, node)
    end,
    on_construct = function(pos)
        local meta = minetest.get_meta(pos)

        local byte_array = {}
        for i = 1, 255 do
            byte_array[i] = 0
        end
        meta:set_string("array", minetest.serialize(byte_array))

        meta:set_int("pointer", 1)
        meta:set_int("unmatched_brackets", 0)
        meta:set_int("moving_back", 0)
    end,
})