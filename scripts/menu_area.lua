ia_level = 10

function _entered_tree()
    this.dialog_node = NodeTemplateResource.instantiate_node( load("res/dialog.node") )
    this.dialog_node:get_patch_rect():set_rect_size( Vector2(335,135) )
    this.dialog_node:set_position( Vector2(281,256) )
    this.dialog_node.texts = {
        "Hello! I hope this can be a gentle introduction in chess for you, as it is being for me",
        "Have no fear of losing: you will. But no one will know.",
        "Play against easy or challenging A.I. , or even a random difficulty (you will only know in the end)"
    }
    this.dialog_node:get_out()
    this:add_child(this.dialog_node)
    this.cursor = this:find_node("cursor")
    this.cursor.master = this
    
    this:find_node("ia_menu"):set_visible(false)
end

function _frame_start(delta)
    local s = string.format( "Level: %d / 20", this.ia_level )
    local ratio = this.ia_level / 20
    ratio = math.pow(ratio,0.5)
    this:find_node("level"):get_label_rect():set_text( s )
    this:find_node("level"):set_self_modulate( Color( ratio , 1-ratio , 0 , 1 ) )
end

function _chosen_node(this,node)
    if( node:get_name() == "ia" ) then

        this.cursor:get_out()
        this:find_node("ia_menu"):set_visible(true )
        this:find_node("ia_menu"):get_children()[1]:add_child(this.cursor)

    elseif node:get_name() == "online" then
        --
    elseif node:get_name() == "exit" then
        ROOT:EXIT()
    elseif node:get_name() == "back" then
        this.cursor:get_out()
        this:find_node("ia_menu"):set_visible(false)
        this:find_node("menu"):get_children()[1]:add_child(this.cursor)
    elseif node:get_name() == "harder" then
        this.ia_level = math.min( 20 , this.ia_level + 1 )
    elseif node:get_name() == "easier" then
        this.ia_level = math.max( 1 ,  this.ia_level - 1 )
    elseif node:get_name() == "Start" then
        ROOT:LOAD_AI_GAME(1,"white")
    end
        
end