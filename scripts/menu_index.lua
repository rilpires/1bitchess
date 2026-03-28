
hovered = false

function _entered_mouse()
    CURSOR:get_out()
    this:add_child(CURSOR)
    this.hovered = true
end

function _exiting_mouse()
    this.hovered = false
end

function _frame_start(delta)
    if table.getn( this:get_children() )==0 then
        this:set_modulate( Color(1,1,1,0.51) )
    else
        this:set_modulate( Color(1,1,1,1) )
    end
end

function _input(ev)
    if( this.hovered == false ) then return end

    if( ev:get_type() == InputEventType.MOUSE_BUTTON and ev:is_pressed() and not ev:is_echo() ) then
        if( ev:get_button() == 0 ) then
            this:get_parent():get_parent():_chosen_node( this )
            ev:solve()
        end
    end
end