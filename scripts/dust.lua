lifetime = 0


function _entered_tree()
    this.dir = Vector2(0,1):rotated( this.angle )
    this.initial_position = this:get_position()
    this.delta_angle = math.random(-180,180)
    this:create_sprite()
    this:get_sprite():set_texture( load("res/chess.png") )
    this:get_sprite():set_h_frames(20)
    this:get_sprite():set_v_frames(20)
    this:get_sprite():set_frame_index(3)
    this:get_sprite():set_centralized(true)
    this:set_z(1)
end

function _frame_start(delta)
    this.lifetime = this.lifetime + delta
    this:set_visible( not this:get_visible() )
    this:set_position( this:get_position()*0.7 + (this.initial_position+this.dir*this.distance)*0.3 )
    this:set_rotation_degrees( this:get_rotation_degrees()*0.5 + this.delta_angle*0.5 )
    if( this.lifetime > 0.5 ) then 
        this:queue_free() 
    end;
end
