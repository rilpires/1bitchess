
texts = {
    "Oi chapa","Tudo bem?"
}
current_text = 1;
lifetime = 0
seconds_by_letter = 0.025;
enter_centered = false
options = false
vanish_clicking_outside = false

function _entered_tree()
    this.label_rect = this:get_node("text"):get_label_rect();
    this:change_text_index(1)
    local b = this:get_node("button")
    
    if( this.enter_centered ) then
        this:set_global_position( Engine.get_viewport_size()*0.5 - this:get_patch_rect():get_rect_size()*0.5 )
    end

    if this.options then
        local button_nodes = {}
        local total_button_width = 0
        local available_width = this:get_patch_rect():get_rect_size().x
        for key,option_text in this.options do
            local new_button = b:duplicate()
            new_button.master = this
            new_button:get_node("label"):get_label_rect():set_text(option_text)
            
            local new_button_size = new_button:get_patch_rect():get_rect_size( )
            new_button_size.x = 30 + 10*string.len(option_text)
            total_button_width = total_button_width + new_button_size.x
            new_button:get_patch_rect():set_rect_size( new_button_size )
            
            new_button.on_press = function(button)
                button.master:on_answer(button:get_node("label"):get_label_rect():get_text())
            end
            table.insert(button_nodes,new_button)
            this:add_child(new_button)
        end
        
        local x = (available_width - total_button_width) / (1+table.getn(button_nodes))
        for index,button_node in button_nodes do
            button_node:set_position( Vector2( x ,  button_node:get_position().y) )
            x = x + (available_width - total_button_width) / (1+table.getn(button_nodes)) + button_node:get_patch_rect():get_rect_size().x
        end

        b:get_out()
        b:queue_free()
    else
        b.master = this
        b.on_press = function(button) 
            if ( button.master.current_text == table.getn( button.master.texts ) ) then
                button.master:queue_free()
            else
                button.master:change_text_index( button.master.current_text + 1 )
            end
        end
    end
end

function on_answer(this,answer)
    if( this[answer] ) then
        this[answer](this) 
    end
end

function _frame_start(delta)
    this.lifetime = this.lifetime + delta
    this.label_rect:set_percent_visible( this.lifetime / (this.total_size * this.seconds_by_letter) )
end

function change_text_index( this , new_val)
    this.current_text = new_val
    this.lifetime = 0
    this.label_rect:set_text( this.texts[this.current_text] )
    this.total_size = string.len( this.label_rect:get_text() )
end

function _entered_mouse()
    this.hovered = true
end
function _exiting_mouse()
    this.hovered = false
end

function _input(ev)
    if( ev:get_type() == InputEventType.MOUSE_BUTTON ) then
        if(ev:is_pressed() and not ev:is_echo() and ev:get_button()==0) then
            if this.hovered then
                this.lifetime = 9999
                ev:solve()  
                return
            end
        end

        if( not this.hovered and this.vanish_clicking_outside ) then
            this:queue_free()
        end
    end
end