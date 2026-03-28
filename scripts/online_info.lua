function _entered_tree()
    this:set_visible(false)
    this.cursor = this:get_scene():get_root_node():find_node("cursor")
end

function _frame_start( delta )
    this:set_visible( this.cursor:get_parent():get_name() == "online" )
end