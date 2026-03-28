

hovered = false;
pressed = false;

function _entered_tree()
    this:set_pressed(false)
    this:set_hovered(false)
end

function _entered_mouse()
    this:set_hovered(true)
end

function _exiting_mouse()
    this:set_hovered(false)
    this:set_pressed(false)
end

function set_pressed( this , new_val )
    if( not this.pressed and new_val and this.on_press ) then
        AUDIOPLAYER:play_sfx("rollover4")
        this:on_press()
    end
    this.pressed = new_val
    local new_margin_value = 5;
    if(this.pressed) then new_margin_value = 2; end
    if( this:get_patch_rect() ) then
        this:get_patch_rect():set_margin(0,new_margin_value);
        this:get_patch_rect():set_margin(1,new_margin_value);
        this:get_patch_rect():set_margin(2,new_margin_value);
        this:get_patch_rect():set_margin(3,new_margin_value);
    end
end

function set_hovered( this , new_val )
    this.hovered = new_val
    if(this.hovered) then
        this:set_modulate(Color(0.7,0.7,0.7,1))
    else
        this:set_modulate(Color(1.0,1,1,1))
    end
end

function _input(ev)
    if( this.hovered and ev:get_type() == InputEventType.MOUSE_BUTTON and ev:get_button()==0 and not ev:is_echo() ) then
        this:set_pressed( ev:is_pressed() )
        ev:solve()
    end
end