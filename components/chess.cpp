#include "chess.h"
#include "chess_validator.h"


#include <unistd.h>
#include <cstdio>

static const size_t buffer_size = (1<<16);
static char buffer[ buffer_size ];
static int parent_to_child_pipe[2];
static int child_to_parent_pipe[2];
    

Chess::Chess(){
    thinking = false;

    SAUCER_ASSERT( pipe(parent_to_child_pipe)==0 , "Couldn't create UNIX pipe" );
    SAUCER_ASSERT( pipe(child_to_parent_pipe)==0 , "Couldn't create UNIX pipe" );
    int fork_ret = fork();
    if( fork_ret>0 ){
        // Parent process
        close(parent_to_child_pipe[0]);
        close(child_to_parent_pipe[1]);
        read( child_to_parent_pipe[0] , buffer , buffer_size );

    } else if ( fork_ret== 0 ){
        // Child process
        saucer_print("initializing chess2");
        char* argv[] = { "./stockfish_20090216_x64" , 0 };
        dup2( child_to_parent_pipe[1] , STDOUT_FILENO );
        dup2( parent_to_child_pipe[0] , STDIN_FILENO );
        close( parent_to_child_pipe[0] );
        close( parent_to_child_pipe[1] );
        close( child_to_parent_pipe[0] );
        close( child_to_parent_pipe[1] );
        execv( "./stockfish_12_linux_x64/stockfish_20090216_x64" , argv );
    }
    else saucer_err("fork failed");
}
Chess::~Chess(){

}
void            Chess::new_game( int level ){
    if( level > 20 ) level = 20;
    if( level < 0 ) level = 0;
    current_state_fen = "r3kb1r/pp3pp1/2n5/4p1pn/3P4/QPBP4/P1RP1q1P/R1B4K w - - 0 17";
    chess_validator::get_table_state( current_state_fen.c_str() , &current_state );
    std::string send_str = "setoption name Skill Level value " + std::to_string(level) + "\n";
    write( parent_to_child_pipe[1] , send_str.c_str() , send_str.size()  );
}
std::string     Chess::get_current_state(){
    return current_state_fen;
}
bool            Chess::is_move_valid( std::string move ){
    invalid_reason = chess_validator::is_move_invalid( &current_state , move.c_str() );
    return invalid_reason == chess_validator::INVALID_REASON::VALID;
}
int             Chess::get_invalid_reason(){
    return invalid_reason;
}
void            Chess::apply_move( std::string move ){
    if( is_move_valid(move) ){
        std::string old_state = current_state_fen;

        current_state = chess_validator::apply_move( &current_state , move.c_str() );
        current_state_fen = chess_validator::to_fen_string(&current_state);

        #ifdef DEBUG
        std::fstream fs;
        fs.open("stockfish_log.txt",std::fstream::app);
        fs << "__halfmove__" << std::endl;
        fs << old_state << " ---> " << move << " ---> " << current_state_fen << std::endl;
        fs.close();
        #endif

    }
    else saucer_err("Trying to apply a invalid move!?" , current_state_fen , "->" , move );
}
void            Chess::start_thinking( int search_time_mseconds ){
    SAUCER_ASSERT( thinking == false , "Can't start thinking while thinking already!" );
    thinking = true;
    
    // saucer_print("IA: I'll start to think about " , current_state );
    
    std::string send_str1 = "position fen " + current_state_fen + " \n";
    int write1_ret = write( parent_to_child_pipe[1] , send_str1.c_str() , send_str1.size() );

    std::string send_str2 = "go movetime " + std::to_string(search_time_mseconds) + " \n";
    int write2_ret = write( parent_to_child_pipe[1] , send_str2.c_str() , send_str2.size() );

    if( write1_ret < 0 || write2_ret < 0 ) saucer_err("write failed");
}
bool            Chess::finish_thinking(){
    if( !thinking ) return false;
    full_log.clear();
    size_t n_read = buffer_size;
    while( n_read == buffer_size){
        n_read = read(child_to_parent_pipe[0],buffer,buffer_size);
        full_log += buffer;
    }

    size_t bestmove_pos = full_log.find("bestmove");
    if( bestmove_pos != std::string::npos ){
        std::string bestmove_line = full_log.substr( bestmove_pos  );
        size_t move_begin = bestmove_line.find(' ');
        size_t move_end  = bestmove_line.find(' ',move_begin+1) - 1;
        std::string move = bestmove_line.substr(move_begin+1,move_end-move_begin);
        if( is_move_valid(move) == false ){
            saucer_err("IA trying invalid move?" )
            saucer_err(current_state_fen);
            saucer_err(move);
        } else {
            saucer_print("IA move: " , move )
            apply_move( move );
            thinking = false;
            return true;
        }
    }
    return false;
}
std::string     Chess::get_current_winner(){
    if( chess_validator::is_check_mate(&current_state) ){
        if( current_state.next_color_to_play == chess_validator::COLOR_BLACK )
            return "black";
        else return "white";
    } else return "";
}
bool            Chess::is_draw(){
    draw_reason = chess_validator::get_draw_reason(&current_state); 
    return draw_reason != chess_validator::DRAW_REASON::NO_DRAW;
}
int             Chess::get_draw_reason(){
    return draw_reason;
}
void            Chess::bind_methods(){

    REGISTER_COMPONENT_HELPERS(Chess,"chess")

    REGISTER_LUA_CONSTANT(ChessInvalidReason, VALID,                chess_validator::VALID );
    REGISTER_LUA_CONSTANT(ChessInvalidReason, INVALID_FEN_STRING,   chess_validator::INVALID_FEN_STRING ); 
    REGISTER_LUA_CONSTANT(ChessInvalidReason, NOT_PLAYER_TURN,      chess_validator::NOT_PLAYER_TURN ); 
    REGISTER_LUA_CONSTANT(ChessInvalidReason, NO_UNIT,              chess_validator::NO_UNIT ); 
    REGISTER_LUA_CONSTANT(ChessInvalidReason, SAME_PLACE,           chess_validator::SAME_PLACE ); 
    REGISTER_LUA_CONSTANT(ChessInvalidReason, CAPTURING_SAME_COLOR, chess_validator::CAPTURING_SAME_COLOR ); 
    REGISTER_LUA_CONSTANT(ChessInvalidReason, INVALID_UNIT_MOVE,    chess_validator::INVALID_UNIT_MOVE ); 
    REGISTER_LUA_CONSTANT(ChessInvalidReason, KING_IN_CHECK,        chess_validator::KING_IN_CHECK ); 

    REGISTER_LUA_CONSTANT(ChessDrawReason, NO_DRAW,                chess_validator::NO_DRAW );
    REGISTER_LUA_CONSTANT(ChessDrawReason, STALEMATE,              chess_validator::STALEMATE );    
    REGISTER_LUA_CONSTANT(ChessDrawReason, INSUFFICIENT_MATERIAL,  chess_validator::INSUFFICIENT_MATERIAL );                
    REGISTER_LUA_CONSTANT(ChessDrawReason, SEVENTYFIVE_MOVES,      chess_validator::SEVENTYFIVE_MOVES );            



    REGISTER_LUA_MEMBER_FUNCTION( Chess , new_game );
    REGISTER_LUA_MEMBER_FUNCTION( Chess , get_current_state );
    REGISTER_LUA_MEMBER_FUNCTION( Chess , is_move_valid );
    REGISTER_LUA_MEMBER_FUNCTION( Chess , get_invalid_reason );
    REGISTER_LUA_MEMBER_FUNCTION( Chess , apply_move );
    REGISTER_LUA_MEMBER_FUNCTION( Chess , start_thinking );
    REGISTER_LUA_MEMBER_FUNCTION( Chess , finish_thinking );
    REGISTER_LUA_MEMBER_FUNCTION( Chess , get_current_winner );
    REGISTER_LUA_MEMBER_FUNCTION( Chess , is_draw );
    REGISTER_LUA_MEMBER_FUNCTION( Chess , get_draw_reason );

}
