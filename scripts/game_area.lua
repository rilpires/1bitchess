
last_fen_state = false
next_finish_thinking = 999999
player_color = "white"
opponent_color = "black"
current_color_to_play = false
frame_count = 0
skill_level = 1
game_finished = false

table_units = { white={
                    pawn = 8,
                    knight = 8,
                    bishop = 8,
                    rook = 8,
                    queen = 8,
                    king = 8,
                },
                black={
                    pawn = 8,
                    knight = 8,
                    bishop = 8,
                    rook = 8,
                    queen = 8,
                    king = 8,
                }}


function _entered_tree()
    this.piece_template = load("res/piece.node")
    this.chess = this:get_chess()
    this.chess:new_game( this.skill_level )
    this.chess_table = this:find_node("chess_table")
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
            child:get_out()
            child:queue_free()
        end

        for index,char in this.pieces_table do
            local new_piece = NodeTemplateResource.instantiate_node( this.piece_template )
            new_piece.master = this
            new_piece:setup(index,char)
            this.chess_table:add_child(new_piece)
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
        else
            local invalid_reason = this.chess:get_invalid_reason()
            if invalid_reason == ChessInvalidReason.INVALID_FEN_STRING then
                CHAT:chat_log("Internal error (INVALID_FEN_STRING)")
            elseif invalid_reason == ChessInvalidReason.NOT_PLAYER_TURN then
                CHAT:chat_log("You can't move other's player pieces!")
            elseif invalid_reason == ChessInvalidReason.NO_UNIT then
                CHAT:chat_log("Internal error (NO_UNIT)")
            -- elseif invalid_reason == ChessInvalidReason.SAME_PLACE then
            --     CHAT:chat_log("Internal error (INVALID_FEN_STRING)")
            elseif invalid_reason == ChessInvalidReason.CAPTURING_SAME_COLOR then
                CHAT:chat_log("Are you trying to capture your own unit?")
            elseif invalid_reason == ChessInvalidReason.INVALID_UNIT_MOVE then
                CHAT:chat_log("This unit can't move like this...")
            elseif invalid_reason == ChessInvalidReason.KING_IN_CHECK then
                CHAT:chat_log("Your king will be in check!")
            end
        end
    end
end

function _frame_start(delta)
    this:_setup_from_state()
    
    if this.game_finished == false then
        local winner = this.chess:get_current_winner()
        local draw_reason = this.chess:is_draw()
        if( winner ~= "" ) then
            this.game_finished = true
            local dialog_node = NodeTemplateResource.instantiate_node( load("res/dialog.node") )
            local text = ""
            if( winner == player_color ) then
                text = string.format( "Nice! You won! A.I. Level was %d/20.", this.skill_level )
                CHAT:chat_log("Checkmate!")
            else 
                text = string.format( "Oops! You lose... A.I. Level was %d/20.", this.skill_level )
                CHAT:chat_log("Checkmate!")
            end
            
            dialog_node.texts = { text }
            dialog_node.enter_centered = true
            dialog_node.options = {"Start menu","Restart","Continue"}
            dialog_node:get_patch_rect():set_rect_size( dialog_node:get_patch_rect():get_rect_size() * Vector2(1.5,1) )
            dialog_node["Start menu"] = function(node) 
                ROOT:START_SCREEN()
            end
            dialog_node["Restart"] = function(node) 
                ROOT:LOAD_AI_GAME(this.skill_level , this.player_color) 
            end
            dialog_node["Continue"] = function(node) 
                node:queue_free() 
            end
            this:add_child( dialog_node )
            
            -- Nullifying pieces inputs
            for index,piece in this.chess_table:get_children() do piece._input = nil end
        
        elseif ( draw_reason ) then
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

        end
    end

    if( Engine.get_uptime() > this.next_finish_thinking ) then
        if( this.chess:finish_thinking() ) then
            this.next_finish_thinking = 200000000
        else
            print("Internal error")
        end
    end


    return

    -- if( this.table_state ) then
    --     this.table_state:pass_time( delta )
    --     if (this.player_color == CHESS.COLOR.WHITE) then
    --         this:find_node("player_timer"):set_seconds(   this.table_state.white_time )
    --         this:find_node("opponent_timer"):set_seconds( this.table_state.black_time )
    --     elseif (this.player_color == CHESS.COLOR.BLACK) then 
    --         this:find_node("player_timer"):set_seconds(   this.table_state.black_time )
    --         this:find_node("opponent_timer"):set_seconds( this.table_state.white_time )
    --     end
    -- end
end

