function _entered_tree()
    ROOT = this
    this:find_node("upbar"):get_node("exit_button").on_press = function(button) ROOT:EXIT() end
    this:find_node("upbar"):get_node("start_screen_button").on_press = function(button) ROOT:START_SCREEN() end
    this:get_sprite():set_current_shader(load("res/shaders/1bit.glsl"));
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

function LOAD_AI_GAME(this,ai_level,player_color,time_control)
    local new_area = NodeTemplateResource.instantiate_node( load("res/game_area.node") )
    new_area:set_position(Vector2(-146,0))
    for k,v in this:get_children() do
        if not this.permanent_nodes[v:get_name()] then
            v:get_out()
            v:queue_free()
        end
    end
    new_area.player_color = player_color
    new_area.time_control = time_control
    new_area.skill_level = ai_level
    this:add_child( new_area )

end

