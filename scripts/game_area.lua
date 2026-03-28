
last_fen_state = false
next_finish_thinking = 999999
player_color = "white"
opponent_color = "black"
current_color_to_play = false
frame_count = 0
skill_level = 1
game_finished = false
player_left_time_sec = 111
opponent_left_time_sec = 1
time_control = true
last_engine_move = ""
table_units = { white={
                    pawn = 8,
                    knight = 2,
                    bishop = 2,
                    rook = 2,
                    queen = 1,
                    king = 1,
                },
                black={
                    pawn = 8,
                    knight = 2,
                    bishop = 2,
                    rook = 2,
                    queen = 1,
                    king = 1,
                }}



function _entered_tree()
    this.piece_template = load("res/piece.node")
    this.chess = this:get_chess()
    this.chess:new_game( this.skill_level )
    this.chess_table = this:find_node("chess_table")
    this.player_timer_node = this:find_node("player_timer")
    this.opponent_timer_node = this:find_node("opponent_timer")

    if( this.player_color == "black" ) then
        this.opponent_color = "white"
        this.think_time  = math.random( 50 , 500 )
        this.chess:start_thinking( this.think_time )
        this.next_finish_thinking = Engine.get_uptime() + 0.1 + (this.think_time)/1000
    end

end

function _setup_from_state( this ) 
    if ( this.last_fen_state ~= this.chess:get_current_state() ) then
        
        this.last_fen_state = this.chess:get_current_state()
        
        for k in this.table_units["white"] do
            this.table_units["white"][k] = 0
            this.table_units["black"][k] = 0
        end

        local part_number = 0
        for part_string in string.gfind( this.last_fen_state , "[%w/-]+" ) do
            part_number = part_number + 1
            if( part_number==1 ) then
                this.pieces_table = {};
                local map_iterator = 0;
                for char in string.gfind( part_string , "." ) do
                    if( tonumber(char)~=nil  ) then
                        map_iterator = map_iterator + tonumber(char)
                    elseif char=='/' then
                        -- nothing
                    elseif char==' ' then
                        break
                    else
                        this.pieces_table[map_iterator] = char
                        map_iterator = map_iterator+1;
                    end
                end
            end
            
            if( part_number==2 ) then
                if( part_string=="w" ) then this.current_color_to_play = "white" end
                if( part_string=="b" ) then this.current_color_to_play = "black" end
            end
            
        end


        for k,child in this.chess_table:get_children() do
            if( child:get_name() == "piece" ) then
                child:get_out()
                child:queue_free()
            end
        end

        for index,char in this.pieces_table do
            local new_piece = NodeTemplateResource.instantiate_node( this.piece_template )
            new_piece.master = this
            new_piece:setup(index,char)
            this.chess_table:add_child(new_piece)
        end

        if( this.chess:get_last_engine_move() ~= this.last_engine_move ) then
            this.last_engine_move = this.chess:get_last_engine_move()
            this:make_dusts( this.last_engine_move )
        end

    end
end

function try_move(this,move)
    if( this.current_color_to_play ~= this.player_color ) then
        CHAT:chat_log("Wait your turn!")
    else 
        if( this.chess:is_move_valid( move ) ) then
            this.chess:apply_move( move )
            this.think_time  = math.random( 500 , 2500 )
            this.chess:start_thinking( this.think_time )
            this.next_finish_thinking = Engine.get_uptime() + 0.5 + (this.think_time)/1000
            this:make_dusts( move )
        else
            local invalid_reason = this.chess:get_invalid_reason()
            local msg = ""
            if invalid_reason == ChessInvalidReason.INVALID_FEN_STRING then
                msg = ("Internal error (INVALID_FEN_STRING)")
            elseif invalid_reason == ChessInvalidReason.NOT_PLAYER_TURN then
                msg = ("You can't move other's player pieces!")
            elseif invalid_reason == ChessInvalidReason.NO_UNIT then
                msg = ("Internal error (NO_UNIT)")
            -- elseif invalid_reason == ChessInvalidReason.SAME_PLACE then
            --     msg = ("Internal error (INVALID_FEN_STRING)")
            elseif invalid_reason == ChessInvalidReason.CAPTURING_SAME_COLOR then
                msg = ("Are you trying to capture your own unit?")
            elseif invalid_reason == ChessInvalidReason.INVALID_UNIT_MOVE then
                msg = ("This unit can't move like this...")
            elseif invalid_reason == ChessInvalidReason.KING_IN_CHECK then
                msg = ("Your king will be in check!")
            end
            
            if msg ~= "" then
                local dialog_node = NodeTemplateResource.instantiate_node(load("res/dialog.node"))
                dialog_node.seconds_by_letter = 0.02;
                dialog_node.enter_centered = true
                dialog_node.texts = {msg}
                dialog_node.vanish_clicking_outside = true
                this:add_child(dialog_node)
            end

        end
    end
