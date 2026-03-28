
index = 1
max_index = 1
master = false
sfx_rollover = "rollover1"

function _entered_tree()
    
    this.parents = this:get_parent():get_parent():get_children()

    AUDIOPLAYER:play_sfx(this.sfx_rollover)
    this.max_index = table.getn(this.parents)

    for index,parent in this.parents do
        parent.cursor = this

        -- Finding index
        if( this:get_parent() == parent ) then this.index = index end

        -- Setting mouse callbacks for parents
        parent._entered_mouse = function()
            this.cursor:get_out()
            this:add_child( this.cursor )
        end     

    end


end

function _exiting_tree()
    -- Setting mouse callbacks for parents
    for index,parent in this.parents do
        parent._entered_mouse = nil
    end
end


function _frame_start(delta)
    local s = math.sin( Engine.get_uptime() * 20 )
    this:set_position( Vector2(-36 , -4 ) + Vector2(2,0)*s )
    -- for index,parent in this.parents do
    --     if parent == this:get_parent() then
    --         parent:set_self_modulate(Color(1,1,1,1))
    --     else
    --         parent:set_self_modulate(Color(1,1,1,0.51))
    --     end
    -- end
end

function _input(ev)
    if( not this.master ) then return end
    if( this:get_visible() and ev:get_type() == InputEventType.KEY and ev:is_pressed() and not ev:is_echo() ) then
        if( ev:get_key() == KEY.UP ) then
            if( this.index > 1 ) then
                local new_parent = this:get_parent():get_parent():get_children()[this.index - 1]
                this:get_out()
                new_parent:add_child(this)
                ev:solve()
            end
        end

        if( ev:get_key() == KEY.DOWN ) then
            if( this.index < this.max_index ) then
                local new_parent = this:get_parent():get_parent():get_children()[this.index + 1]
                this:get_out()
                new_parent:add_child(this)
                ev:solve()
            end
        end

        if( ev:get_key() == KEY.ENTER ) then
            this.master:_chosen_node( this:get_parent() )
            ev:solve()
        end

    elseif ( ev:get_type() == InputEventType.MOUSE_BUTTON and ev:is_pressed() and not ev:is_echo() and ev:get_button() == 0 ) then
        local current_hovered_rect = this:get_scene():get_current_hovered_anchored_rect()
        if( current_hovered_rect and current_hovered_rect:get_node() == this:get_parent() ) then
            
            this.master:_chosen_node( this:get_parent() )

            ev:solve()
        end
    end

end