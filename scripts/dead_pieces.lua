
last_state_read = false
max_dead_piece_x = 150

function _entered_tree()
    for k,v in this:get_children() do
        v:queue_free()
    end
end

function _frame_start(delta)
    if( this:get_parent().last_fen_state ~= this.last_state_read ) then
        this.last_state_read = this:get_parent().last_fen_state
        

        local owner_color = false

        if this:get_name() == "dead_player_pieces" then owner_color = this:get_parent().player_color end
        if this:get_name() == "dead_opponent_pieces" then owner_color = this:get_parent().opponent_color end

        local player_units_table = this:get_parent().table_units[ owner_color ]
        local dead_nodes = {}
        for i = 1 , 1 - player_units_table["queen"] do
            table.insert( dead_nodes, this.create_sprite_node("queen",owner_color) )
        end
        for i = 1 , 2 - player_units_table["rook"] do
            table.insert( dead_nodes, this.create_sprite_node("rook",owner_color) )
        end
        for i = 1 , 2 - player_units_table["knight"] do
            table.insert( dead_nodes, this.create_sprite_node("knight",owner_color) )
        end
        for i = 1 , 2 - player_units_table["bishop"] do
            table.insert( dead_nodes, this.create_sprite_node("bishop",owner_color) )
        end
        for i = 1 , 1 - player_units_table["king"] do
            table.insert( dead_nodes, this.create_sprite_node("king",owner_color) )
        end
        for i = 1 , 8 - player_units_table["pawn"] do
            table.insert( dead_nodes, this.create_sprite_node("pawn",owner_color) )
        end

        for k,v in this:get_children() do
            v:get_out()
            v:queue_free()
        end
        local dead_nodes_count = table.getn(dead_nodes)
        for k,v in dead_nodes do
            local x = k * this.max_dead_piece_x / (dead_nodes_count+1)
            this:add_child(v)
            v:set_position( Vector2(x,0) )
        end

    end
end

function create_sprite_node( unit_name , unit_color )

    local base_index_table = {}
    base_index_table["knight"] = (0*20)
    base_index_table["rook"] = (1*20)
    base_index_table["bishop"] = (2*20)
    base_index_table["queen"] = (3*20)
    base_index_table["king"] = (4*20)
    base_index_table["pawn"] = (5*20)

    local ret = SceneNode.new()
    ret:create_sprite()
    ret:get_sprite():set_texture( load("res/chess.png") )
    ret:get_sprite():set_h_frames(20)
    ret:get_sprite():set_v_frames(15)
    if( unit_color == "white" ) then ret:get_sprite():set_frame_index( base_index_table[unit_name] + 107 ) end
    if( unit_color == "black" ) then ret:get_sprite():set_frame_index( base_index_table[unit_name] + 108 ) end
    return ret
end