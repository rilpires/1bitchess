function _entered_tree()
    ROOT = this
    this:find_node("upbar"):get_node("exit_button").on_press = function(button) ROOT:EXIT() end
    this:find_node("upbar"):get_node("start_screen_button").on_press = function(button) ROOT:START_SCREEN() end
end

function EXIT(this)
    Engine.exit()
end


permanent_nodes = { upbar=true , Camera=true }

function START_SCREEN(this)
    local new_area = NodeTemplateResource.instantiate_node( load("res/menu_area.node") )
    new_area:set_position(Vector2(0,0))
    for k,v in this:get_children() do
        if not this.permanent_nodes[v:get_name()] then
            v:queue_free()
        end
    end
    this:add_child( new_area )
end

function LOAD_AI_GAME(this,ai_level,player_color)
    local new_area = NodeTemplateResource.instantiate_node( load("res/game_area.node") )
    new_area:set_position(Vector2(0,0))
    for k,v in this:get_children() do
        if not this.permanent_nodes[v:get_name()] then
            v:queue_free()
        end
    end
    this:add_child( new_area )

end

