mouse_in = false
being_dragged = false
click_in = "click1"
mouse_over = "rollover6"

function setup( this , index , char )
    this:set_z(1)
    this.index = index
    this.char = char
    this.x = math.mod( index,8 )
    this.y = math.floor( index/8 )
        
    if( this.char == string.upper( this.char ) ) then
        this.color = "white"
    else
        this.color = "black"
    end
    
    if( string.upper( char ) == "N" ) then this.unit_name = "knight" end
    if( string.upper( char ) == "R" ) then this.unit_name = "rook" end
    if( string.upper( char ) == "B" ) then this.unit_name = "bishop" end
    if( string.upper( char ) == "Q" ) then this.unit_name = "queen" end
    if( string.upper( char ) == "K" ) then this.unit_name = "king" end
    if( string.upper( char ) == "P" ) then this.unit_name = "pawn" end

    local index_table = {}
    index_table["n"] = (108 + 0*20)
    index_table["r"] = (108 + 1*20)
    index_table["b"] = (108 + 2*20)
    index_table["q"] = (108 + 3*20)
    index_table["k"] = (108 + 4*20)
    index_table["p"] = (108 + 5*20)
    index_table["N"] = (107 + 0*20)
    index_table["R"] = (107 + 1*20)
    index_table["B"] = (107 + 2*20)
    index_table["Q"] = (107 + 3*20)
    index_table["K"] = (107 + 4*20)
    index_table["P"] = (107 + 5*20)
    
    if( this.master.player_color=="white" ) then this:set_position( Vector2(16,16) + Vector2(this.x,this.y) * 32 ) end
    if( this.master.player_color=="black" ) then this:set_position( Vector2(16,16) + Vector2(this.x,7-this.y) * 32 ) end
    
    this:get_node("sprite"):get_sprite():set_frame_index( index_table[this.char] )
    this:get_patch_rect():set_offset(Vector2(-16,-16))
    
    this.master.table_units[this.color][this.unit_name] = 1 + this.master.table_units[this.color][this.unit_name]

end

function _entered_mouse()
    if( this.being_dragged == false ) 
        then AUDIOPLAYER:play_sfx(this.mouse_over) 
    end
    this.mouse_in = true
    this._frame_start = function(delta)
        local s = math.sin(20*Engine.get_uptime())
        this:get_node("sprite"):set_rotation_degrees( 10*s )
    end
end
function _exiting_mouse()
    this.mouse_in = false
    this._frame_start = nil
    if( table.getn(this:get_children())>0 ) then
        this:get_node("sprite"):set_rotation_degrees(0)
    end
end

function chess_coords_from_pos()
    local target_chess_x
    local target_chess_y
    
    local p = this:get_position()
    if( p.x < 16 )          then p.x = 16           end
    if( p.x > 7*32 + 16 )   then p.x = 7*32 + 16    end
    if( p.y < 16 )          then p.y = 16           end;
    if( p.y > 7*32 + 16 )   then p.y = 7*32 + 16    end;
    
    if this.master.player_color == "white" then
        target_chess_y = math.floor(p.y/32)
    else
        target_chess_y = 7 - math.floor(p.y/32)
    end
    target_chess_x = math.floor(p.x/32)
    return target_chess_x , target_chess_y
end

function to_long_algebric_notation(x,y)
    local first_char
    local second_char
    local char_table = {}
    local pawn_promoting = false
    char_table[0] = "a"
    char_table[1] = "b"
    char_table[2] = "c"
    char_table[3] = "d"
    char_table[4] = "e"
    char_table[5] = "f"
    char_table[6] = "g"
    char_table[7] = "h"

    if( this.unit_name == "pawn" and this.color == this.master.player_color ) then
        local promotion_target = ROOT:find_node("promotion_choice"):get_label_rect():get_text()
        local promotion_char
        if( promotion_target == "Queen" ) then promotion_char = "q" end
        if( promotion_target == "Rook" ) then promotion_char = "r" end
        if( promotion_target == "Bishop" ) then promotion_char = "b" end
        if( promotion_target == "Knight" ) then promotion_char = "n" end

        if( this.color == "white" and y == 0 ) then
            return string.format( "%s%d%s", char_table[x] , 8-y , promotion_char )
        elseif( this.color == "black" and y == 7 ) then
            return string.format( "%s%d%s", char_table[x] , 8-y , promotion_char )
        end
    
    end

    return string.format( "%s%d", char_table[x] , 8-y )
    
end

function _input( input )
    if( this.mouse_in and input:get_type() == InputEventType.MOUSE_BUTTON and input:is_pressed() and input:get_button()==0 and not input:is_echo() ) then
        AUDIOPLAYER:play_sfx(this.click_in)
        this.being_dragged = true
        input:solve()
    elseif this.being_dragged and input:get_type() == InputEventType.MOUSE_MOTION then
        this:set_global_position( Input:get_world_mouse_position() )
        local target_chess_x , target_chess_y = this.chess_coords_from_pos()

        if( this.master.player_color=="white" ) then this:set_position( Vector2(16,16) + Vector2(target_chess_x , target_chess_y) * 32 ) end
        if( this.master.player_color=="black" ) then this:set_position( Vector2(16,16) + Vector2(target_chess_x , 7-target_chess_y) * 32 ) end
    
    elseif this.being_dragged and input:get_type() == InputEventType.MOUSE_BUTTON and not input:is_pressed() and input:get_button()==0 then
        
        this.being_dragged = false
        local target_chess_x , target_chess_y = this.chess_coords_from_pos()
        local source_notation = this.to_long_algebric_notation(this.x,this.y)
        local target_notation = this.to_long_algebric_notation(target_chess_x,target_chess_y)
        local target_move = string.format( "%s%s", source_notation,target_notation )
        this.target_move = target_move
        this.master:try_move( target_move )


        if( this.master.player_color=="white" ) then this:set_position( Vector2(16,16) + Vector2(this.x , this.y) * 32 ) end
        if( this.master.player_color=="black" ) then this:set_position( Vector2(16,16) + Vector2(this.x , 7-this.y) * 32 ) end
        
    end
end

