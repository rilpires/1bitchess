
function _entered_tree()
    local button = this:get_node("button")
    button.master = this
    this.promotion_label_rect = this:find_node("promotion_choice"):get_label_rect()
    button.on_press = function(button)
        local current_choice = this.master.promotion_label_rect:get_text(  )
        local next_choice;
        if( current_choice == "Queen" ) then
            next_choice = "Knight"
        elseif( current_choice == "Knight" ) then
            next_choice = "Rook"
        elseif( current_choice == "Rook" ) then
            next_choice = "Bishop"
        elseif( current_choice == "Bishop" ) then
            next_choice = "Queen"
        end 
        this.master.promotion_label_rect:set_text( next_choice ) 
    end
end