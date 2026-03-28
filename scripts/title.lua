function _entered_tree()
    this:create_body()
    this:get_body():set_body_type( BodyType.STATIC )
    this:get_body():create_rectangle_shape( Vector2(43,15)*this:get_scale() , Vector2(0,0) )
end