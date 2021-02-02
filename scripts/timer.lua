
function _entered_tree()
    
end

last_text = ""
function set_seconds(this,new_val)
    local minutes = math.floor(new_val/60)
    local seconds = math.mod(new_val,60)
    local format = string.format( "%d:%02d", minutes , seconds )
    if( format ~= this.last_text ) then
        this:get_node("label"):get_label_rect():set_text(format)
    end
end
