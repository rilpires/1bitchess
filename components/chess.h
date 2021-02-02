#ifndef CHESS_H
#define CHESS_H

#include "core.h"
#include "chess_validator.h"

class Chess : public Component {

    REGISTER_AS_COMPONENT(Chess);

    private:
        
        chess_validator::TableState     current_state;
        std::string     current_state_fen;
        std::string     full_log;
        int             draw_reason;
        int             invalid_reason;
        bool            thinking;

    public:
        Chess();
        ~Chess();

        void            new_game( int level );
        std::string     get_current_state();
        bool            is_move_valid( std::string move );
        int             get_invalid_reason();
        void            apply_move( std::string move );
        void            start_thinking( int search_time_mseconds );
        bool            finish_thinking();
        std::string     get_current_winner();
        bool            is_draw();
        int             get_draw_reason();

        static void bind_methods();

};

#endif