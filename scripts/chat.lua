
text = false

function _entered_tree()
    CHAT = this;
    log = function( txt ) CHAT:chat_log(txt) end;
    
    this.main_label_rect = this:get_node("main_area"):get_node("label"):get_label_rect();
    this.input_label_node = this:get_node("input_area"):get_node("label");
    this.input_label_rect = this.input_label_node:get_label_rect();
    this.input_label_rect:set_text("")
    this.main_label_rect:set_text("")

    this:get_node("send_button").on_press = function( this )
        if( CHAT.input_label_rect:get_text() ~= "" ) then    
            log( CHAT.input_label_rect:get_text() )
            CHAT.input_label_rect:set_text("") 
        end
    end
    
end

function chat_log( this , new_line )
    if (not this.text) then
        this.text = new_line
    else
        this.text = string.format("%s\n%s",this.text,new_line)
    end
    this.main_label_rect:set_text(this.text)
end

function _input(ev)
    if( ev:get_type() ~= InputEventType.KEY ) then return end;
    if( this.input_label_rect:is_focused() ) then
        if( ev:is_pressed() and not ev:is_echo() ) then
            if( ev:get_key() == KEY.ENTER ) then
                if( CHAT.input_label_rect:get_text() ~= "" ) then    
                    CHAT:chat_log( CHAT.input_label_rect:get_text() )
                    CHAT.input_label_rect:set_text("") 
                end
            end
        end 
    end
end