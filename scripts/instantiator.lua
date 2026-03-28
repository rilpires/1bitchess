
function _entered_tree()
    this:get_body():create_rectangle_shape( Vector2(640,480) , Vector2(320,240+480) )
end

function _input(ev)
    if( this:get_scene():get_current_hovered_anchored_rect() ) then return end
    if( ev:get_type() == InputEventType.MOUSE_BUTTON and ev:is_pressed() and not ev:is_echo() ) then
        if( ev:get_button() == 0 ) then
            local spawn = NodeTemplateResource.instantiate_node(load("res/toy_piece.node"))
            spawn:set_position( Input:get_world_mouse_position() )
            this:add_child(spawn)
            spawn:get_body():create_circle_shape( 14 , Vector2(0,0) )
            local available_frame_indexes = {
                107,108,
                127,128,
                147,148,
                167,168,
                187,188,
                207,208
            }
            spawn:get_sprite():set_frame_index( available_frame_indexes[ math.random( 1 , table.getn(available_frame_indexes )) ] )
            spawn._collision_start = function(this,other)
                AUDIOPLAYER:play_sfx("rollover2")
            end
            ev:solve()
        end
    end
end

function _frame_start(delta)
    for key,child in this:get_children() do
        if( child:get_position().y > 1000 ) then
            child:queue_free()
        end
    end
end