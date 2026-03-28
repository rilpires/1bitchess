child_count = 6
childs = {}
SFX = {}
last_child = 1

function _entered_tree( )
    AUDIOPLAYER = this
    for i = 1 , this.child_count do
        local new_child = SceneNode.new()
        new_child:create_stream_player();
        this:add_child(new_child)
        this.childs[i] = new_child
    end
end

function play_sfx( this , sfx_name )
    if not this.SFX[sfx_name] then
        local s = string.format( "res/sounds/kenney_uiaudio/Audio/%s.ogg" , sfx_name )
        this.SFX[sfx_name] = load( s )
    end


    this.last_child = 1 + math.mod( this.last_child , this.child_count )
    this.childs[ this.last_child ]:get_stream_player():set_audio_resource( this.SFX[sfx_name] )
    this.childs[ this.last_child ]:get_stream_player():play()

end