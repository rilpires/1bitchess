ia_level = 10
player_color = "white"
time_control = "infinite"


function _entered_tree()
    this.dialog_node = NodeTemplateResource.instantiate_node( load("res/dialog.node") )
    this.dialog_node:get_patch_rect():set_rect_size( Vector2(335,135) )
    this.dialog_node:set_position( Vector2(281,256) )
    this.dialog_node.texts = {
        "Hello! I hope this can be a gentle introduction in chess for you, as it is being for me",
        "Play against easy or challenging A.I. Be aware that, even in the lowest difficulty, it took a time for me, a totally beginner, to win a single game.",
        "Have no fear of losing: you will, but no one will know! Keep practicing!"
    }
    this.dialog_node:get_out()
    this:add_child(this.dialog_node)
    this.cursor = this:find_node("cursor")
    this.cursor.master = this
    
    this:find_node("ia_menu"):set_visible(false)
    this:_set_time_control(this.time_control)
    this:_set_player_color(this.player_color)
end

function _frame_start(delta)
    local s = string.format( "Level: %d / 20", this.ia_level )
    local ratio = this.ia_level / 20
    ratio = math.pow(ratio,0.5)
    this:find_node("level"):get_label_rect():set_text( s )
    this:find_node("level"):set_self_modulate( Color( ratio , 1-ratio , 0 , 1 ) )
end

function _set_time_control(this,new_time)
    this.time_control = new_time
    local text = ""
    if( type(new_time) == "number" ) then
        text = string.format("Time: %d min" , new_time)
    else
        text = "Time: infinite"
    end
    this:find_node("time_control"):get_label_rect():set_text( text )
end
function _set_player_color(this,new_value)
    this.player_color = new_value
    local text = string.format("Play as: %s" , this.player_color )
    this:find_node("player_color"):get_label_rect():set_text(text)
end
function _chosen_node(this,node)
    if( node:get_name() == "ia" ) then

        this.cursor:get_out()
        this:find_node("ia_menu"):set_visible(true )
        this:find_node("ia_menu"):get_children()[1]:add_child(this.cursor)

    elseif node:get_name() == "online" then
        --
    elseif node:get_name() == "time_control" then

        local text = ""    
        if( this.time_control == "infinite" ) then
            this:_set_time_control(5)
        elseif ( this.time_control == 5 ) then
            this:_set_time_control(15)
        elseif ( this.time_control == 15 ) then
            this:_set_time_control(30)
        elseif ( this.time_control == 30 ) then
            this:_set_time_control(60)
        elseif ( this.time_control == 60 ) then
            this:_set_time_control("infinite")
        end
    elseif node:get_name() == "player_color" then
        if( this.player_color == "white" ) then 
            this:_set_player_color("black")
        elseif( this.player_color == "black" ) then 
            this:_set_player_color("white") 
        end

    elseif node:get_name() == "exit" then
        ROOT:EXIT()
    elseif node:get_name() == "back" then
        this.cursor:get_out()
        this:find_node("ia_menu"):set_visible(false)
        this:find_node("menu"):get_children()[1]:add_child(this.cursor)
    elseif node:get_name() == "harder" then
        AUDIOPLAYER:play_sfx("rollover4")
        this.ia_level = math.min( 20 , this.ia_level + 1 )
    elseif node:get_name() == "easier" then
        AUDIOPLAYER:play_sfx("rollover4")
        this.ia_level = math.max( 0 ,  this.ia_level - 1 )
    elseif node:get_name() == "Start" then
        ROOT:LOAD_AI_GAME( this.ia_level , this.player_color , this.time_control)
    end
        
end