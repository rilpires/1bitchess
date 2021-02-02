mouse_in = false
being_dragged = false

function setup( this , index , char )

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
    
    this:set_position( Vector2(16,16) + Vector2(this.x,this.y) * 32 )
    this:get_node("sprite"):get_sprite():set_frame_index( index_table[this.char] )
    this:get_patch_rect():set_offset(Vector2(-16,-16))
    
    this.master.table_units[this.color][this.unit_name] = 1 + this.master.table_units[this.color][this.unit_name]

end

function _entered_mouse()
    this.mouse_in = true
    this._frame_start = function(delta)
        local s = math.sin(2000*Engine.get_uptime())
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
    local p = this:get_position()
    if( p.x < 16 )          then p.x = 16           end
    if( p.x > 7*32 + 16 )   then p.x = 7*32 + 16    end
    if( p.y < 16 )          then p.y = 16           end;
    if( p.y > 7*32 + 16 )   then p.y = 7*32 + 16    end;
    local target_chess_x = math.floor(p.x/32)
    local target_chess_y = math.floor(p.y/32)
    return target_chess_x , target_chess_y
end

function to_long_algebric_notation(x,y)
    local first_char
    local second_char
    local char_table = {}
    char_table[0] = "a"
    char_table[1] = "b"
    char_table[2] = "c"
    char_table[3] = "d"
    char_table[4] = "e"
    char_table[5] = "f"
    char_table[6] = "g"
    char_table[7] = "h"
    return string.format( "%s%d", char_table[x] , 8-y )
end

function _input( input )
    if( this.mouse_in and input:get_type() == InputEventType.MOUSE_BUTTON and input:is_pressed() and input:get_button()==0 and not input:is_echo() ) then
        this.being_dragged = true
        input:solve()
    elseif this.being_dragged and input:get_type() == InputEventType.MOUSE_MOTION then
        this:set_global_position( Input:get_world_mouse_position() )
        local target_chess_x , target_chess_y = this.chess_coords_from_pos()
        this:set_position(Vector2(target_chess_x,target_chess_y)*32 + Vector2(16,16))
    elseif this.being_dragged and input:get_type() == InputEventType.MOUSE_BUTTON and not input:is_pressed() and input:get_button()==0 then
        
        this.being_dragged = false
        local target_chess_x , target_chess_y = this.chess_coords_from_pos()
        local source_notation = this.to_long_algebric_notation(this.x,this.y)
        local target_notation = this.to_long_algebric_notation(target_chess_x,target_chess_y)
        local target_move = string.format( "%s%s", source_notation,target_notation )
        this.target_move = target_move
        this.master:try_move( target_move )
        this:set_position( Vector2(16,16) + Vector2(this.x,this.y) * 32 )
    end
end

