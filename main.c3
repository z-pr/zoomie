module main;

import raylib6;
import std::os::process, std::io, std::os, std::io::file;

const String IMG_OUTPUT = "/tmp/.zoomie.screen.png";

const String FRAG_SHADER = $embed("shader.frag");

const int FONT_SIZE   = 25;
const float ZOOM_STEP = 0.2f;
const float ZOOM_MIN  = 1.0f;

const float RADIUS_MIN  = 50.f;
const float RADIUS_STEP = 20.f;
const float DIM         = 0.5f;

alias Camera2D = rl::RLCamera2D;
alias Rectangle = rl::RLRectangle;
alias Vector2 = rl::RLVector2;
alias KbK = rl::RLKeyboardKey;

fn void take_screenshot() @inline
{
    int? exec_res = process::run({ "grim", IMG_OUTPUT }, process::SpawnOptions.INHERIT_ENV);
    if (catch exec_res)
    {
        io::printfn("error while executing grim");
        os::exit(1);
    }
}

fn void zoom_at(Camera2D* camera, Vector2 anchor, float new_zoom) @inline
{
    if (new_zoom < ZOOM_MIN) new_zoom = ZOOM_MIN;

    if (new_zoom == ZOOM_MIN) {
        camera.offset = { 0.f, 0.f };
        camera.target = { 0.f, 0.f };
        camera.zoom = new_zoom;
        return;
    }

    Vector2 world_pos = rl::get_screen_to_world2d(anchor, *camera);
    camera.offset = anchor;
    camera.target = world_pos;
    camera.zoom = new_zoom;
}

fn void main()
{
    take_screenshot();

    rl::set_config_flags(
        rl::RLConfigFlag.FULLSCREEN_MODE | rl::RLConfigFlag.WINDOW_UNDECORATED | rl::RLConfigFlag.WINDOW_TOPMOST
            | rl::RLConfigFlag.MSAA_4X_HINT
    );

    rl::init_window(0, 0, "zoomie");

    int screen_height = rl::get_screen_height();

    rl::set_target_fps(60);

    rl::RLTexture2D screenshot_texture = rl::load_texture(IMG_OUTPUT);
    if (catch file::delete(IMG_OUTPUT))
    {
        io::eprintfn("failed to delete temporary screenshot at %s", IMG_OUTPUT);
        os::exit(1);
    }
    defer rl::unload_texture(screenshot_texture);

    rl::RLShader flashlight_shader = rl::load_shader_from_memory(null, FRAG_SHADER);
    defer rl::unload_shader(flashlight_shader);

    int loc_center = flashlight_shader.get_location("center");
    int loc_radius = flashlight_shader.get_location("radius");
    int loc_dim    = flashlight_shader.get_location("dim");

    float dim = DIM;
    flashlight_shader.set_value(loc_dim, &dim, rl::RLShaderUniformDataType.FLOAT);

    bool flashlight = false;
    float radius    = 200.f;

    Camera2D camera = {
        .offset = { 0.f, 0.f },
        .target = { 0.f, 0.f },
        .zoom = ZOOM_MIN,
        .rotation = 0.0f,
    };

    rl::set_mouse_cursor(rl::RLMouseCursor.CROSSHAIR);
    defer rl::set_mouse_cursor(rl::RLMouseCursor.DEFAULT);

    while (!rl::window_should_close())
    {
        Vector2 mouse_pos = rl::get_mouse_position();

        bool shift = rl::is_key_down(KbK.LEFT_SHIFT) || rl::is_key_down(KbK.RIGHT_SHIFT);

        if (rl::is_key_pressed(KbK.F)) flashlight = !flashlight;
        if (rl::is_key_pressed(KbK.RIGHT_BRACKET)) radius += RADIUS_STEP;
        if (rl::is_key_pressed(KbK.LEFT_BRACKET)) radius -= RADIUS_STEP;
        if (radius < RADIUS_MIN) radius = RADIUS_MIN;

        float zoom = camera.zoom;
        if (rl::is_key_pressed(KbK.EQUAL)) zoom += ZOOM_STEP;

        if (rl::is_key_pressed(KbK.MINUS)) zoom -= ZOOM_STEP;

        if (zoom != camera.zoom) zoom_at(&camera, mouse_pos, zoom);

        if (rl::is_key_pressed(KbK.ZERO))
        {
            camera.offset = { 0.f, 0.f };
            camera.target = { 0.f, 0.f };
            camera.zoom = ZOOM_MIN;
        }

        bool ctrl = rl::is_key_down(
            KbK.LEFT_CONTROL
        ) || rl::is_key_down(KbK.RIGHT_CONTROL) || rl::is_key_down(KbK.CAPS_LOCK);
        if (ctrl && rl::is_mouse_button_down(rl::RLMouseButton.LEFT) && camera.zoom > 1.f)
        {
            Vector2 delta      = rl::get_mouse_delta();
            Vector2 prev_mouse = { mouse_pos.x - delta.x, mouse_pos.y - delta.y };

            Vector2 world_prev = rl::get_screen_to_world2d(prev_mouse, camera);
            Vector2 world_cur  = rl::get_screen_to_world2d(mouse_pos, camera);

            camera.target.x += world_prev.x - world_cur.x;
            camera.target.y += world_prev.y - world_cur.y;
        }

        if (flashlight)
        {
            float[2] center = { mouse_pos.x, (float)screen_height - mouse_pos.y };
            flashlight_shader.set_value(loc_center, &center, rl::RLShaderUniformDataType.VEC2);
            flashlight_shader.set_value(loc_radius, &radius, rl::RLShaderUniformDataType.FLOAT);
        }

        rl::begin_drawing();
        rl::clear_background(rl::BLACK);


        {
            rl::begin_mode2d(camera);
            if (flashlight) rl::begin_shader_mode(flashlight_shader);
            rl::draw_texture(screenshot_texture, 0, 0, rl::WHITE);
            if (flashlight) rl::end_shader_mode();
            rl::end_mode2d();

            ZString zoom_txt = rl::text_format("Zoom: %.1f", camera.zoom);
            int zoom_width   = rl::measure_text(zoom_txt, FONT_SIZE);
            rl::draw_rectangle(20, 20, zoom_width + 10, 20 + 10, rl::BLACK);
            rl::draw_text(zoom_txt, 25, 25, FONT_SIZE, rl::GREEN);
        }
        rl::end_drawing();
    }
}