end

function _frame_start(delta)
    
    if this.game_finished == false then
        this:_setup_from_state()

        local winner = this.chess:get_current_winner()
        local is_draw = this.chess:is_draw()
        local time_finished = false
        if( winner == "" and this.time_control ~= "infinite") then
            if( this.opponent_left_time_sec <= 0 ) then winner = this.player_color end
            if( this.player_left_time_sec <= 0 ) then winner = this.opponent_color end
            time_finished = true
        end

        if( winner ~= "" ) then
            this.game_finished = true
            local dialog_node = NodeTemplateResource.instantiate_node( load("res/dialog.node") )
            local text = ""
            if( winner == this.player_color ) then
                if(time_finished) then
                    text = string.format( "Nice! You won by time control! A.I. Level was %d/20.", this.skill_level )
                else
                    text = string.format( "Nice! You won by checkmate! A.I. Level was %d/20.", this.skill_level )
                end
                CHAT:chat_log("Checkmate!")
            else 
                if(time_finished) then
                    text = string.format( "Oops! You lose by time control... A.I. Level was %d/20.", this.skill_level )
                else
                    text = string.format( "Oops! You lose by checkmate... A.I. Level was %d/20.", this.skill_level )
                end
                CHAT:chat_log("Checkmate!")
            end
            
            dialog_node.texts = { text }
            dialog_node.enter_centered = true
            dialog_node.options = {"Start menu","Restart","Continue"}
            dialog_node.master = this
            dialog_node:get_patch_rect():set_rect_size( dialog_node:get_patch_rect():get_rect_size() * Vector2(1.5,1) )
            dialog_node["Start menu"] = function(node) 
                ROOT:START_SCREEN()
            end
            dialog_node["Restart"] = function(node) 
                ROOT:LOAD_AI_GAME(node.master.skill_level , node.master.player_color, node.master.time_control)
            end
            dialog_node["Continue"] = function(node) 
                node:queue_free() 
            end
            this:add_child( dialog_node )
            
            -- Nullifying pieces inputs
            for index,piece in this.chess_table:get_children() do piece._input = nil end
        
        elseif ( is_draw ) then
            local draw_reason = this.chess:get_draw_reason()
            this.game_finished = true
            local dialog_node = NodeTemplateResource.instantiate_node( load("res/dialog.node") )
            local text = ""
            if( draw_reason == ChessDrawReason.STALEMATE ) then
                text = string.format("Draw! Stalemate! Also, A.I. Level was %d/20 " , this.skill_level)
            elseif( draw_reason == ChessDrawReason.INSUFFICIENT_MATERIAL ) then
                text = string.format("Draw! Insufficient material for checkmate! Also, A.I. Level was %d/20 " , this.skill_level)
            elseif( draw_reason == ChessDrawReason.SEVENTYFIVE_MOVES ) then
                text = string.format("Draw! 75 moves without pawn move or any capture! Also, A.I. Level was %d/20 " , this.skill_level)
            end
            
            dialog_node.texts = { text }
            dialog_node.enter_centered = true
            this:add_child( dialog_node )
            
            -- Nullifying pieces inputs
            for index,piece in this.chess_table:get_children() do piece._input = nil end
        else -- Game is running on
            
            if this.time_control == "infinite" then
                this.player_left_time_sec = 5999
                this.opponent_left_time_sec = 5999
            else
                if( this.current_color_to_play == this.player_color ) then
                    this.player_left_time_sec = this.player_left_time_sec - delta
                else
                    this.opponent_left_time_sec = this.opponent_left_time_sec - delta
                end
            end

            this.player_timer_node:set_seconds(   this.player_left_time_sec )
            this.opponent_timer_node:set_seconds( this.opponent_left_time_sec )
        end
    end

    if( Engine.get_uptime() > this.next_finish_thinking ) then
        if( this.chess:finish_thinking() ) then
            this.next_finish_thinking = 200000000
        -- else print("Internal error")
        end
    end


end

function make_dusts( this, algebric_move )
    AUDIOPLAYER:play_sfx("switch22")
    local base_angle = math.random(0,360)
    local x_char = string.sub( algebric_move , 3 , 3 )
    local y = 8 - string.sub( algebric_move , 4 , 4 )
    local t = {
        a = 0,
        b = 1,
        c = 2,
        d = 3,
        e = 4,
        f = 5,
        g = 6,
        h = 7 }
    local x = t[x_char]
    local base_position = Vector2(16,16) + Vector2(32,32)*Vector2(x,y)
    for i=1,4 do
        local dust_node = SceneNode.new()
        dust_node:set_position( base_position )
        dust_node:set_script( load("res/scripts/dust.lua") )
        dust_node.distance = math.random(18,22)     
        dust_node.angle = base_angle + i * 90 + math.random( -10 , 10 )
        this.chess_table:add_child( dust_node )
    end
end