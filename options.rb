# encoding: utf-8
#==============================================================================
# ■ TROptions — Graphics, Audio, Controls, and Gameplay Options
#------------------------------------------------------------------------------
# Adds a persistent Options menu (saved to Options.ini next to Game.exe)
# accessible from both the Title Screen and the In-Game Menu.
#==============================================================================

module TROptions
  CONFIG_FILE = "Options.ini"

  DISPLAY_MODES = ["Windowed", "Borderless", "Windowed Fullscreen", "Fullscreen"]
  RESOLUTIONS = [
    ["544x416 (1x)",      544,  416],
    ["816x624 (1.5x)",    816,  624],
    ["1088x832 (2x)",    1088,  832],
    ["1280x720 (16:9)",  1280,  720],
    ["1360x1040 (2.5x)", 1360, 1040],
    ["1600x900 (16:9)",  1600,  900],
    ["1632x1248 (3x)",   1632, 1248],
    ["1920x1080 (16:9)", 1920, 1080],
    ["2560x1440 (16:9)", 2560, 1440],
    ["Fit Screen",          0,    0]
  ]
  ASPECT_MODES  = ["Keep Native", "Stretch"]
  SCALE_FILTERS = ["Smooth", "Sharp"]
  WINDOW_THEMES = [
    ["Default",  nil],
    ["Slate",    [-24, -18,  -8,   0]],
    ["Midnight", [-48, -36,  12,   0]],
    ["Crimson",  [ 24, -40, -36,   0]],
    ["Forest",   [-38,  -6, -34,   0]],
    ["Amber",    [ 20,  -4, -44,   0]]
  ]
  FONT_STYLES = [
    ["Default",       false, false, true],
    ["Bold",          true,  false, true],
    ["Shadow",        false, true,  true],
    ["Bold + Shadow", true,  true,  true],
    ["Clean",         false, false, false]
  ]
  SPEAKER_STYLES  = ["Name Box", "Header + Rule", "Default"]
  DIALOGUE_QUOTES = ["English (\"...\")", "Japanese (\u300c...\u300d)", "Off"]
  TEXT_SPEEDS   = ["Normal", "Fast", "Instant"]
  SKIP_MODES    = ["Hold", "Toggle"]
  BATTLE_SPEEDS = [
    ["0.75x", 75],
    ["1.0x", 100],
    ["1.5x", 150],
    ["2.0x", 200]
  ]

  ACTIONS = [
    [:UP,    "Move Up"],
    [:DOWN,  "Move Down"],
    [:LEFT,  "Move Left"],
    [:RIGHT, "Move Right"],
    [:C,     "Confirm / Interact"],
    [:B,     "Cancel / Menu"],
    [:A,     "Dash / Fast Battle"],
    [:L,     "Page Up"],
    [:R,     "Page Down / Hide Box"],
    [:SKIP,  "Message Skip"]
  ]

  PRESET_CLASSIC = {
    :UP    => [0x26, 0x68],
    :DOWN  => [0x28, 0x62],
    :LEFT  => [0x25, 0x64],
    :RIGHT => [0x27, 0x66],
    :C     => [0x5A, 0x0D, 0x20],
    :B     => [0x58, 0x1B, 0x60],
    :A     => [0x10],
    :L     => [0x51, 0x21],
    :R     => [0x57, 0x22],
    :SKIP  => [0x11]
  }

  PRESET_WASD = {
    :UP    => [0x57, 0x26],
    :DOWN  => [0x53, 0x28],
    :LEFT  => [0x41, 0x25],
    :RIGHT => [0x44, 0x27],
    :C     => [0x20, 0x0D, 0x46],
    :B     => [0x1B, 0x08],
    :A     => [0x10],
    :L     => [0x51, 0x21],
    :R     => [0x45, 0x22],
    :SKIP  => [0x11]
  }

  # RGSS3 built-in keyboard mappings, used to separate gamepad input from keyboard
  RGSS_DEFAULT_KB = {
    :UP    => [0x26, 0x68],
    :DOWN  => [0x28, 0x62],
    :LEFT  => [0x25, 0x64],
    :RIGHT => [0x27, 0x66],
    :C     => [0x5A, 0x0D, 0x20],
    :B     => [0x58, 0x1B, 0x2D, 0x60],
    :A     => [0x10],
    :L     => [0x51, 0x21],
    :R     => [0x57, 0x22],
    :X     => [0x41],
    :Y     => [0x53],
    :Z     => [0x44],
    :CTRL  => [0x11]
  }

  KEY_NAMES = {
    0x08 => "Backspace",
    0x09 => "Tab",
    0x0D => "Enter",
    0x10 => "Shift",
    0x11 => "Ctrl",
    0x1B => "Esc",
    0x20 => "Space",
    0x21 => "PgUp",
    0x22 => "PgDn",
    0x23 => "End",
    0x24 => "Home",
    0x25 => "Left",
    0x26 => "Up",
    0x27 => "Right",
    0x28 => "Down",
    0x2D => "Ins",
    0x2E => "Del",
    0x60 => "Num0", 0x61 => "Num1", 0x62 => "Num2", 0x63 => "Num3",
    0x64 => "Num4", 0x65 => "Num5", 0x66 => "Num6", 0x67 => "Num7",
    0x68 => "Num8", 0x69 => "Num9",
    0x6A => "Num*", 0x6B => "Num+", 0x6D => "Num-", 0x6E => "Num.", 0x6F => "Num/",
    0x72 => "F3",  0x73 => "F4",  0x74 => "F5",  0x75 => "F6",
    0x76 => "F7",  0x77 => "F8",  0x78 => "F9",  0x79 => "F10", 0x7A => "F11",
    0xBA => ";",   0xBB => "=",   0xBC => "Comma", 0xBD => "-",
    0xBE => ".",   0xBF => "/",   0xC0 => "`",
    0xDB => "[",   0xDC => "\\",  0xDD => "]",   0xDE => "'"
  }
  (0x30..0x39).each { |vk| KEY_NAMES[vk] = (vk - 0x30).to_s }
  (0x41..0x5A).each { |vk| KEY_NAMES[vk] = vk.chr }

  BINDABLE_VKS = KEY_NAMES.keys.sort
  NAME_TO_VK   = {}
  KEY_NAMES.each { |vk, name| NAME_TO_VK[name.upcase] = vk }

  PAD_CONNECTED = 0x80000000
  PAD_DIR_BITS  = {
    :UP    => 0x0001 | 0x00040000,
    :DOWN  => 0x0002 | 0x00080000,
    :LEFT  => 0x0004 | 0x00100000,
    :RIGHT => 0x0008 | 0x00200000
  }
  PAD_BTN_NAMES = {
    0x1000  => "A",
    0x2000  => "B",
    0x4000  => "X",
    0x8000  => "Y",
    0x0100  => "LB",
    0x0200  => "RB",
    0x10000 => "LT",
    0x20000 => "RT",
    0x0010  => "Start",
    0x0020  => "Back",
    0x0040  => "L3",
    0x0080  => "R3"
  }
  BINDABLE_PAD_BITS = [
    0x1000, 0x2000, 0x4000, 0x8000,
    0x0100, 0x0200, 0x10000, 0x20000,
    0x0010, 0x0020, 0x0040, 0x0080
  ]
  NAME_TO_PAD = {}
  PAD_BTN_NAMES.each { |bit, name| NAME_TO_PAD[name.upcase] = bit }

  PAD_ACTIONS = [
    [:C,          "Pad: Confirm / Interact"],
    [:B,          "Pad: Cancel / Menu"],
    [:A,          "Pad: Dash / Fast Battle"],
    [:L,          "Pad: Page Up"],
    [:R,          "Pad: Page Down / Hide"],
    [:SKIP,       "Pad: Message Skip"],
    [:OPTIONS,    "Pad: Options Menu"],
    [:FULLSCREEN, "Pad: Fullscreen"]
  ]

  PAD_PRESET_XBOX = {
    :C          => 0x1000,  # A
    :B          => 0x2000,  # B
    :A          => 0x4000,  # X
    :L          => 0x0100,  # LB
    :R          => 0x0200,  # RB
    :SKIP       => 0x20000, # RT
    :OPTIONS    => 0x0010,  # Start
    :FULLSCREEN => 0x0020   # Back
  }

  PAD_PRESET_NINTENDO = {
    :C          => 0x2000,  # B
    :B          => 0x1000,  # A
    :A          => 0x8000,  # Y
    :L          => 0x0100,  # LB
    :R          => 0x0200,  # RB
    :SKIP       => 0x20000, # RT
    :OPTIONS    => 0x0010,  # Start
    :FULLSCREEN => 0x0020   # Back
  }

  DEFAULTS = {
    :display_mode      => 0,     # 0=Windowed, 1=Borderless, 2=Windowed Fullscreen, 3=Fullscreen
    :resolution        => 0,     # index in RESOLUTIONS (0 = 640x480)
    :aspect_mode       => 0,     # 0=Keep 4:3, 1=Stretch
    :scale_filter      => 0,     # 0=Smooth (HALFTONE), 1=Sharp (COLORONCOLOR)
    :resizable_window  => true,  # WS_THICKFRAME | WS_MAXIMIZEBOX in Windowed mode
    :always_on_top     => false, # HWND_TOPMOST in Windowed / Borderless
    :brightness        => 0,     # -40..+40 step 10
    :window_opacity    => 75,    # 50..100 step 5 (75% = 192)
    :window_theme      => 0,     # index in WINDOW_THEMES
    :oled_mode         => false, # True black for near-black scenery
    :font_style        => 0,     # index in FONT_STYLES
    :speaker_style     => 0,     # 0=Name Box, 1=Header + Rule, 2=Default
    :dialogue_quotes   => 0,     # 0=English ("..."), 1=Japanese (「...」), 2=Off
    :screen_shake      => true,
    :screen_flash      => true,
    :show_fps          => false,
    :master_volume     => 100,   # 0..100 step 5
    :bgm_volume        => 100,
    :bgs_volume        => 100,
    :me_volume         => 100,
    :se_volume         => 100,
    :mute_all          => false,
    :mute_unfocused    => false,
    :always_dash       => false,
    :text_speed        => 0,     # 0=Normal, 1=Fast, 2=Instant
    :skip_mode         => 0,     # 0=Hold, 1=Toggle
    :battle_speed      => 1,     # index in BATTLE_SPEEDS (1 = 1.0x)
    :remember_command  => false
  }

  class << self
    attr_reader :data, :bindings, :pad_bindings, :window_opacity_version, :font_version
    attr_accessor :skip_toggled

    def init
      return if @initialized
      @initialized = true
      @window_opacity_version = 0
      @font_version = 0
      @skip_toggled = false
      @unfocused_muted = false
      @data = {}
      @bindings = {}
      @pad_bindings = {}
      reset_defaults_in_memory
      load
      apply_all(false)
    end

    def reset_defaults_in_memory
      DEFAULTS.each { |k, v| @data[k] = v }
      apply_preset_in_memory(PRESET_CLASSIC)
      apply_pad_preset_in_memory(PAD_PRESET_XBOX)
    end

    def apply_preset_in_memory(preset)
      @bindings = {}
      preset.each { |sym, vks| @bindings[sym] = vks.dup }
    end

    def apply_pad_preset_in_memory(preset)
      @pad_bindings = {}
      preset.each { |sym, bit| @pad_bindings[sym] = bit }
    end

    def clone_bindings(src)
      out = {}
      src.each { |sym, vks| out[sym] = vks.dup }
      out
    end

    def clamp(val, lo, hi)
      return lo if val < lo
      return hi if val > hi
      val
    end

    def [](key)
      @data[key]
    end

    def []=(key, val)
      @data[key] = val
    end

    def key_name(vk)
      KEY_NAMES[vk] || sprintf("0x%02X", vk)
    end

    def binding_label(sym)
      vks = @bindings[sym] || []
      return "Unbound" if vks.empty?
      vks.map { |vk| key_name(vk) }.join(" / ")
    end

    def tab_hint_label
      l_vk = (@bindings[:L] || [])[0]
      r_vk = (@bindings[:R] || [])[0]
      if l_vk && r_vk
        pair = "#{key_name(l_vk)}/#{key_name(r_vk)}"
        return pair if pair.length <= 9
      end
      "L/R"
    end

    def current_preset_index
      return 0 if bindings_equal?(PRESET_CLASSIC)
      return 1 if bindings_equal?(PRESET_WASD)
      2
    end

    def current_preset_name
      ["Classic", "WASD", "Custom"][current_preset_index]
    end

    def bindings_equal?(other)
      ACTIONS.all? { |sym, _| (@bindings[sym] || []) == (other[sym] || []) }
    end

    def set_preset(index)
      if index == 0
        apply_preset_in_memory(PRESET_CLASSIC)
      elsif index == 1
        apply_preset_in_memory(PRESET_WASD)
      end
      TROptions::InputHook.suppress_held_triggers if defined?(TROptions::InputHook)
      save
    end

    def rebind_primary(sym, new_vk)
      return false unless KEY_NAMES[new_vk]
      old_list = @bindings[sym] ? @bindings[sym].dup : []
      old_primary = old_list[0]

      # Resolve conflicts cleanly: remove from multi-key actions, swap single-key actions
      ACTIONS.each do |other_sym, _|
        next if other_sym == sym
        list = @bindings[other_sym]
        next unless list && list.include?(new_vk)
        if list.size > 1
          list.delete(new_vk)
        elsif old_primary && old_primary != new_vk
          @bindings[other_sym] = [old_primary]
        else
          list.delete(new_vk)
        end
      end

      new_list = [new_vk]
      old_list[1..-1].each { |vk| new_list << vk unless vk == new_vk } if old_list.size > 1
      @bindings[sym] = new_list
      save
      true
    end

    def pad_button_name(bit)
      return "Unbound" unless bit && bit != 0
      PAD_BTN_NAMES[bit] || sprintf("0x%X", bit)
    end

    def pad_binding_label(sym)
      pad_button_name(@pad_bindings[sym])
    end

    def pad_bindings_equal?(other)
      PAD_ACTIONS.all? { |sym, _| @pad_bindings[sym] == other[sym] }
    end

    def current_pad_preset_index
      return 0 if pad_bindings_equal?(PAD_PRESET_XBOX)
      return 1 if pad_bindings_equal?(PAD_PRESET_NINTENDO)
      2
    end

    def current_pad_preset_name
      ["Xbox (A=OK)", "Nintendo (B=OK)", "Custom"][current_pad_preset_index]
    end

    def set_pad_preset(index)
      if index == 0
        apply_pad_preset_in_memory(PAD_PRESET_XBOX)
      elsif index == 1
        apply_pad_preset_in_memory(PAD_PRESET_NINTENDO)
      end
      TROptions::InputHook.suppress_held_triggers if defined?(TROptions::InputHook)
      save
    end

    def rebind_pad(sym, new_bit)
      return false unless PAD_BTN_NAMES[new_bit]
      old_bit = @pad_bindings[sym]
      PAD_ACTIONS.each do |other_sym, _|
        next if other_sym == sym
        if @pad_bindings[other_sym] == new_bit
          @pad_bindings[other_sym] = old_bit
          break
        end
      end
      @pad_bindings[sym] = new_bit
      save
      true
    end

    def effective_volume(channel, raw_volume)
      return 0 if @data[:mute_all] || @unfocused_muted
      master = @data[:master_volume].to_i
      chan = case channel
             when :bgm then @data[:bgm_volume].to_i
             when :bgs then @data[:bgs_volume].to_i
             when :me  then @data[:me_volume].to_i
             when :se  then @data[:se_volume].to_i
             else 100
             end
      scaled = (raw_volume.to_i * master * chan) / 10000.0
      clamp(scaled.round, 0, 100)
    end

    def window_back_opacity
      clamp((@data[:window_opacity].to_i * 255 / 100.0).round, 0, 255)
    end

    def window_tone_override
      entry = WINDOW_THEMES[@data[:window_theme].to_i]
      return nil unless entry && entry[1]
      r, g, b, gr = entry[1]
      @cached_tone ||= Tone.new
      @cached_tone.set(r, g, b, gr)
      @cached_tone
    end

    def battle_speed_percent
      entry = BATTLE_SPEEDS[@data[:battle_speed].to_i]
      entry ? entry[1] : 100
    end

    def apply_font_style
      entry = FONT_STYLES[@data[:font_style].to_i] || FONT_STYLES[0]
      Font.default_bold    = entry[1]
      Font.default_shadow  = entry[2]
      Font.default_outline = entry[3]
      @font_version += 1
    end

    def bump_window_opacity
      @window_opacity_version += 1
    end

    def apply_audio_live
      TROptions::AudioHook.refresh_live_channels
    end

    def set_unfocused_muted(flag)
      flag = !!flag
      return if @unfocused_muted == flag
      @unfocused_muted = flag
      apply_audio_live
    end

    def apply_display(force = true)
      if @data[:display_mode] == 0 || @data[:display_mode] == 1
        @pre_fs_mode = @data[:display_mode]
      end
      if !force && @data[:display_mode] == 0 && @data[:resolution] == 0 &&
         !@data[:resizable_window] && !@data[:always_on_top]
        return
      end
      TROptions::Display.apply(
        @data[:display_mode],
        @data[:resolution],
        @data[:resizable_window],
        @data[:always_on_top]
      )
    end

    def toggle_windowed_fullscreen
      if @data[:display_mode] == 2 || @data[:display_mode] == 3
        @data[:display_mode] = (@pre_fs_mode == 1 ? 1 : 0)
      else
        @pre_fs_mode = (@data[:display_mode] == 1 ? 1 : 0)
        @data[:display_mode] = 2
      end
      apply_display(true)
      save
      if defined?(Scene_Options) && SceneManager.scene.is_a?(Scene_Options)
        SceneManager.scene.refresh_options_list
      end
    rescue Exception
      nil
    end

    def title_map_active?
      false
    end

    def start_or_title_map?
      defined?(CAO::StartMap) && SceneManager.scene.is_a?(Scene_Map) &&
        $game_map && $game_map.map_id == CAO::StartMap::START_MAP_ID
    rescue Exception
      false
    end

    def toggle_options_scene
      sc = SceneManager.scene
      return unless sc
      return if sc.respond_to?(:scene_changing?) && sc.scene_changing?
      if defined?(Scene_Options) && sc.is_a?(Scene_Options)
        Sound.play_cancel
        sc.on_options_exit
      elsif sc.is_a?(Scene_Title)
        Sound.play_ok
        Scene_Options.initial_category = :graphics
        SceneManager.call(Scene_Options)
      elsif sc.is_a?(Scene_Map)
        return if Graphics.brightness <= 0
        return if !start_or_title_map? && $game_message && $game_message.busy?
        Sound.play_ok
        Scene_Options.initial_category = :graphics
        SceneManager.call(Scene_Options)
      end
    rescue Exception
      nil
    end

    def apply_all(force_display = true)
      apply_font_style
      bump_window_opacity
      apply_audio_live
      apply_display(force_display)
      TROptions::Overlay.refresh
    end

    def reset_all
      reset_defaults_in_memory
      TROptions::InputHook.suppress_held_triggers if defined?(TROptions::InputHook)
      apply_all(true)
      save
    end

    def message_skip_active?
      if @data[:skip_mode] == 1
        !!@skip_toggled
      else
        Input.press?(:SKIP)
      end
    end

    def import_legacy_audio_vol
      return unless defined?(HZM_VXA::AudioVol)
      {
        :bgm_volume => Audio.respond_to?(:bgm_vol) ? Audio.bgm_vol : 100,
        :bgs_volume => Audio.respond_to?(:bgs_vol) ? Audio.bgs_vol : 100,
        :me_volume  => Audio.respond_to?(:me_vol)  ? Audio.me_vol  : 100,
        :se_volume  => Audio.respond_to?(:se_vol)  ? Audio.se_vol  : 100
      }.each do |k, raw|
        snapped = ((raw.to_i + 2) / 5) * 5
        @data[k] = clamp(snapped, 0, 100)
      end
    rescue Exception
      nil
    end

    def load
      unless File.exist?(CONFIG_FILE)
        import_legacy_audio_vol
        return
      end
      section = nil
      File.open(CONFIG_FILE, "r:bom|utf-8") do |f|
        f.each_line do |line|
          s = line.strip
          next if s.empty? || s.start_with?("#", ";")
          if s.start_with?("[") && s.end_with?("]")
            section = s[1..-2].strip
            next
          end
          k, v = s.split("=", 2)
          next unless k && v
          k = k.strip
          v = v.strip
          if section == "Controls"
            sym = k.upcase.to_sym
            next unless @bindings.key?(sym)
            vks = []
            v.split(",").each do |tok|
              t = tok.strip.upcase
              vk = NAME_TO_VK[t]
              if !vk && t =~ /\A0X([0-9A-F]+)\z/
                vk = $1.to_i(16)
              elsif !vk && t =~ /\A\d+\z/
                vk = t.to_i
              end
              vks << vk if vk && KEY_NAMES[vk] && !vks.include?(vk)
            end
            @bindings[sym] = vks unless vks.empty?
          elsif section == "Gamepad"
            sym = k.upcase.to_sym
            next unless @pad_bindings.key?(sym)
            t = v.strip.upcase
            bit = NAME_TO_PAD[t]
            if !bit && t =~ /\A0X([0-9A-F]+)\z/
              bit = $1.to_i(16)
            elsif !bit && t =~ /\A\d+\z/
              bit = t.to_i
            end
            @pad_bindings[sym] = bit if bit && PAD_BTN_NAMES[bit]
          else
            sym = k.to_sym
            next unless DEFAULTS.key?(sym)
            default_val = DEFAULTS[sym]
            if default_val == true || default_val == false
              @data[sym] = (v.downcase == "true" || v == "1")
            else
              @data[sym] = sanitize_int(sym, v.to_i)
            end
          end
        end
      end
    rescue Exception
      reset_defaults_in_memory
    end

    def sanitize_int(sym, val)
      case sym
      when :display_mode   then clamp(val, 0, DISPLAY_MODES.size - 1)
      when :resolution     then clamp(val, 0, RESOLUTIONS.size - 1)
      when :aspect_mode    then clamp(val, 0, ASPECT_MODES.size - 1)
      when :scale_filter   then clamp(val, 0, SCALE_FILTERS.size - 1)
      when :brightness     then clamp((val / 10) * 10, -40, 40)
      when :window_opacity then clamp((val / 5) * 5, 50, 100)
      when :window_theme   then clamp(val, 0, WINDOW_THEMES.size - 1)
      when :font_style     then clamp(val, 0, FONT_STYLES.size - 1)
      when :speaker_style   then clamp(val, 0, SPEAKER_STYLES.size - 1)
      when :dialogue_quotes then clamp(val, 0, DIALOGUE_QUOTES.size - 1)
      when :master_volume, :bgm_volume, :bgs_volume, :me_volume, :se_volume
        clamp((val / 5) * 5, 0, 100)
      when :text_speed     then clamp(val, 0, TEXT_SPEEDS.size - 1)
      when :skip_mode      then clamp(val, 0, SKIP_MODES.size - 1)
      when :battle_speed   then clamp(val, 0, BATTLE_SPEEDS.size - 1)
      else val
      end
    end

    def save
      lines = []
      lines << "# Tenka Ran - Enhancement Patch Options"
      lines << ""
      lines << "[Graphics]"
      [:display_mode, :resolution, :aspect_mode, :scale_filter,
       :resizable_window, :always_on_top, :brightness, :window_opacity,
       :window_theme, :oled_mode, :font_style, :speaker_style, :dialogue_quotes,
       :screen_shake, :screen_flash, :show_fps].each do |k|
        lines << "#{k}=#{@data[k]}"
      end
      lines << ""
      lines << "[Audio]"
      [:master_volume, :bgm_volume, :bgs_volume, :me_volume, :se_volume,
       :mute_all, :mute_unfocused].each do |k|
        lines << "#{k}=#{@data[k]}"
      end
      lines << ""
      lines << "[Gameplay]"
      [:always_dash, :text_speed, :skip_mode, :battle_speed, :remember_command].each do |k|
        lines << "#{k}=#{@data[k]}"
      end
      lines << ""
      lines << "[Controls]"
      ACTIONS.each do |sym, _|
        names = (@bindings[sym] || []).map { |vk| key_name(vk) }
        lines << "#{sym}=#{names.join(",")}"
      end
      lines << ""
      lines << "[Gamepad]"
      PAD_ACTIONS.each do |sym, _|
        lines << "#{sym}=#{pad_button_name(@pad_bindings[sym])}"
      end
      tmp = "#{CONFIG_FILE}.tmp"
      File.open(tmp, "w:utf-8") { |f| f.write(lines.join("\n") + "\n") }
      mfe = Win32.api("kernel32", "MoveFileExA", ["p", "p", "L"], "L")
      if mfe && mfe.call(tmp, CONFIG_FILE, 1) != 0
        return
      end
      File.rename(tmp, CONFIG_FILE)
    rescue Exception
      begin
        File.delete("#{CONFIG_FILE}.tmp") if File.exist?("#{CONFIG_FILE}.tmp")
      rescue Exception
        nil
      end
      nil
    end
  end

  #----------------------------------------------------------------------------
  # Win32API helpers for Window, Focus, and Keyboard polling
  #----------------------------------------------------------------------------
  module Win32
    GWL_STYLE          = -16
    GWL_EXSTYLE        = -20
    GCL_HBRBACKGROUND  = -10
    BLACK_BRUSH        = 4
    WS_POPUP           = 0x80000000
    WS_CHILD           = 0x40000000
    WS_VISIBLE         = 0x10000000
    WS_DISABLED        = 0x08000000
    WS_CLIPCHILDREN    = 0x02000000
    WS_CAPTION         = 0x00C00000
    WS_THICKFRAME      = 0x00040000
    WS_MAXIMIZEBOX     = 0x00010000
    SWP_NOSIZE         = 0x0001
    SWP_NOMOVE         = 0x0002
    SWP_NOACTIVATE     = 0x0010
    SWP_FRAMECHANGED   = 0x0020
    SWP_SHOWWINDOW     = 0x0040
    HWND_TOP           = 0
    HWND_TOPMOST       = -1
    HWND_NOTOPMOST     = -2
    SPI_GETWORKAREA    = 0x0030
    SM_CXSCREEN        = 0
    SM_CYSCREEN        = 1
    MONITOR_DEFAULTTONEAREST = 2
    KEYEVENTF_KEYUP    = 0x0002

    def self.api(dll, name, args, ret)
      @apis ||= {}
      key = "#{dll}:#{name}"
      return @apis[key] if @apis.key?(key)
      @apis[key] = Win32API.new(dll, name, args, ret)
    rescue Exception
      @apis[key] = nil
    end

    def self.get_current_pid
      fn = api("kernel32", "GetCurrentProcessId", [], "L")
      fn ? fn.call : 0
    end

    def self.hwnd
      if @hwnd && @hwnd != 0
        is_win = api("user32", "IsWindow", ["L"], "L")
        return @hwnd if is_win && is_win.call(@hwnd) != 0
        @hwnd = nil
      end
      find_ex = api("user32", "FindWindowExA", ["L", "L", "p", "L"], "L")
      get_tid = api("user32", "GetWindowThreadProcessId", ["L", "p"], "L")
      my_pid = get_current_pid
      if find_ex && get_tid && my_pid != 0
        cur = 0
        pid_buf = [0].pack("L")
        32.times do
          cur = find_ex.call(0, cur, "RGSS Player", 0)
          break if cur == 0
          get_tid.call(cur, pid_buf)
          if pid_buf.unpack("L")[0] == my_pid
            @hwnd = cur
            return @hwnd
          end
        end
      end
      find_w = api("user32", "FindWindowA", ["p", "L"], "L")
      @hwnd = find_w ? find_w.call("RGSS Player", 0) : 0
      @hwnd
    rescue Exception
      0
    end

    def self.window_focused?
      h = hwnd
      return true if !h || h == 0
      fg = api("user32", "GetForegroundWindow", [], "L")
      return true unless fg
      cur = fg.call
      return true if cur == 0 || cur == h
      get_tid = api("user32", "GetWindowThreadProcessId", ["L", "p"], "L")
      my_pid = get_current_pid
      if get_tid && my_pid != 0
        pid_buf = [0].pack("L")
        get_tid.call(cur, pid_buf)
        return true if pid_buf.unpack("L")[0] == my_pid
      end
      false
    rescue Exception
      true
    end

    def self.key_state(vk)
      fn = api("user32", "GetAsyncKeyState", ["i"], "i")
      return 0 unless fn
      fn.call(vk)
    rescue Exception
      0
    end

    def self.key_down?(vk)
      (key_state(vk) & 0x8000) != 0
    end

    def self.gamepad_poll
      unless @gp_checked
        @gp_checked = true
        @gp_fn = Win32API.new("tr_scaler.dll", "tr_gamepad_poll", "V", "L") rescue nil
      end
      return 0 unless @gp_fn
      @gp_fn.call
    rescue Exception
      0
    end

    def self.work_area(h = nil)
      h ||= hwnd
      mfw = api("user32", "MonitorFromWindow", ["L", "L"], "L")
      gmi = api("user32", "GetMonitorInfoA", ["L", "p"], "L")
      if mfw && gmi && h && h != 0
        mon = mfw.call(h, MONITOR_DEFAULTTONEAREST)
        if mon != 0
          buf = [40, 0, 0, 0, 0, 0, 0, 0, 0, 0].pack("LllllllllL")
          if gmi.call(mon, buf) != 0
            vals = buf.unpack("LllllllllL")
            wl, wt, wr, wb = vals[5], vals[6], vals[7], vals[8]
            return [wl, wt, wr - wl, wb - wt] if wr > wl && wb > wt
          end
        end
      end
      buf = [0, 0, 0, 0].pack("l4")
      spi = api("user32", "SystemParametersInfoA", ["L", "L", "p", "L"], "L")
      if spi && spi.call(SPI_GETWORKAREA, 0, buf, 0) != 0
        l, t, r, b = buf.unpack("l4")
        return [l, t, r - l, b - t] if r > l && b > t
      end
      sm = api("user32", "GetSystemMetrics", ["i"], "i")
      w = sm ? sm.call(SM_CXSCREEN) : 1280
      h2 = sm ? sm.call(SM_CYSCREEN) : 720
      [0, 0, [w, 640].max, [h2, 480].max]
    rescue Exception
      [0, 0, 1280, 720]
    end

    def self.monitor_rect(h)
      mfw = api("user32", "MonitorFromWindow", ["L", "L"], "L")
      gmi = api("user32", "GetMonitorInfoA", ["L", "p"], "L")
      if mfw && gmi && h && h != 0
        mon = mfw.call(h, MONITOR_DEFAULTTONEAREST)
        if mon != 0
          buf = [40, 0, 0, 0, 0, 0, 0, 0, 0, 0].pack("LllllllllL")
          if gmi.call(mon, buf) != 0
            _, l, t, r, b = buf.unpack("Lllll")
            return [l, t, r - l, b - t] if r > l && b > t
          end
        end
      end
      sm = api("user32", "GetSystemMetrics", ["i"], "i")
      w = sm ? sm.call(SM_CXSCREEN) : 1280
      h2 = sm ? sm.call(SM_CYSCREEN) : 720
      [0, 0, [w, 640].max, [h2, 480].max]
    rescue Exception
      [0, 0, 1280, 720]
    end

    def self.running_under_wine?
      return @is_wine unless @is_wine.nil?
      gmh = api("kernel32", "GetModuleHandleA", ["p"], "L")
      gpa = api("kernel32", "GetProcAddress", ["L", "p"], "L")
      if gmh && gpa
        ntdll = gmh.call("ntdll.dll")
        @is_wine = (ntdll != 0 && gpa.call(ntdll, "wine_get_version") != 0)
      else
        @is_wine = false
      end
    rescue Exception
      @is_wine = false
    end

    def self.send_alt_enter
      ke = api("user32", "keybd_event", ["i", "i", "L", "L"], "v")
      return unless ke
      ke.call(0x12, 0x38, 0, 0)
      ke.call(0x0D, 0x1C, 0, 0)
      ke.call(0x0D, 0x1C, KEYEVENTF_KEYUP, 0)
      ke.call(0x12, 0x38, KEYEVENTF_KEYUP, 0)
      # Clear GetAsyncKeyState latch bits so synthetic VK_RETURN never triggers :C
      TROptions::InputHook.flush_latches
    rescue Exception
      nil
    end
  end

  #----------------------------------------------------------------------------
  # Display mode & window scaling manager
  #----------------------------------------------------------------------------
  module Display
    def self.capture_original_style(h)
      return if @orig_style
      gwl = Win32.api("user32", "GetWindowLongA", ["L", "i"], "L")
      return unless gwl
      @orig_style   = gwl.call(h, Win32::GWL_STYLE)
      @orig_exstyle = gwl.call(h, Win32::GWL_EXSTYLE)
      @native_fullscreen = false
    end

    def self.compute_client_size(res_idx, ww, wh, margin_w, margin_h)
      sw = Graphics.width
      sh = Graphics.height
      entry = RESOLUTIONS[res_idx] || RESOLUTIONS[0]
      cw, ch = entry[1], entry[2]
      max_w = [ww - margin_w, sw].max
      max_h = [wh - margin_h, sh].max
      if cw == 0 || ch == 0 # Fit Screen (native aspect inside work area)
        if max_w * sh <= max_h * sw
          cw = max_w
          ch = (cw * sh) / sw
        else
          ch = max_h
          cw = (ch * sw) / sh
        end
      elsif cw > max_w || ch > max_h
        ratio = [max_w.to_f / cw, max_h.to_f / ch].min
        cw = [(cw * ratio).to_i, sw].max
        ch = [(ch * ratio).to_i, sh].max
      end
      [cw, ch]
    end

    def self.native_fullscreen?(h = nil)
      h ||= Win32.hwnd
      return false if !h || h == 0
      return true if (@entering_native_frames || 0) > 0
      applied = @applied_mode.nil? ? 0 : @applied_mode
      gwl = Win32.api("user32", "GetWindowLongA", ["L", "i"], "L")
      return !!@native_fullscreen unless gwl
      st = gwl.call(h, Win32::GWL_STYLE)
      if applied == 0
        # Windowed mode always has WS_CAPTION; losing it means manual Alt+Enter fullscreen
        return (st & Win32::WS_CAPTION) == 0
      elsif applied == 3
        return false if Win32.running_under_wine?
        # Native fullscreen loses WS_CAPTION; regaining it means manual Alt+Enter exit
        if (st & Win32::WS_CAPTION) != 0
          @native_fullscreen = false
          return false
        end
        return true
      end
      # Modes 1 & 2 intentionally strip WS_CAPTION (WS_POPUP) and are not native fullscreen
      false
    rescue Exception
      !!@native_fullscreen
    end

    def self.pending?
      !@pending_apply.nil?
    end

    def self.update
      if (@entering_native_frames || 0) > 0
        @entering_native_frames -= 1
      end
      return unless @pending_apply
      @pending_timeout = (@pending_timeout || 20) - 1
      h = Win32.hwnd
      gwl = (h && h != 0) ? Win32.api("user32", "GetWindowLongA", ["L", "i"], "L") : nil
      caption_back = (!gwl || (gwl.call(h, Win32::GWL_STYLE) & Win32::WS_CAPTION) != 0)
      if caption_back || @pending_timeout <= 0
        @pending_settle = (@pending_settle || 2) - 1
        return if @pending_settle > 0 && @pending_timeout > 0
      else
        return
      end
      args = @pending_apply
      @pending_apply = nil
      apply_geometry(*args)
    rescue Exception
      @pending_apply = nil
    end

    def self.apply(mode, res_idx, resizable = true, topmost = false)
      h = Win32.hwnd
      return if !h || h == 0
      capture_original_style(h)
      return unless @orig_style

      @pending_apply = nil
      # Leave RGSS3 native fullscreen if actually in native fullscreen (mode 3 or manual Alt+Enter),
      # then defer geometry until RGSS3 restores WS_CAPTION (+2 settle frames) so it never overwrites SetWindowPos.
      if native_fullscreen?(h) && mode != 3
        Win32.send_alt_enter
        @native_fullscreen = false
        @entering_native_frames = 0
        @pending_apply = [mode, res_idx, resizable, topmost]
        @pending_settle = 2
        @pending_timeout = 20
        return
      end

      apply_geometry(mode, res_idx, resizable, topmost)
    rescue Exception
      nil
    end

    def self.apply_geometry(mode, res_idx, resizable = true, topmost = false)
      h = Win32.hwnd
      return if !h || h == 0
      capture_original_style(h)
      return unless @orig_style

      swl = Win32.api("user32", "SetWindowLongA", ["L", "i", "L"], "L")
      swp = Win32.api("user32", "SetWindowPos", ["L", "L", "i", "i", "i", "i", "L"], "L")
      adj = Win32.api("user32", "AdjustWindowRectEx", ["p", "L", "L", "L"], "L")
      return unless swl && swp
      TROptions::Scaler.ensure_bg_black(h)

      # Clear maximized state before applying explicit Windowed / Borderless / WFS geometry
      if mode != 3
        is_zoom = Win32.api("user32", "IsZoomed", ["L"], "L")
        show_w  = Win32.api("user32", "ShowWindow", ["L", "i"], "L")
        show_w.call(h, 9) if is_zoom && show_w && is_zoom.call(h) != 0
      end

      z_order = topmost ? Win32::HWND_TOPMOST : Win32::HWND_NOTOPMOST

      case mode
      when 0 # Windowed (framed, optionally resizable)
        style = @orig_style | Win32::WS_CLIPCHILDREN
        if resizable
          style |= Win32::WS_THICKFRAME | Win32::WS_MAXIMIZEBOX
        else
          style &= ~(Win32::WS_THICKFRAME | Win32::WS_MAXIMIZEBOX)
        end
        swl.call(h, Win32::GWL_STYLE, style)
        swl.call(h, Win32::GWL_EXSTYLE, @orig_exstyle)
        wx, wy, ww, wh = Win32.work_area(h)
        cw, ch = compute_client_size(res_idx, ww, wh, 16, 48)
        outer_w, outer_h = cw, ch
        if adj
          rect = [0, 0, cw, ch].pack("l4")
          if adj.call(rect, style, 0, @orig_exstyle) != 0
            l, t, r, b = rect.unpack("l4")
            outer_w = r - l
            outer_h = b - t
          end
        end
        px = wx + [(ww - outer_w) / 2, 0].max
        py = wy + [(wh - outer_h) / 2, 0].max
        swp.call(h, z_order, px, py, outer_w, outer_h,
                 Win32::SWP_FRAMECHANGED | Win32::SWP_SHOWWINDOW)
        @applied_mode = 0
        TROptions::Scaler.mark_dirty
      when 1 # Borderless Window (frameless at chosen resolution, centered)
        swl.call(h, Win32::GWL_STYLE, Win32::WS_POPUP | Win32::WS_VISIBLE | Win32::WS_CLIPCHILDREN)
        swl.call(h, Win32::GWL_EXSTYLE, 0)
        wx, wy, ww, wh = Win32.work_area(h)
        cw, ch = compute_client_size(res_idx, ww, wh, 0, 0)
        px = wx + [(ww - cw) / 2, 0].max
        py = wy + [(wh - ch) / 2, 0].max
        swp.call(h, z_order, px, py, cw, ch,
                 Win32::SWP_FRAMECHANGED | Win32::SWP_SHOWWINDOW)
        @applied_mode = 1
        TROptions::Scaler.mark_dirty
      when 2 # Windowed Fullscreen (borderless full monitor)
        mx, my, mw, mh = Win32.monitor_rect(h)
        swl.call(h, Win32::GWL_STYLE, Win32::WS_POPUP | Win32::WS_VISIBLE | Win32::WS_CLIPCHILDREN)
        swl.call(h, Win32::GWL_EXSTYLE, 0)
        swp.call(h, z_order, mx, my, mw, mh,
                 Win32::SWP_FRAMECHANGED | Win32::SWP_SHOWWINDOW)
        @applied_mode = 2
        TROptions::Scaler.mark_dirty
      when 3 # Native RGSS3 Exclusive Fullscreen (safe topmost monitor-fill under Wine/Proton)
        if Win32.running_under_wine?
          # RGSS301.dll's Alt+Enter native fullscreen deadlocks on exit under Wine/Proton;
          # use topmost borderless monitor-fill with the GDI scaler for clean entry/exit.
          mx, my, mw, mh = Win32.monitor_rect(h)
          swl.call(h, Win32::GWL_STYLE, Win32::WS_POPUP | Win32::WS_VISIBLE | Win32::WS_CLIPCHILDREN)
          swl.call(h, Win32::GWL_EXSTYLE, 0)
          swp.call(h, Win32::HWND_TOPMOST, mx, my, mw, mh,
                   Win32::SWP_FRAMECHANGED | Win32::SWP_SHOWWINDOW)
          @native_fullscreen = false
          @applied_mode = 3
          TROptions::Scaler.mark_dirty
        else
          TROptions::Scaler.hide
          unless native_fullscreen?(h)
            swl.call(h, Win32::GWL_STYLE, @orig_style)
            swl.call(h, Win32::GWL_EXSTYLE, @orig_exstyle)
            swp.call(h, Win32::HWND_NOTOPMOST, 0, 0, 0, 0,
                     Win32::SWP_NOMOVE | Win32::SWP_NOSIZE | Win32::SWP_NOACTIVATE | Win32::SWP_FRAMECHANGED)
            Win32.send_alt_enter
            @native_fullscreen = true
            @entering_native_frames = 6
          end
          @applied_mode = 3
        end
      end
    rescue Exception
      nil
    end
  end

  #----------------------------------------------------------------------------
  # Zero-flicker child-window GDI scaler (works on Windows, Wine no3d & D3D)
  #----------------------------------------------------------------------------
  module Scaler
    SW_HIDE           = 0
    SW_SHOWNOACTIVATE = 4
    DIB_RGB_COLORS    = 0
    SRCCOPY           = 0x00CC0020
    BLACKNESS         = 0x00000042
    COLORONCOLOR      = 3
    HALFTONE          = 4

    def self.mark_dirty
      @bars_dirty = true
    end

    def self.gpu_present_fn
      return @gpu_present_fn if defined?(@gpu_present_fn)
      @gpu_present_fn = Win32.api("tr_scaler.dll", "tr_scaler_present",
                                  ["L", "L", "i", "i", "i", "i", "i", "i"], "i")
    end

    def self.gpu_hide_fn
      return @gpu_hide_fn if defined?(@gpu_hide_fn)
      @gpu_hide_fn = Win32.api("tr_scaler.dll", "tr_scaler_hide", [], "v")
    end

    def self.gpu_shutdown_fn
      return @gpu_shutdown_fn if defined?(@gpu_shutdown_fn)
      @gpu_shutdown_fn = Win32.api("tr_scaler.dll", "tr_scaler_shutdown", [], "v")
    end

    def self.shutdown
      fn = gpu_shutdown_fn
      fn.call if fn
      @gpu_active = false
    rescue Exception
      nil
    end

    def self.active?
      !!(@child_visible || @gpu_active)
    end

    def self.hide
      fade_overlay(0)
      if @gpu_active
        fn = gpu_hide_fn
        fn.call if fn
        @gpu_active = false
      end
      if @child && @child != 0 && @child_visible
        sw = Win32.api("user32", "ShowWindow", ["L", "i"], "L")
        sw.call(@child, SW_HIDE) if sw
        @child_visible = false
      end
    rescue Exception
      nil
    end

    def self.fade_sprite
      @fade_spr
    end

    def self.bitmap_pixels_addr(bmp)
      rmm = Win32.api("kernel32", "RtlMoveMemory", ["p", "L", "L"], "v")
      return 0 unless rmm
      buf = "\0" * 4
      obj_ptr = ((bmp.object_id << 1) & 0xFFFFFFFF) + 16
      rmm.call(buf, obj_ptr, 4)
      p1 = buf.unpack("L")[0]
      return 0 if p1 == 0
      rmm.call(buf, p1 + 8, 4)
      p2 = buf.unpack("L")[0]
      return 0 if p2 == 0
      rmm.call(buf, p2 + 16, 4)
      buf.unpack("L")[0]
    end

    def self.ensure_bg_black(h)
      return if @bg_black
      @bg_black = true
      scl = Win32.api("user32", "SetClassLongA", ["L", "i", "L"], "L")
      gso = Win32.api("gdi32",  "GetStockObject", ["i"], "L")
      scl.call(h, Win32::GCL_HBRBACKGROUND, gso.call(Win32::BLACK_BRUSH)) if scl && gso
    end

    def self.ensure_child(h)
      if @child && @child != 0
        is_win = Win32.api("user32", "IsWindow", ["L"], "L")
        return @child if !is_win || is_win.call(@child) != 0
        @child = nil
        @child_visible = false
      end
      gwl = Win32.api("user32", "GetWindowLongA", ["L", "i"], "L")
      swl = Win32.api("user32", "SetWindowLongA", ["L", "i", "L"], "L")
      cwe = Win32.api("user32", "CreateWindowExA", ["L", "p", "p", "L", "i", "i", "i", "i", "L", "L", "L", "L"], "L")
      return 0 unless cwe
      if gwl && swl
        st = gwl.call(h, Win32::GWL_STYLE)
        swl.call(h, Win32::GWL_STYLE, st | Win32::WS_CLIPCHILDREN) if (st & Win32::WS_CLIPCHILDREN) == 0
      end
      @child = cwe.call(0, "STATIC", "", Win32::WS_CHILD | Win32::WS_DISABLED, 0, 0, Graphics.width, Graphics.height, h, 0, 0, 0)
      @child_visible = false
      @child_w = 0
      @child_h = 0
      @bars_dirty = true
      @child
    end

    def self.present
      h = Win32.hwnd
      return if !h || h == 0
      ensure_bg_black(h)

      if TROptions::Display.pending? || TROptions::Display.native_fullscreen?(h)
        hide
        return
      end

      gcr = Win32.api("user32", "GetClientRect", ["L", "p"], "L")
      return unless gcr
      buf = [0, 0, 0, 0].pack("l4")
      return if gcr.call(h, buf) == 0
      _, _, cw, ch = buf.unpack("l4")
      sw = Graphics.width
      sh = Graphics.height
      return if cw <= 0 || ch <= 0

      if cw == sw && ch == sh
        hide
        return
      end

      # Mirror manual Graphics.brightness fades (e.g. Scene_Map#fadeout/fadein)
      # since Graphics.snap_to_bitmap does not bake Graphics.brightness.
      if Graphics.brightness <= 0
        fade_overlay(0) unless @in_explicit_fade
      else
        unless @in_explicit_fade
          if Graphics.brightness < 255
            fade_overlay(255 - Graphics.brightness)
          elsif @fade_spr && !@fade_spr.disposed? && @fade_spr.visible
            fade_overlay(0)
          end
        end
      end

      # Fast GPU-accelerated path via tr_scaler.dll (D3D9/DXVK -> OpenGL -> GDI fallback)
      gpu_fn = @gpu_failed ? nil : gpu_present_fn
      keep_i = (TROptions[:aspect_mode] == 0) ? 1 : 0
      smooth_i = (TROptions[:scale_filter] == 0) ? 1 : 0

      if Graphics.brightness <= 0
        if gpu_fn
          if gpu_fn.call(h, 0, sw, sh, cw, ch, keep_i, smooth_i) > 0
            @gpu_active = true
            return
          end
          @gpu_failed = true
          @gpu_active = false
        end
        child = ensure_child(h)
        return if !child || child == 0
        move_w = Win32.api("user32", "MoveWindow", ["L", "i", "i", "i", "i", "L"], "L")
        show_w = Win32.api("user32", "ShowWindow", ["L", "i"], "L")
        if @child_w != cw || @child_h != ch
          move_w.call(child, 0, 0, cw, ch, 0) if move_w
          @child_w = cw
          @child_h = ch
          @bars_dirty = true
        end
        if !@child_visible && show_w
          show_w.call(child, SW_SHOWNOACTIVATE)
          @child_visible = true
          @bars_dirty = true
        end
        get_dc = Win32.api("user32", "GetDC", ["L"], "L")
        rel_dc = Win32.api("user32", "ReleaseDC", ["L", "L"], "i")
        patblt = Win32.api("gdi32",  "PatBlt", ["L", "i", "i", "i", "i", "L"], "L")
        return unless get_dc && rel_dc
        hdc = get_dc.call(child)
        return if hdc == 0
        begin
          patblt.call(hdc, 0, 0, cw, ch, BLACKNESS) if patblt
        ensure
          rel_dc.call(child, hdc)
        end
        return
      end

      # Capture frame once and share across GPU path and GDI fallback
      bmp = Graphics.snap_to_bitmap
      return unless bmp
      begin
        addr = bitmap_pixels_addr(bmp)
        return if addr == 0

        if gpu_fn
          if gpu_fn.call(h, addr, sw, sh, cw, ch, keep_i, smooth_i) > 0
            @gpu_active = true
            return
          end
          @gpu_failed = true
          @gpu_active = false
        end

        child = ensure_child(h)
        return if !child || child == 0

        move_w = Win32.api("user32", "MoveWindow", ["L", "i", "i", "i", "i", "L"], "L")
        show_w = Win32.api("user32", "ShowWindow", ["L", "i"], "L")
        if @child_w != cw || @child_h != ch
          move_w.call(child, 0, 0, cw, ch, 0) if move_w
          @child_w = cw
          @child_h = ch
          @bars_dirty = true
        end
        if !@child_visible && show_w
          show_w.call(child, SW_SHOWNOACTIVATE)
          @child_visible = true
          @bars_dirty = true
        end

        get_dc = Win32.api("user32", "GetDC", ["L"], "L")
        rel_dc = Win32.api("user32", "ReleaseDC", ["L", "L"], "i")
        patblt = Win32.api("gdi32",  "PatBlt", ["L", "i", "i", "i", "i", "L"], "L")
        ssbm   = Win32.api("gdi32",  "SetStretchBltMode", ["L", "i"], "i")
        sbo    = Win32.api("gdi32",  "SetBrushOrgEx", ["L", "i", "i", "L"], "L")
        sdib   = Win32.api("gdi32",  "StretchDIBits", ["L", "i", "i", "i", "i", "i", "i", "i", "i", "L", "p", "L", "L"], "i")
        return unless get_dc && rel_dc && sdib

        hdc = get_dc.call(child)
        return if hdc == 0
        begin
          keep_aspect = (TROptions[:aspect_mode] == 0)
          if keep_aspect
            if cw * sh <= ch * sw
              dw = cw
              dh = (cw * sh) / sw
            else
              dh = ch
              dw = (ch * sw) / sh
            end
            dx = (cw - dw) / 2
            dy = (ch - dh) / 2
          else
            dx = 0; dy = 0; dw = cw; dh = ch
          end

          @bar_tick = (@bar_tick || 0) + 1
          if (@bars_dirty || @bar_tick >= 15) && patblt
            @bar_tick = 0
            patblt.call(hdc, 0, 0, dx, ch, BLACKNESS) if dx > 0
            patblt.call(hdc, dx + dw, 0, cw - (dx + dw), ch, BLACKNESS) if dx + dw < cw
            patblt.call(hdc, dx, 0, dw, dy, BLACKNESS) if dy > 0
            patblt.call(hdc, dx, dy + dh, dw, ch - (dy + dh), BLACKNESS) if dy + dh < ch
            @bars_dirty = false
          end

          smooth = (TROptions[:scale_filter] == 0)
          if ssbm
            ssbm.call(hdc, smooth ? HALFTONE : COLORONCOLOR)
            sbo.call(hdc, 0, 0, 0) if smooth && sbo
          end
          @bmi ||= {}
          bmi = (@bmi[[sw, sh]] ||= [40, sw, sh, 1, 32, 0, sw * sh * 4, 0, 0, 0, 0].pack("LllSSLLLLLL"))
          sdib.call(hdc, dx, dy, dw, dh, 0, 0, sw, sh, addr, bmi, DIB_RGB_COLORS, SRCCOPY)
        ensure
          bmp.dispose
        end
      ensure
        rel_dc.call(child, hdc)
      end
    rescue Exception
      nil
    end

    def self.in_explicit_fade=(flag)
      @in_explicit_fade = !!flag
    end

    def self.fade_overlay(alpha)
      if alpha <= 0
        if @fade_spr && !@fade_spr.disposed?
          @fade_spr.visible = false
        end
        return
      end
      if !@fade_spr || @fade_spr.disposed?
        if @fade_bmp && !@fade_bmp.disposed?
          @fade_bmp.dispose
        end
        @fade_bmp = Bitmap.new(Graphics.width, Graphics.height)
        @fade_bmp.fill_rect(@fade_bmp.rect, Color.new(0, 0, 0, 255))
        @fade_spr = Sprite.new
        @fade_spr.z = 99998
        @fade_spr.bitmap = @fade_bmp
      end
      @fade_spr.opacity = TROptions.clamp(alpha.round, 0, 255)
      @fade_spr.visible = true
    rescue Exception
      nil
    end
  end

  #----------------------------------------------------------------------------
  # Brightness overlay & FPS counter HUD (lives above all scenes)
  #----------------------------------------------------------------------------
  module Overlay
    def self.refresh
      refresh_brightness
      refresh_fps_visibility
      refresh_title_hint
    end

    def self.refresh_title_hint
      show = TROptions.title_map_active? && Graphics.brightness >= 200
      unless show
        if @hint_sprite && !@hint_sprite.disposed?
          @hint_sprite.visible = false
        end
        return
      end
      if !@hint_sprite || @hint_sprite.disposed?
        if @hint_bmp && !@hint_bmp.disposed?
          @hint_bmp.dispose
        end
        @hint_bmp = Bitmap.new(112, 22)
        @hint_bmp.font.size = 14
        @hint_bmp.font.bold = true
        @hint_bmp.fill_rect(0, 0, 112, 22, Color.new(0, 0, 0, 145))
        @hint_bmp.fill_rect(0, 0, 112, 1, Color.new(255, 255, 255, 70))
        @hint_bmp.fill_rect(0, 21, 112, 1, Color.new(255, 255, 255, 70))
        @hint_bmp.fill_rect(0, 0, 1, 22, Color.new(255, 255, 255, 70))
        @hint_bmp.fill_rect(111, 0, 1, 22, Color.new(255, 255, 255, 70))
        @hint_bmp.font.color.set(245, 245, 255, 255)
        @hint_bmp.draw_text(2, 1, 108, 20, "F10: Options", 1)
        @hint_sprite = Sprite.new
        @hint_sprite.z = 99994
        @hint_sprite.x = Graphics.width - 120
        @hint_sprite.y = 8
        @hint_sprite.bitmap = @hint_bmp
      end
      @hint_sprite.visible = true
    rescue Exception
      nil
    end

    def self.refresh_brightness
      level = TROptions[:brightness].to_i
      if level == 0
        if @bright_sprite && !@bright_sprite.disposed?
          @bright_sprite.visible = false
        end
        return
      end
      if !@bright_sprite || @bright_sprite.disposed?
        if @bright_bmp && !@bright_bmp.disposed?
          @bright_bmp.dispose
        end
        @bright_bmp = Bitmap.new(Graphics.width, Graphics.height)
        @bright_sprite = Sprite.new
        @bright_sprite.z = 99990
        @bright_sprite.bitmap = @bright_bmp
        @bright_last_level = nil
      end
      if @bright_last_level != level
        @bright_last_level = level
        bmp = @bright_sprite.bitmap
        bmp.clear
        if level < 0
          @bright_sprite.blend_type = 0
          bmp.fill_rect(bmp.rect, Color.new(0, 0, 0, 255))
          @bright_sprite.opacity = (level.abs * 255 / 100.0).round
        else
          @bright_sprite.blend_type = 1
          bmp.fill_rect(bmp.rect, Color.new(255, 255, 255, 255))
          @bright_sprite.opacity = (level * 180 / 100.0).round
        end
      end
      @bright_sprite.visible = true
    rescue Exception
      nil
    end

    def self.refresh_fps_visibility
      show = !!TROptions[:show_fps]
      unless show
        if @fps_sprite && !@fps_sprite.disposed?
          @fps_sprite.visible = false
        end
        return
      end
      if !@fps_sprite || @fps_sprite.disposed?
        if @fps_bmp && !@fps_bmp.disposed?
          @fps_bmp.dispose
        end
        @fps_bmp = Bitmap.new(78, 22)
        @fps_bmp.font.size = 15
        @fps_bmp.font.bold = true
        @fps_sprite = Sprite.new
        @fps_sprite.z = 99995
        @fps_sprite.x = Graphics.width - 82
        @fps_sprite.y = Graphics.height - 24
        @fps_sprite.bitmap = @fps_bmp
        @fps_frames = 0
        @fps_last_time = Time.now
        draw_fps(Graphics.frame_rate)
      end
      @fps_sprite.visible = true
    rescue Exception
      nil
    end

    def self.draw_fps(fps_val)
      return unless @fps_sprite && !@fps_sprite.disposed?
      bmp = @fps_sprite.bitmap
      bmp.clear
      bmp.fill_rect(0, 0, 78, 20, Color.new(0, 0, 0, 165))
      bmp.font.color.set(240, 248, 255, 255)
      bmp.draw_text(2, 0, 74, 20, sprintf("FPS: %2d", fps_val.round), 1)
    end

    def self.with_hidden
      fade_spr = TROptions::Scaler.fade_sprite
      b_vis = (@bright_sprite && !@bright_sprite.disposed?) ? @bright_sprite.visible : false
      f_vis = (@fps_sprite && !@fps_sprite.disposed?) ? @fps_sprite.visible : false
      h_vis = (@hint_sprite && !@hint_sprite.disposed?) ? @hint_sprite.visible : false
      d_vis = (fade_spr && !fade_spr.disposed?) ? fade_spr.visible : false
      @bright_sprite.visible = false if b_vis
      @fps_sprite.visible = false if f_vis
      @hint_sprite.visible = false if h_vis
      fade_spr.visible = false if d_vis
      yield
    ensure
      @bright_sprite.visible = true if b_vis && @bright_sprite && !@bright_sprite.disposed?
      @fps_sprite.visible = true if f_vis && @fps_sprite && !@fps_sprite.disposed?
      @hint_sprite.visible = true if h_vis && @hint_sprite && !@hint_sprite.disposed?
      fade_spr.visible = true if d_vis && fade_spr && !fade_spr.disposed?
    end

    def self.update
      @focus_tick = (@focus_tick || 0) + 1
      if @focus_tick >= 15
        @focus_tick = 0
        if TROptions[:mute_unfocused]
          TROptions.set_unfocused_muted(!Win32.window_focused?)
        else
          TROptions.set_unfocused_muted(false)
        end
      end

      if TROptions[:brightness].to_i != 0 && (!@bright_sprite || @bright_sprite.disposed?)
        refresh_brightness
      end
      refresh_title_hint

      if TROptions[:show_fps]
        refresh_fps_visibility if !@fps_sprite || @fps_sprite.disposed?
        @fps_frames = (@fps_frames || 0) + 1
        now = Time.now
        @fps_last_time ||= now
        elapsed = now - @fps_last_time
        if elapsed >= 0.5
          draw_fps(@fps_frames / elapsed)
          @fps_frames = 0
          @fps_last_time = now
        end
      end
    rescue Exception
      nil
    end
  end

  #----------------------------------------------------------------------------
  # Audio channel scaling & live volume refresh
  #----------------------------------------------------------------------------
  module AudioHook
    class << self
      attr_accessor :last_bgm, :last_bgs

      def refresh_live_channels
        if @last_bgm
          name, vol, pitch = @last_bgm
          scaled = TROptions.effective_volume(:bgm, vol)
          Audio.tr_raw_bgm_play(name, scaled, pitch)
        end
        if @last_bgs
          name, vol, pitch = @last_bgs
          scaled = TROptions.effective_volume(:bgs, vol)
          Audio.tr_raw_bgs_play(name, scaled, pitch)
        end
      rescue Exception
        nil
      end
    end
  end

  #----------------------------------------------------------------------------
  # Custom keyboard state tracker (preserves native RGSS3 gamepad input)
  #----------------------------------------------------------------------------
  module InputHook
    MANAGED_SYMS = [:UP, :DOWN, :LEFT, :RIGHT, :C, :B, :A, :L, :R, :X, :Y, :Z, :CTRL, :SKIP]
    DIRS = [:DOWN, :LEFT, :RIGHT, :UP]
    INT_TO_SYM = {
      2  => :DOWN,
      4  => :LEFT,
      6  => :RIGHT,
      8  => :UP,
      11 => :A,
      12 => :B,
      13 => :C,
      14 => :X,
      15 => :Y,
      16 => :Z,
      17 => :L,
      18 => :R,
      21 => :A,
      22 => :CTRL
    }

    class << self
      attr_accessor :capturing

      def normalize_sym(sym)
        sym.is_a?(Integer) ? INT_TO_SYM[sym] : sym
      end

      def init
        return if @ready
        @ready = true
        @capturing = false
        @hold = {}
        @orig_prev = {}
        @gp_active = {}
        MANAGED_SYMS.each do |s|
          @hold[s] = 0
          @orig_prev[s] = false
          @gp_active[s] = false
        end
        @dir_order = []
        @vk_down = {}
        @vk_prev = {}
        @vk_tapped = {}
        @vk_guard = {}
        @pad_raw = Win32.gamepad_poll
        @pad_connected = (@pad_raw & PAD_CONNECTED) != 0
        @pad_mask = @pad_connected ? (@pad_raw & 0x003FFFFF) : 0
        @pad_prev = @pad_mask
        @skip_latch_once = true
        @was_focused = true
        # Flush any stale GetAsyncKeyState latch bits and seed currently held keys at startup
        BINDABLE_VKS.each do |vk|
          st = Win32.key_state(vk)
          down = (st & 0x8000) != 0
          @vk_down[vk] = down
          @vk_prev[vk] = down
          @vk_guard[vk] = 0
        end
      end

      def pad_connected?
        init
        !!@pad_connected
      end

      def flush_latches
        init
        @skip_latch_once = true
        BINDABLE_VKS.each do |vk|
          Win32.key_state(vk)
          @vk_tapped[vk] = false
        end
        MANAGED_SYMS.each do |s|
          @gp_active[s] = false if @gp_active
        end
      end

      def reset_for_scene_run
        init
        @capturing = false
        @skip_latch_once = true
        @dir_order.clear
        @pad_raw = Win32.gamepad_poll
        @pad_connected = (@pad_raw & PAD_CONNECTED) != 0
        @pad_mask = @pad_connected ? (@pad_raw & 0x003FFFFF) : 0
        @pad_prev = @pad_mask
        BINDABLE_VKS.each do |vk|
          st = Win32.key_state(vk)
          down = (st & 0x8000) != 0
          @vk_down[vk] = down
          @vk_prev[vk] = down
          @vk_tapped[vk] = false
          @vk_guard[vk] = 0
        end
        MANAGED_SYMS.each do |s|
          @hold[s] = 0
          @gp_active[s] = false
          @orig_prev[s] = false
        end
        suppress_held_triggers
      end

      def suppress_held_triggers
        init
        @pad_prev = @pad_mask
        BINDABLE_VKS.each { |vk| @vk_prev[vk] = @vk_down[vk] ? true : false }
        MANAGED_SYMS.each do |sym|
          kb_vks = TROptions.bindings[sym]
          kb_held = kb_vks && kb_vks.any? { |vk| @vk_down[vk] }
          pad_held = false
          if @pad_connected
            if PAD_DIR_BITS[sym]
              pad_held = (@pad_mask & PAD_DIR_BITS[sym]) != 0
            elsif (pb = TROptions.pad_bindings[sym]) && pb != 0
              pad_held = (@pad_mask & pb) != 0
            end
          end
          if kb_held || pad_held
            @hold[sym] = 2 if (@hold[sym] || 0) < 2
          end
        end
        DIRS.each do |d|
          if (@hold[d] || 0) > 0
            @dir_order << d unless @dir_order.include?(d)
          else
            @dir_order.delete(d)
          end
        end
      end

      def update
        init
        focused = Win32.window_focused?
        # Discard accumulated GetAsyncKeyState 0x0001 latch bits on focus regain
        # so keys typed in other apps never fire phantom inputs in-game.
        just_refocused = focused && !@was_focused
        @was_focused = focused
        use_latch = focused && !@skip_latch_once && !just_refocused
        @skip_latch_once = false

        # Snapshot all bindable VKs once per frame (including sub-frame taps via 0x0001)
        BINDABLE_VKS.each do |vk|
          prev = @vk_down[vk] ? true : false
          @vk_prev[vk] = prev
          st = focused ? Win32.key_state(vk) : 0
          down = (st & 0x8000) != 0
          @vk_down[vk] = down
          tapped = use_latch && !down && !prev && ((st & 0x0001) != 0)
          @vk_tapped[vk] = tapped
          if down || tapped
            @vk_guard[vk] = 6
          elsif (@vk_guard[vk] || 0) > 0
            @vk_guard[vk] -= 1
          end
        end

        # Snapshot XInput gamepad state once per frame
        @pad_prev = @pad_mask
        @pad_raw = focused ? Win32.gamepad_poll : 0
        @pad_connected = (@pad_raw & PAD_CONNECTED) != 0
        @pad_mask = @pad_connected ? (@pad_raw & 0x003FFFFF) : 0

        if @capturing
          MANAGED_SYMS.each do |s|
            @hold[s] = 0
            @gp_active[s] = false
            @orig_prev[s] = (s != :SKIP) ? Input.tr_orig_press?(s) : false
          end
          @dir_order.clear
          return
        end

        # On focus regain, suppress trigger? for keys/buttons already held (e.g. Alt+Tab)
        if just_refocused
          @pad_prev = @pad_mask
          MANAGED_SYMS.each do |sym|
            kb_vks = TROptions.bindings[sym]
            kb_held = kb_vks && kb_vks.any? { |vk| @vk_down[vk] }
            pad_held = false
            if @pad_connected
              if PAD_DIR_BITS[sym]
                pad_held = (@pad_mask & PAD_DIR_BITS[sym]) != 0
              elsif (pb = TROptions.pad_bindings[sym]) && pb != 0
                pad_held = (@pad_mask & pb) != 0
              end
            end
            if kb_held || pad_held
              @hold[sym] = 2 if (@hold[sym] || 0) < 2
            else
              @hold[sym] = 0
            end
            if sym != :SKIP
              @orig_prev[sym] = Input.tr_orig_press?(sym)
              @gp_active[sym] = false
            end
          end
          DIRS.each do |d|
            if @hold[d] > 0
              @dir_order << d unless @dir_order.include?(d)
            else
              @dir_order.delete(d)
            end
          end
          return
        end

        # F10 or bound Controller Options button toggles Options menu
        pad_opt_bit = @pad_connected ? (TROptions.pad_bindings[:OPTIONS] || 0) : 0
        pad_opt_trig = pad_opt_bit != 0 && ((@pad_mask & pad_opt_bit) != 0) && ((@pad_prev & pad_opt_bit) == 0)
        if (focused && (@vk_down[0x79] && !@vk_prev[0x79] || @vk_tapped[0x79]) &&
            !TROptions.bindings.values.any? { |list| list && list.include?(0x79) }) || pad_opt_trig
          TROptions.toggle_options_scene
        end

        # F11 or bound Controller Fullscreen button toggles Windowed Fullscreen
        pad_fs_bit = @pad_connected ? (TROptions.pad_bindings[:FULLSCREEN] || 0) : 0
        pad_fs_trig = pad_fs_bit != 0 && ((@pad_mask & pad_fs_bit) != 0) && ((@pad_prev & pad_fs_bit) == 0)
        if (focused && (@vk_down[0x7A] && !@vk_prev[0x7A] || @vk_tapped[0x7A]) &&
            !TROptions.bindings.values.any? { |list| list && list.include?(0x7A) }) || pad_fs_trig
          TROptions.toggle_windowed_fullscreen
        end

        MANAGED_SYMS.each do |sym|
          kb_vks = TROptions.bindings[sym]
          custom_down = kb_vks ? kb_vks.any? { |vk| @vk_down[vk] || @vk_tapped[vk] } : false

          gp_down = false
          if @pad_connected
            # Drive gamepad directly from rebindable XInput bindings (suppressing stock RGSS3 pad mapping)
            @orig_prev[sym] = Input.tr_orig_press?(sym) if sym != :SKIP
            @gp_active[sym] = false
            if PAD_DIR_BITS[sym]
              gp_down = (@pad_mask & PAD_DIR_BITS[sym]) != 0
            elsif (pb = TROptions.pad_bindings[sym]) && pb != 0
              gp_down = (@pad_mask & pb) != 0
            end
          elsif sym != :SKIP
            # Fallback for non-XInput DirectInput gamepads
            orig_now = Input.tr_orig_press?(sym)
            orig_was = @orig_prev[sym] ? true : false
            @orig_prev[sym] = orig_now
            if !orig_now
              @gp_active[sym] = false
            elsif !orig_was
              def_vks = RGSS_DEFAULT_KB[sym]
              def_kb_guarded = def_vks ? def_vks.any? { |vk| @vk_down[vk] || @vk_tapped[vk] || (@vk_guard[vk] || 0) > 0 } : false
              @gp_active[sym] = !def_kb_guarded
            end
            gp_down = @gp_active[sym]
          end

          if custom_down || gp_down
            @hold[sym] += 1
          else
            @hold[sym] = 0
          end
        end

        # Track most-recently-pressed direction for crisp dir4 movement
        DIRS.each do |d|
          if @hold[d] > 0
            @dir_order << d unless @dir_order.include?(d)
          else
            @dir_order.delete(d)
          end
        end

        # Handle Toggle mode for Message Skip (stay armed across multi-box dialogue,
        # but disarm outside dialogue and whenever a choice/input prompt appears)
        msg_active = ($game_message && ($game_message.busy? || $game_message.visible)) ? true : false
        msg_prompt = ($game_message && ($game_message.choice? || $game_message.num_input? || $game_message.item_choice?)) ? true : false
        if TROptions[:skip_mode] == 1 && msg_active && !msg_prompt
          TROptions.skip_toggled = !TROptions.skip_toggled if @hold[:SKIP] == 1
        else
          TROptions.skip_toggled = false
        end
      end

      def managed?(sym)
        s = normalize_sym(sym)
        @hold && s && @hold.key?(s)
      end

      def press?(sym)
        s = normalize_sym(sym)
        (@hold[s] || 0) > 0
      end

      def trigger?(sym)
        s = normalize_sym(sym)
        (@hold[s] || 0) == 1
      end

      def repeat?(sym)
        s = normalize_sym(sym)
        h = @hold[s] || 0
        h == 1 || (h >= 24 && (h - 24) % 6 == 0)
      end

      def dir4
        return 0 if @dir_order.empty?
        case @dir_order.last
        when :DOWN  then 2
        when :LEFT  then 4
        when :RIGHT then 6
        when :UP    then 8
        else 0
        end
      end

      def dir8
        x = (press?(:RIGHT) ? 1 : 0) - (press?(:LEFT) ? 1 : 0)
        y = (press?(:DOWN)  ? 1 : 0) - (press?(:UP)   ? 1 : 0)
        return 0 if x == 0 && y == 0
        5 - y * 3 + x
      end

      def any_vk_down?
        BINDABLE_VKS.any? { |vk| @vk_down[vk] }
      end

      def newly_pressed_vk
        BINDABLE_VKS.each do |vk|
          return vk if (@vk_down[vk] && !@vk_prev[vk]) || @vk_tapped[vk]
        end
        nil
      end

      def any_pad_down?
        return false unless @pad_connected
        BINDABLE_PAD_BITS.any? { |b| (@pad_mask & b) != 0 }
      end

      def newly_pressed_pad
        return nil unless @pad_connected
        BINDABLE_PAD_BITS.each do |b|
          return b if ((@pad_mask & b) != 0) && ((@pad_prev & b) == 0)
        end
        nil
      end
    end
  end
end

#==============================================================================
# ■ Audio hooks — Global volume scaling for BGM / BGS / ME / SE
#==============================================================================
class << Audio
  alias tr_orig_bgm_play bgm_play
  alias tr_orig_bgm_stop bgm_stop
  alias tr_orig_bgm_fade bgm_fade
  alias tr_orig_bgs_play bgs_play
  alias tr_orig_bgs_stop bgs_stop
  alias tr_orig_bgs_fade bgs_fade
  alias tr_orig_me_play  me_play
  alias tr_orig_se_play  se_play

  # Call the pre-HZM_VXA::AudioVol native method directly when present so
  # volumes are scaled in a single pass without double-attenuation.
  def tr_raw_bgm_play(filename, volume, pitch, pos = 0)
    fn = respond_to?(:hzm_vxa_audioVol_bgm_play) ? :hzm_vxa_audioVol_bgm_play : :tr_orig_bgm_play
    if pos && pos > 0
      send(fn, filename, volume, pitch, pos)
    else
      send(fn, filename, volume, pitch)
    end
  end

  def tr_raw_bgs_play(filename, volume, pitch, pos = 0)
    fn = respond_to?(:hzm_vxa_audioVol_bgs_play) ? :hzm_vxa_audioVol_bgs_play : :tr_orig_bgs_play
    if pos && pos > 0
      send(fn, filename, volume, pitch, pos)
    else
      send(fn, filename, volume, pitch)
    end
  end

  def tr_raw_me_play(filename, volume, pitch)
    fn = respond_to?(:hzm_vxa_audioVol_me_play) ? :hzm_vxa_audioVol_me_play : :tr_orig_me_play
    send(fn, filename, volume, pitch)
  end

  def tr_raw_se_play(filename, volume, pitch)
    fn = respond_to?(:hzm_vxa_audioVol_se_play) ? :hzm_vxa_audioVol_se_play : :tr_orig_se_play
    send(fn, filename, volume, pitch)
  end

  def bgm_play(filename, volume = 100, pitch = 100, pos = 0)
    TROptions::AudioHook.last_bgm = [filename, volume, pitch]
    scaled = TROptions.effective_volume(:bgm, volume)
    tr_raw_bgm_play(filename, scaled, pitch, pos)
  end

  def bgm_stop
    TROptions::AudioHook.last_bgm = nil
    tr_orig_bgm_stop
  end

  def bgm_fade(time)
    TROptions::AudioHook.last_bgm = nil
    tr_orig_bgm_fade(time)
  end

  def bgs_play(filename, volume = 100, pitch = 100, pos = 0)
    TROptions::AudioHook.last_bgs = [filename, volume, pitch]
    scaled = TROptions.effective_volume(:bgs, volume)
    tr_raw_bgs_play(filename, scaled, pitch, pos)
  end

  def bgs_stop
    TROptions::AudioHook.last_bgs = nil
    tr_orig_bgs_stop
  end

  def bgs_fade(time)
    TROptions::AudioHook.last_bgs = nil
    tr_orig_bgs_fade(time)
  end

  def me_play(filename, volume = 100, pitch = 100)
    scaled = TROptions.effective_volume(:me, volume)
    return if scaled <= 0
    tr_raw_me_play(filename, scaled, pitch)
  end

  def se_play(filename, volume = 100, pitch = 100)
    scaled = TROptions.effective_volume(:se, volume)
    return if scaled <= 0
    tr_raw_se_play(filename, scaled, pitch)
  end
end

#==============================================================================
# ■ Input hooks — Rebindable keyboard controls with native gamepad passthrough
#==============================================================================
class << Input
  alias tr_orig_update   update
  alias tr_orig_press?   press?
  alias tr_orig_trigger? trigger?
  alias tr_orig_repeat?  repeat?
  alias tr_orig_dir4     dir4
  alias tr_orig_dir8     dir8

  def update
    tr_orig_update
    TROptions::InputHook.update
  end

  def press?(sym)
    return TROptions::InputHook.press?(sym) if TROptions::InputHook.managed?(sym)
    tr_orig_press?(sym)
  end

  def trigger?(sym)
    return TROptions::InputHook.trigger?(sym) if TROptions::InputHook.managed?(sym)
    tr_orig_trigger?(sym)
  end

  def repeat?(sym)
    return TROptions::InputHook.repeat?(sym) if TROptions::InputHook.managed?(sym)
    tr_orig_repeat?(sym)
  end

  def dir4
    TROptions::InputHook.dir4
  end

  def dir8
    TROptions::InputHook.dir8
  end
end

# Filter a separate cached copy so the original artwork is available on toggle.
module Cache
  class << self
    alias tr_original_bitmap load_bitmap
    def load_bitmap(folder, name, hue = 0)
      src = tr_original_bitmap(folder, name, hue)
      return src unless TROptions[:oled_mode] && !name.empty?
      return src unless folder =~ %r{^Graphics/(Tilesets|Parallaxes|Battlebacks[12])/$}i
      key = [:oled, folder, name, hue]
      return @cache[key] if include?(key)
      filter = TROptions::Win32.api("tr_scaler.dll", "tr_oled", ["L", "L"], "v")
      return src unless filter
      copy = src.clone
      filter.call(TROptions::Scaler.bitmap_pixels_addr(copy), copy.width * copy.height)
      @cache[key] = copy
    end
  end
end

#==============================================================================
# ■ Graphics hook — Overlay / FPS / Unfocused mute updates
#==============================================================================
class << Graphics
  alias tr_orig_update     update
  alias tr_orig_wait       wait
  alias tr_orig_fadeout    fadeout
  alias tr_orig_fadein     fadein
  alias tr_orig_transition transition

  def update
    TROptions::Display.update
    TROptions::Overlay.update
    tr_orig_update
    TROptions::Scaler.present
  end

  def wait(duration)
    if TROptions::Scaler.active?
      duration.to_i.times { update }
    else
      tr_orig_wait(duration)
    end
  end

  def fadeout(duration)
    if TROptions::Scaler.active?
      n = duration.to_i
      if n > 0
        TROptions::Scaler.in_explicit_fade = true
        begin
          n.times do |i|
            TROptions::Scaler.fade_overlay(255.0 * (i + 1) / n)
            update
          end
        ensure
          TROptions::Scaler.in_explicit_fade = false
        end
      end
      self.brightness = 0
      TROptions::Scaler.fade_overlay(0)
      TROptions::Scaler.present
    else
      tr_orig_fadeout(duration)
    end
  end

  def fadein(duration)
    if TROptions::Scaler.active?
      self.brightness = 255
      n = duration.to_i
      if n > 0
        TROptions::Scaler.in_explicit_fade = true
        begin
          n.times do |i|
            TROptions::Scaler.fade_overlay(255.0 * (n - i - 1) / n)
            update
          end
        ensure
          TROptions::Scaler.in_explicit_fade = false
        end
      end
      TROptions::Scaler.fade_overlay(0)
      TROptions::Scaler.present
    else
      tr_orig_fadein(duration)
    end
  end

  def transition(duration = 10, filename = "", vague = 40)
    if TROptions::Scaler.active?
      was_black = (self.brightness <= 0)
      dur = duration.to_i
      tr_orig_transition(0)
      if dur <= 0
        self.brightness = 0 if was_black
      elsif was_black
        fadein(dur)
      else
        self.brightness = 255
        TROptions::Scaler.present
      end
    else
      tr_orig_transition(duration, filename, vague)
    end
  end
end

#==============================================================================
# ■ EnglishFixes — Vocab battle message fixes & Map016 Staff Roll romanization
#==============================================================================
module TROptions
  module EnglishFixes
    STAFF_MAP = [
      ["patiens", "patients"],
      ["\u7149\u7344\u5ead\u5712", "Rengoku Teien"],
      ["\u9b54\u738b\u9b42", "MaouDamashii"],
      ["\u5c0f\u68ee\u5e73\u306e\u4f7f\u3044\u65b9", "Taira Komori"],
      ["\u3082\u3082\u307e\u308bLabs", "Momomaru Labs"],
      ["\u3072\u304d\u3082\u8a18", "Hikimoki"],
      ["\u30a6\u30b5\u30ae\u30de\u30b9\u30af", "Usagi Mask"],
      ["\u9ce5\u5c0f\u5c4b.txt", "Torigoya.txt"],
      ["\u56de\u60f3\u9818\u57df", "Kaisou Ryouiki"],
      ["\u30d7\u30c1\u30ec\u30a2", "Petit Rare"],
      ["\u308d\u304b\u3093", "Rokan"],
      ["\u6728\u661f\u30da\u30f3\u30ae\u30f3", "Mokusei Penguin"],
      ["\u795e\u51ea\u6d38", "Kou Kannagi"],
      ["\u3061\u3087\u30fc", "Cho"],
      ["\u4f86\u5948\u6d25", "Kurinatsu"],
      ["\uff0d", "-"],
      ["\u30fb", "- "]
    ]

    VOCAB_FIXES = [
      [:ExpTotal,       "Current level",                         "Current EXP"],
      [:ActorDamage,    "%s took %s of damage!",                 "%s took %s damage!"],
      [:ActorRecovery,  "%s's %s has recovered by %s",           "%s's %s recovered by %s!"],
      [:ActorLoss,      "%s of %s has decreased by %s!",         "%s's %s decreased by %s!"],
      [:ActorDrain,     "%s has stolen %s from %s!",             "%s's %s was drained by %s!"],
      [:EnemyRecovery,  "%s's %s has recovered by %s",           "%s's %s recovered by %s!"],
      [:EnemyDrain,     "%s stole %sfrom %s!",                   "%s's %s was drained by %s!"],
      [:EnemyNoHit,     "Miss!\u3000%s was not damaged!",        "Miss! %s took no damage!"],
      [:BuffAdd,        "%s of %s went up!",                     "%s's %s went up!"],
      [:DebuffAdd,      "%s of %s went down!",                   "%s's %s went down!"],
      [:BuffRemove,     "%s of %s returned to normal!",          "%s's %s returned to normal!"]
    ]

    def self.apply
      if defined?(Vocab)
        VOCAB_FIXES.each do |const_sym, old_val, new_val|
          next unless Vocab.const_defined?(const_sym)
          str = Vocab.const_get(const_sym)
          if str.is_a?(String) && !str.frozen? && str == old_val
            str.replace(new_val)
          end
        end
      end
      if defined?(UMSSS_Setting::ReviveGameOverPenaltyForExpMessage)
        s = UMSSS_Setting::ReviveGameOverPenaltyForExpMessage
        if s.is_a?(String) && !s.frozen? && s == "%s of %s has dropped to %s."
          s.replace("%s's %s dropped to %s.")
        end
      end
    rescue Exception
      nil
    end

    def self.patch_text(text)
      return text unless text.is_a?(String)
      utf = text.dup
      utf.force_encoding("UTF-8") if utf.respond_to?(:force_encoding)
      changed = false
      STAFF_MAP.each do |src, dst|
        if utf.include?(src)
          utf.gsub!(src, dst)
          changed = true
        end
      end
      changed ? utf : text
    rescue Exception
      text
    end
  end
end

class Game_Message
  alias tr_en_orig_add add
  def add(text)
    if text.is_a?(String)
      text = TROptions::EnglishFixes.patch_text(text)
    end
    tr_en_orig_add(text)
  end
end

#==============================================================================
# ■ Window_Base hooks — Live Window Opacity, Window Theme, Font Style
#==============================================================================
class Window_Base < Window
  alias tr_orig_initialize initialize
  def initialize(x, y, width, height)
    tr_orig_initialize(x, y, width, height)
    @tr_opacity_ver = TROptions.window_opacity_version
    self.back_opacity = TROptions.window_back_opacity
  end

  alias tr_orig_update_tone update_tone
  def update_tone
    if (override = TROptions.window_tone_override)
      self.tone.set(override)
    else
      tr_orig_update_tone
    end
  end

  alias tr_orig_reset_font_settings reset_font_settings
  def reset_font_settings
    tr_orig_reset_font_settings
    return unless contents && !contents.disposed?
    contents.font.bold    = Font.default_bold
    contents.font.shadow  = Font.default_shadow
    contents.font.outline = Font.default_outline
  end

  alias tr_orig_update update
  def update
    if !@tr_fixed_opacity && @tr_opacity_ver != TROptions.window_opacity_version
      @tr_opacity_ver = TROptions.window_opacity_version
      self.back_opacity = TROptions.window_back_opacity
    end
    tr_orig_update
  end
end

#==============================================================================
# ■ Gameplay & Accessibility hooks
#==============================================================================
class Game_Player < Game_Character
  alias tr_orig_dash? dash?
  def dash?
    return false if @move_route_forcing
    return false if $game_map.disable_dash?
    return false if vehicle
    pressed = Input.press?(:A)
    TROptions[:always_dash] ? !pressed : pressed
  end
end

class Game_Screen
  alias tr_orig_start_shake start_shake
  def start_shake(power, speed, duration)
    return unless TROptions[:screen_shake]
    tr_orig_start_shake(power, speed, duration)
  end

  alias tr_orig_start_flash start_flash
  def start_flash(color, duration)
    return unless TROptions[:screen_flash]
    tr_orig_start_flash(color, duration)
  end
end

class Sprite_Base < Sprite
  alias tr_orig_animation_process_timing animation_process_timing
  def animation_process_timing(timing)
    if !TROptions[:screen_flash] && timing.flash_scope == 2
      timing.se.play unless @ani_duplicated
      return
    end
    tr_orig_animation_process_timing(timing)
  end
end

#==============================================================================
# ■ Speaker Delineation — Floating Name Box, Header+Rule & Quote Style
#==============================================================================
module TROptions
  module SpeakerDelineation
    ESC_CONV_ALL  = /\e[A-Za-z]+\[[^\]]*\]|\e[.$|!><^\{\}\\]/
    ESC_CONV_LEAD = /\A(?:[\s\u3000]|\e[A-Za-z]+\[[^\]]*\]|\e[.$|!><^\{\}\\])+/
    ESC_CONV_TAIL = /(?:[\s\u3000]|\e[.$|!><^\{\}\\]|\e[Cc]\[\d+\])+\z/
    OPEN_QUOTES   = ["\"", "\u201c", "\u300c", "\u300e"]
    CLOSE_QUOTES  = ["\"", "\u201d", "\u300d", "\u300f"]
    PAIR_CLOSE    = { "\"" => "\"", "\u201c" => "\u201d", "\u300c" => "\u300d", "\u300e" => "\u300f" }

    def self.strip_all(s)
      s.gsub(/\A[\s\u3000]+|[\s\u3000]+\z/, "")
    end

    def self.parse(conv_text)
      return nil unless conv_text.is_a?(String)
      utf = conv_text.dup
      utf.force_encoding("UTF-8") if utf.respond_to?(:force_encoding)
      norm = utf.gsub("\r\n", "\n")
      lines = norm.split("\n", -1)
      lines.pop while !lines.empty? && lines.last.empty?
      return nil if lines.size < 2

      e0 = strip_all(lines[0].gsub(ESC_CONV_ALL, ""))
      return nil if e0.empty?

      body_idx = 1
      e1 = strip_all(lines[1].sub(ESC_CONV_LEAD, ""))
      # Allow a single blank separator line between speaker and quoted dialogue (e.g. Ran\n\n\{"Mmmph?!")
      if e1.empty? && lines.size >= 3
        e2 = strip_all(lines[2].sub(ESC_CONV_LEAD, ""))
        if !e2.empty? && OPEN_QUOTES.include?(e2[0, 1])
          body_idx = 2
          e1 = e2
        end
      end
      return nil if e1.empty?

      return nil if e0.length > 48 || e0.split.size > 8
      return nil if e0 =~ /[.,;!:]\z/
      return nil if e0 =~ /\A["'\u201c(\u300c\u300e*]/ || e0.start_with?("...")

      body = lines[body_idx..-1].join("\n")
      body_clean = strip_all(body.sub(ESC_CONV_LEAD, "").sub(ESC_CONV_TAIL, ""))
      first = e1[0, 1]
      kind = nil
      if OPEN_QUOTES.include?(first)
        cq = PAIR_CLOSE[first]
        close_idx = body_clean.index(cq, 1)
        if close_idx && close_idx < body_clean.length - 1
          after = strip_all(body_clean[(close_idx + 1)..-1])
          # Reject narration/magazine blurbs with an inline quoted title; allow trailing *action*
          return nil if !after.empty? && after !~ /\A\*[^*]+\*\z/
        end
        kind = :speech
      elsif first == "(" || first == "\uff08"
        kind = :thought
      elsif first == "*"
        kind = :action
      elsif e0.split.size <= 2 && !body_clean.empty? && CLOSE_QUOTES.include?(body_clean[-1, 1])
        kind = :speech
      end
      return nil unless kind

      leading_escapes = lines[0].scan(ESC_CONV_ALL).join
      body << "\n" if norm.end_with?("\n")

      {
        :name => e0,
        :kind => kind,
        :leading_escapes => leading_escapes,
        :line0 => lines[0],
        :sep => (body_idx == 2 ? "\n\n" : "\n"),
        :body => body
      }
    rescue Exception
      nil
    end

    def self.apply_quote_mode(body, kind, quote_mode)
      return body unless kind == :speech
      lead = ""
      rest = body
      if body =~ ESC_CONV_LEAD
        lead = $&
        rest = $'
      end
      return body if rest.empty?

      tail = ""
      core = rest
      if rest =~ ESC_CONV_TAIL
        tail = $&
        core = $`
      end
      return body if core.empty?

      # Keep trailing stage action like ` *bows*` outside the speech quotes
      stage = ""
      if OPEN_QUOTES.include?(core[0, 1]) && core =~ /(\s+\*[^*\n]+\*)\z/
        cand_stage = $1
        before_stage = $`
        if !before_stage.empty? && CLOSE_QUOTES.include?(before_stage[-1, 1])
          stage = cand_stage
          core = before_stage
        end
      end

      inner = core
      first_c = inner[0, 1]
      last_c  = inner[-1, 1]
      has_open  = OPEN_QUOTES.include?(first_c)
      has_close = CLOSE_QUOTES.include?(last_c) && !(last_c == "\u300f" && inner.include?("\u300e") && first_c != "\u300e")

      if has_open && has_close && inner.length >= 2
        mid = inner[1...-1]
        cq = PAIR_CLOSE[first_c]
        return body if cq && mid.include?(cq)
        inner = mid
      elsif has_open
        inner = inner[1..-1]
      elsif has_close
        inner = inner[0...-1]
      end

      oq, cq = case quote_mode
               when 1 then ["\u300c", "\u300d"]
               when 2 then ["", ""]
               else        ["\"", "\""]
               end
      if has_open && !has_close
        cq = ""
      elsif has_close && !has_open
        oq = ""
      end
      "#{lead}#{oq}#{inner}#{cq}#{stage}#{tail}"
    rescue Exception
      body
    end
  end
end

class Window_SpeakerName < Window_Base
  SPEECH_COLOR  = Color.new(255, 224, 132, 255)
  THOUGHT_COLOR = Color.new(160, 220, 255, 255)
  ACTION_COLOR  = Color.new(215, 215, 225, 255)
  DIM_BG_COLOR  = Color.new(0, 0, 0, 180)
  SPEECH_RULE   = Color.new(255, 224, 132, 160)
  THOUGHT_RULE  = Color.new(160, 220, 255, 160)

  def initialize(message_window)
    @message_window = message_window
    @speaker_name = ""
    @speaker_kind = :speech
    @active_speaker = false
    @font_ver = TROptions.font_version
    super(0, 0, 132, 40)
    @tr_fixed_opacity = true
    self.viewport = message_window.viewport if message_window.respond_to?(:viewport)
    self.z = message_window.z + 2
    self.openness = 0
    self.visible = false
  end

  def standard_padding
    8
  end

  def clear_speaker
    @active_speaker = false
    @speaker_name = ""
    self.visible = false
    self.openness = 0
  end

  def set_speaker(name, kind)
    @speaker_name = name.to_s
    @speaker_kind = kind
    @active_speaker = !@speaker_name.empty?
    @font_ver = TROptions.font_version
    return clear_speaker unless @active_speaker

    bg = $game_message ? $game_message.background : 0
    contents.font.name = Font.default_name
    contents.font.size = Font.default_size
    contents.font.bold = true
    tw = text_size(@speaker_name).width
    new_w = [[tw + 32, 104].max, Graphics.width - 16].min
    if self.width != new_w
      self.width = new_w
      create_contents
    end

    if bg == 0
      self.opacity = 255
      self.back_opacity = TROptions.window_back_opacity
    else
      self.opacity = 0
      self.back_opacity = 0
    end

    refresh_speaker(bg)
    sync_with_message
  end

  def refresh_speaker(bg = 0)
    contents.clear
    reset_font_settings
    if bg != 0
      contents.fill_rect(0, 0, contents_width, contents_height, DIM_BG_COLOR)
      rule_col = (@speaker_kind == :thought) ? THOUGHT_RULE : SPEECH_RULE
      contents.fill_rect(4, contents_height - 2, contents_width - 8, 2, rule_col)
    end
    contents.font.bold = true
    contents.font.color = case @speaker_kind
                          when :thought then THOUGHT_COLOR
                          when :action  then ACTION_COLOR
                          else SPEECH_COLOR
                          end
    draw_text(0, 0, contents_width, line_height, @speaker_name, 1)
  end

  def sync_with_message
    return unless @message_window && !@message_window.disposed?
    gal_active = defined?(Window_MessageGal) && @message_window.is_a?(Window_MessageGal)
    unless @active_speaker && TROptions[:speaker_style] == 0 && !gal_active
      self.visible = false
      return
    end
    if @font_ver != TROptions.font_version
      set_speaker(@speaker_name, @speaker_kind)
      return
    end
    self.x = @message_window.x + 8
    if @message_window.y >= self.height - 4
      self.y = @message_window.y - self.height + 4
    else
      self.y = @message_window.y + @message_window.height - 4
    end
    self.z = @message_window.z + 2
    bg = $game_message ? $game_message.background : 0
    self.back_opacity = (bg == 0) ? TROptions.window_back_opacity : 0
    self.openness = @message_window.openness
    self.visible = @message_window.visible && @message_window.openness > 0
  end

  def update
    super
    sync_with_message
  end
end

class Window_Message < Window_Base
  alias tr_spk_orig_create_all_windows create_all_windows
  def create_all_windows
    tr_spk_orig_create_all_windows
    @tr_name_window = Window_SpeakerName.new(self)
  end

  alias tr_spk_orig_dispose_all_windows dispose_all_windows
  def dispose_all_windows
    tr_spk_orig_dispose_all_windows
    if @tr_name_window && !@tr_name_window.disposed?
      @tr_name_window.dispose
    end
  end

  alias tr_spk_orig_update_all_windows update_all_windows
  def update_all_windows
    tr_spk_orig_update_all_windows
    @tr_name_window.update if @tr_name_window && !@tr_name_window.disposed?
  end

  alias tr_spk_orig_update update
  def update
    if TROptions.message_skip_active?
      @show_fast = true
    end
    tr_spk_orig_update
    @tr_name_window.sync_with_message if @tr_name_window && !@tr_name_window.disposed?
  end

  alias tr_spk_orig_process_all_text process_all_text
  def process_all_text
    @tr_in_message_text = true
    begin
      tr_spk_orig_process_all_text
    ensure
      @tr_in_message_text = false
    end
  end

  alias tr_spk_orig_convert_escape_characters convert_escape_characters
  def convert_escape_characters(text)
    converted = tr_spk_orig_convert_escape_characters(text)
    return converted unless @tr_in_message_text

    @tr_header_rule = nil
    style = TROptions[:speaker_style].to_i
    qmode = TROptions[:dialogue_quotes].to_i
    gal_active = defined?(Window_MessageGal) && self.is_a?(Window_MessageGal)

    if (style == 2 || gal_active) && qmode == 0
      @tr_name_window.clear_speaker if @tr_name_window && !@tr_name_window.disposed?
      return converted
    end

    info = TROptions::SpeakerDelineation.parse(converted)
    unless info
      @tr_name_window.clear_speaker if @tr_name_window && !@tr_name_window.disposed?
      return converted
    end

    quoted_body = TROptions::SpeakerDelineation.apply_quote_mode(info[:body], info[:kind], qmode)
    if style == 0 && !gal_active
      @tr_name_window.set_speaker(info[:name], info[:kind]) if @tr_name_window && !@tr_name_window.disposed?
      "#{info[:leading_escapes]}#{quoted_body}"
    elsif style == 1 && !gal_active
      @tr_name_window.clear_speaker if @tr_name_window && !@tr_name_window.disposed?
      @tr_header_rule = info[:kind]
      col = (info[:kind] == :thought) ? "\eC[4]" : "\eC[14]"
      "#{info[:leading_escapes]}#{col}#{info[:name]}\eC[0]\n#{quoted_body}"
    else
      @tr_name_window.clear_speaker if @tr_name_window && !@tr_name_window.disposed?
      "#{info[:line0]}#{info[:sep] || "\n"}#{quoted_body}"
    end
  end

  alias tr_orig_clear_flags clear_flags
  def clear_flags
    tr_orig_clear_flags
    @tr_char_counter = 0
  end

  alias tr_orig_new_page new_page
  def new_page(text, pos)
    tr_orig_new_page(text, pos)
    @tr_char_counter = 0
    @show_fast = true if TROptions[:text_speed] == 2
    if @tr_header_rule && contents && !contents.disposed?
      rx = new_line_x
      rw = contents_width - rx
      if rw > 16
        c1 = (@tr_header_rule == :thought) ? Color.new(160, 220, 255, 165) : Color.new(255, 224, 132, 165)
        c2 = (@tr_header_rule == :thought) ? Color.new(160, 220, 255, 20)  : Color.new(255, 224, 132, 20)
        contents.gradient_fill_rect(rx, line_height - 1, rw, 1, c1, c2)
      end
      @tr_header_rule = nil
    end
  end

  alias tr_orig_wait_for_one_character wait_for_one_character
  def wait_for_one_character
    speed = TROptions[:text_speed]
    if speed == 2
      @show_fast = true
      return
    elsif speed == 1
      update_show_fast
      @tr_char_counter = (@tr_char_counter || 0) + 1
      Fiber.yield if !(@show_fast || @line_show_fast) && (@tr_char_counter % 3 == 0)
      return
    end
    tr_orig_wait_for_one_character
  end

  def input_pause
    self.pause = true
    wait_frames = (Input.trigger?(:C) || Input.trigger?(:B)) ? 3 : 1
    wait_frames.times do
      break if TROptions.message_skip_active?
      Fiber.yield
    end
    Fiber.yield until Input.trigger?(:B) || Input.trigger?(:C) || TROptions.message_skip_active?
    Input.update
    self.pause = false
  end

  alias tr_orig_close_and_wait close_and_wait
  def close_and_wait
    TROptions.skip_toggled = false
    tr_orig_close_and_wait
    @tr_name_window.clear_speaker if @tr_name_window && !@tr_name_window.disposed?
  end
end

if defined?(Window_MessageGal)
  class Window_MessageGal < Window_Message
    def input_pause
      self.pause = true
      wait_frames = (Input.trigger?(:C) || Input.trigger?(:B)) ? 3 : 1
      wait_frames.times do
        break if TROptions.message_skip_active? || (respond_to?(:skip_enabled?) && skip_enabled? && defined?(Saba::Gal::SKIP_BUTTON) && Input.press?(Saba::Gal::SKIP_BUTTON))
        Fiber.yield
      end
      Fiber.yield until Input.trigger?(:B) || Input.trigger?(:C) || TROptions.message_skip_active? ||
                        (respond_to?(:skip_enabled?) && skip_enabled? && defined?(Saba::Gal::SKIP_BUTTON) && Input.press?(Saba::Gal::SKIP_BUTTON))
      if self.visible == false
        self.visible = true
        Input.update
        input_pause
        return
      end
      Input.update
      self.pause = false
    end
  end
end

class Window_BattleLog < Window_Selectable
  alias tr_orig_message_speed message_speed
  def message_speed
    val = tr_orig_message_speed
    return val if val <= 0
    spd = TROptions.battle_speed_percent
    return val if spd == 100
    [(val * 100 / spd).to_i, 1].max
  end
end

class Scene_Battle < Scene_Base
  alias tr_orig_wait wait
  def wait(duration)
    d = duration.to_i
    spd = TROptions.battle_speed_percent
    if d > 0 && spd != 100
      d = [(d * 100 / spd).to_i, 1].max
    end
    tr_orig_wait(d)
  end

  alias tr_orig_abs_wait abs_wait
  def abs_wait(duration)
    d = duration.to_i
    spd = TROptions.battle_speed_percent
    if d > 0 && spd != 100
      d = [(d * 100 / spd).to_i, 1].max
    end
    tr_orig_abs_wait(d)
  end
end

class Window_ActorCommand < Window_Command
  @@tr_last_cmd = {}

  alias tr_orig_setup setup
  def setup(actor)
    tr_orig_setup(actor)
    if TROptions[:remember_command] && actor
      saved = @@tr_last_cmd[actor.id]
      if saved
        idx = @list.index { |item| item[:enabled] && item[:symbol] == saved[0] && item[:ext] == saved[1] }
        select(idx) if idx
      end
    end
  end

  alias tr_orig_process_ok process_ok
  def process_ok
    if current_item_enabled? && @actor && current_symbol
      @@tr_last_cmd[@actor.id] = [current_symbol, current_ext]
    end
    tr_orig_process_ok
  end
end

#==============================================================================
# ■ Title Screen & In-Game Menu entry points
#==============================================================================
class Window_TitleCommand < Window_Command
  alias tr_orig_make_command_list make_command_list
  def make_command_list
    tr_orig_make_command_list
    entry = {:name => "Options", :symbol => :options, :enabled => true, :ext => nil}
    idx = @list.index { |item| item[:symbol] == :shutdown }
    if idx
      @list.insert(idx, entry)
    else
      @list << entry
    end
  end

  alias tr_orig_update_placement update_placement
  def update_placement
    tr_orig_update_placement
    max_y = Graphics.height - self.height - 8
    self.y = max_y if self.y > max_y
    self.y = 0 if self.y < 0
  end
end

class Scene_Title < Scene_Base
  alias tr_orig_create_command_window create_command_window
  def create_command_window
    tr_orig_create_command_window
    @command_window.set_handler(:options, method(:command_options))
  end

  def command_options
    close_command_window
    Scene_Options.initial_category = :graphics
    SceneManager.call(Scene_Options)
  end
end

class Window_MenuCommand < Window_Command
  alias tr_orig_add_original_commands add_original_commands
  def add_original_commands
    tr_orig_add_original_commands
    existing = @list.find { |item| item[:symbol] == :hzm_vxa_audioVol }
    if existing
      existing[:name] = "Options"
    else
      add_command("Options", :options)
    end
  end
end

class Scene_Menu < Scene_MenuBase
  alias tr_orig_create_command_window create_command_window
  def create_command_window
    tr_orig_create_command_window
    @command_window.set_handler(:options, method(:command_options))
    @command_window.set_handler(:hzm_vxa_audioVol, method(:command_options))
  end

  def command_options
    Scene_Options.initial_category = :graphics
    SceneManager.call(Scene_Options)
  end
end

# Redirect any legacy calls to HZM_VXA::AudioVol::Scene_VolConfig to Scene_Options (Audio tab)
if defined?(HZM_VXA::AudioVol::Scene_VolConfig)
  module HZM_VXA
    module AudioVol
      class Scene_VolConfig < ::Scene_MenuBase
        def start
          super
          Scene_Options.initial_category = :audio
          SceneManager.goto(Scene_Options)
        end
        def terminate
          super
        end
      end
    end
  end
end

#==============================================================================
# ■ Options UI Windows & Scene
#==============================================================================
class Window_OptionsCategory < Window_HorzCommand
  def initialize
    super(0, 72)
  end

  def window_width
    Graphics.width
  end

  def col_max
    4
  end

  def make_command_list
    add_command("Graphics", :graphics)
    add_command("Audio",    :audio)
    add_command("Controls", :controls)
    add_command("Gameplay", :gameplay)
  end

  def cursor_down(wrap = false)
    process_ok if ok_enabled?
  end
end

class Window_OptionsList < Window_Selectable
  def initialize(x, y, width, height)
    @category = :graphics
    @items = []
    super(x, y, width, height)
    rebuild_items
    refresh
    select(0)
  end

  def refresh
    create_contents
    super
  end

  def category=(cat)
    return if @category == cat
    @category = cat
    rebuild_items
    select(0)
    self.top_row = 0
    refresh
    call_update_help
  end

  def item_applicable?(item)
    return true unless item
    mode = TROptions[:display_mode].to_i
    case item[:key]
    when :resolution       then mode == 0 || mode == 1
    when :resizable_window then mode == 0
    when :aspect_mode, :scale_filter then mode != 3 || TROptions::Win32.running_under_wine?
    when :always_on_top    then mode != 3
    else true
    end
  end

  def item_max
    @items ? @items.size : 0
  end

  def current_item
    @items[index]
  end

  def rebuild_items
    @items = case @category
             when :graphics then graphics_items
             when :audio    then audio_items
             when :controls then controls_items
             when :gameplay then gameplay_items
             else []
             end
  end

  def graphics_items
    [
      {:type => :cycle,  :key => :display_mode,     :label => "Display Mode",
       :help => "Windowed, Borderless, Windowed Fullscreen, Fullscreen."},
      {:type => :cycle,  :key => :resolution,       :label => "Resolution",
       :help => "Set window resolution for Windowed & Borderless modes."},
      {:type => :cycle,  :key => :aspect_mode,      :label => "Aspect Ratio",
       :help => "Keep native aspect with black bars, or Stretch to fill."},
      {:type => :cycle,  :key => :scale_filter,     :label => "Scaling Filter",
       :help => "Choose Smooth (bilinear) or Sharp (pixel-art) scaling."},
      {:type => :toggle, :key => :resizable_window, :label => "Resizable Window",
       :help => "Allow dragging window edges and maximizing the window."},
      {:type => :toggle, :key => :always_on_top,    :label => "Always on Top",
       :help => "Keep the game window above other windows."},
      {:type => :slider, :key => :brightness,       :label => "Screen Brightness",
       :min => -40, :max => 40, :step => 10,
       :help => "Adjust screen brightness (-40% to +40%)."},
      {:type => :toggle, :key => :oled_mode,        :label => "OLED Mode",
       :help => "Make near-black map tiles and battle backgrounds true black."},
      {:type => :slider, :key => :window_opacity,   :label => "Window Opacity",
       :min => 50, :max => 100, :step => 5,
       :help => "Adjust dialogue and menu window opacity."},
      {:type => :cycle,  :key => :window_theme,     :label => "Window Theme",
       :help => "Choose a color tint for dialogue and menus."},
      {:type => :cycle,  :key => :font_style,       :label => "Font Style",
       :help => "Adjust text weight, shadow, and outline style."},
      {:type => :cycle,  :key => :speaker_style,    :label => "Speaker Style",
       :help => "Name Box, Header + Rule, or Default dialogue layout."},
      {:type => :cycle,  :key => :dialogue_quotes,  :label => "Dialogue Quotes",
       :help => "Dialogue quotes: English (\"...\"), Japanese (\u300c...\u300d), or Off."},
      {:type => :toggle, :key => :screen_shake,     :label => "Screen Shake",
       :help => "Enable or disable camera shake effects."},
      {:type => :toggle, :key => :screen_flash,     :label => "Screen Flash",
       :help => "Enable or disable bright screen flash effects."},
      {:type => :toggle, :key => :show_fps,         :label => "FPS Counter",
       :help => "Show a live FPS badge in the bottom-right corner."}
    ]
  end

  def audio_items
    [
      {:type => :slider, :key => :master_volume,  :label => "Master Volume",
       :min => 0, :max => 100, :step => 5,
       :help => "Overall volume for all music and sound effects."},
      {:type => :slider, :key => :bgm_volume,     :label => "Music (BGM)",
       :min => 0, :max => 100, :step => 5,
       :help => "Volume for background music tracks."},
      {:type => :slider, :key => :bgs_volume,     :label => "Ambience (BGS)",
       :min => 0, :max => 100, :step => 5,
       :help => "Volume for ambient and environmental sound loops."},
      {:type => :slider, :key => :me_volume,      :label => "Fanfares (ME)",
       :min => 0, :max => 100, :step => 5,
       :help => "Volume for victory jingles and musical effects."},
      {:type => :slider, :key => :se_volume,      :label => "Sound Effects (SE)",
       :min => 0, :max => 100, :step => 5,
       :help => "Volume for menus, footsteps, and battle effects."},
      {:type => :toggle, :key => :mute_all,       :label => "Mute All Audio",
       :help => "Mute or unmute all audio without losing sliders."},
      {:type => :toggle, :key => :mute_unfocused, :label => "Mute When Unfocused",
       :help => "Mute audio while the game window is unfocused."}
    ]
  end

  def controls_items
    rows = [
      {:type => :preset, :key => :control_preset, :label => "Keyboard Preset",
       :help => "Switch Classic or WASD keyboard preset."}
    ]
    TROptions::ACTIONS.each do |sym, label|
      rows << {
        :type   => :bind,
        :key    => sym,
        :label  => label,
        :help   => "Press Confirm to rebind keyboard key for #{label}."
      }
    end
    rows << {
      :type  => :pad_preset,
      :key   => :pad_preset,
      :label => "Controller Preset",
      :help  => "Switch Xbox (A=OK) or Nintendo (B=OK) controller preset."
    }
    TROptions::PAD_ACTIONS.each do |sym, label|
      rows << {
        :type   => :pad_bind,
        :key    => sym,
        :label  => label,
        :help   => "Press Confirm, then press any controller button to bind."
      }
    end
    rows << {
      :type  => :action,
      :key   => :reset_controls,
      :label => "Reset All Controls",
      :help  => "Restore all keyboard and controller bindings to defaults."
    }
    rows
  end

  def gameplay_items
    [
      {:type => :toggle, :key => :always_dash,      :label => "Always Dash",
       :help => "Run by default; hold Dash to walk slowly."},
      {:type => :cycle,  :key => :text_speed,       :label => "Text Speed",
       :help => "Set dialogue speed (Normal, Fast, or Instant)."},
      {:type => :cycle,  :key => :skip_mode,        :label => "Message Skip Mode",
       :help => "Hold Message Skip, or tap to toggle skipping."},
      {:type => :cycle,  :key => :battle_speed,     :label => "Battle Speed",
       :help => "Adjust battle pacing speed (0.75x to 2.0x)."},
      {:type => :toggle, :key => :remember_command, :label => "Remember Battle Command",
       :help => "Keep the battle cursor on your last action."},
      {:type => :action, :key => :reset_all,        :label => "Reset All Options to Default",
       :help => "Restore all Graphics, Audio, Controls, and Gameplay."}
    ]
  end

  def value_text(item)
    case item[:type]
    when :toggle
      TROptions[item[:key]] ? "On" : "Off"
    when :slider
      v = TROptions[item[:key]].to_i
      item[:key] == :brightness && v > 0 ? "+#{v}%" : "#{v}%"
    when :cycle
      idx = TROptions[item[:key]].to_i
      case item[:key]
      when :display_mode then TROptions::DISPLAY_MODES[idx] || "Windowed"
      when :resolution   then (TROptions::RESOLUTIONS[idx] || TROptions::RESOLUTIONS[0])[0]
      when :aspect_mode  then TROptions::ASPECT_MODES[idx] || "Keep Native"
      when :scale_filter then TROptions::SCALE_FILTERS[idx] || "Smooth"
      when :window_theme  then (TROptions::WINDOW_THEMES[idx] || TROptions::WINDOW_THEMES[0])[0]
      when :font_style    then (TROptions::FONT_STYLES[idx] || TROptions::FONT_STYLES[0])[0]
      when :speaker_style   then TROptions::SPEAKER_STYLES[idx] || "Name Box"
      when :dialogue_quotes then TROptions::DIALOGUE_QUOTES[idx] || "English (\"...\")"
      when :text_speed   then TROptions::TEXT_SPEEDS[idx] || "Normal"
      when :skip_mode    then TROptions::SKIP_MODES[idx] || "Hold"
      when :battle_speed then (TROptions::BATTLE_SPEEDS[idx] || TROptions::BATTLE_SPEEDS[1])[0]
      else idx.to_s
      end
    when :preset
      TROptions.current_preset_name
    when :pad_preset
      TROptions.current_pad_preset_name
    when :bind
      TROptions.binding_label(item[:key])
    when :pad_bind
      TROptions.pad_binding_label(item[:key])
    else
      ""
    end
  end

  def draw_item(idx)
    item = @items[idx]
    return unless item
    rect = item_rect_for_text(idx)
    reset_font_settings

    if item[:type] == :action
      change_color(crisis_color)
      draw_text(rect, item[:label], 1)
      return
    end

    applicable = item_applicable?(item)
    change_color(normal_color, applicable)
    label_w = 224
    draw_text(rect.x, rect.y, label_w, rect.height, item[:label], 0)

    val_x = rect.x + label_w + 4
    val_w = rect.width - (label_w + 4)

    if item[:type] == :slider
      v = TROptions[item[:key]].to_i
      rate = (v - item[:min]).to_f / (item[:max] - item[:min]).to_f
      gauge_w = val_w - 64
      draw_gauge(val_x, rect.y - 2, gauge_w, rate, tp_gauge_color1, tp_gauge_color2) if gauge_w > 32
      change_color(system_color, applicable)
      draw_text(val_x + gauge_w + 4, rect.y, 60, rect.height, value_text(item), 2)
    elsif item[:type] == :bind || item[:type] == :pad_bind
      change_color(item[:type] == :pad_bind ? text_color(23) : text_color(14), applicable)
      draw_text(val_x, rect.y, val_w, rect.height, value_text(item), 2)
    else
      change_color(system_color, applicable)
      draw_text(val_x, rect.y, val_w, rect.height, "< #{value_text(item)} >", 2)
    end
  end

  def update_help
    return unless @help_window
    item = current_item
    if item
      tabs = TROptions.tab_hint_label
      hint = case item[:type]
             when :bind, :pad_bind then "Confirm: Rebind  |  #{tabs}: Tabs  |  Cancel: Back"
             when :action          then "Confirm: Execute  |  #{tabs}: Tabs  |  Cancel: Back"
             else                       "Left/Right: Change  |  #{tabs}: Tabs  |  Cancel: Back"
             end
      @help_window.set_text("#{item[:help]}\n\\C[8]#{hint}\\C[0]")
    else
      @help_window.clear
    end
  end

  def ok_enabled?
    true
  end

  def cursor_right(wrap = false)
    adjust_current(1)
  end

  def cursor_left(wrap = false)
    adjust_current(-1)
  end

  def process_ok
    item = current_item
    return unless item
    case item[:type]
    when :bind, :pad_bind
      Sound.play_ok
      call_handler(:rebind)
    when :action
      Sound.play_ok
      call_handler(:action)
    when :toggle, :cycle, :preset, :pad_preset
      adjust_current(1)
    when :slider
      Sound.play_ok if item[:key] == :se_volume || item[:key] == :master_volume
    end
  end

  def adjust_current(delta)
    item = current_item
    return unless item
    changed = false
    case item[:type]
    when :toggle
      TROptions[item[:key]] = !TROptions[item[:key]]
      changed = true
    when :slider
      old_v = TROptions[item[:key]].to_i
      new_v = TROptions.clamp(old_v + delta * item[:step], item[:min], item[:max])
      if new_v != old_v
        TROptions[item[:key]] = new_v
        changed = true
      end
    when :cycle
      count = cycle_count(item[:key])
      old_v = TROptions[item[:key]].to_i
      new_v = (old_v + delta) % count
      if new_v != old_v
        TROptions[item[:key]] = new_v
        changed = true
      end
    when :preset
      cur = TROptions.current_preset_index
      nxt = (cur == 0 ? 1 : 0)
      TROptions.set_preset(nxt)
      Sound.play_cursor
      refresh
      update_help
      return
    when :pad_preset
      cur = TROptions.current_pad_preset_index
      nxt = (cur == 0 ? 1 : 0)
      TROptions.set_pad_preset(nxt)
      Sound.play_cursor
      refresh
      update_help
      return
    end

    return unless changed
    apply_change(item[:key])
    Sound.play_cursor
    if item[:key] == :display_mode
      refresh
    else
      redraw_item(index)
    end
  end

  def cycle_count(key)
    case key
    when :display_mode then TROptions::DISPLAY_MODES.size
    when :resolution   then TROptions::RESOLUTIONS.size
    when :aspect_mode  then TROptions::ASPECT_MODES.size
    when :scale_filter then TROptions::SCALE_FILTERS.size
    when :window_theme  then TROptions::WINDOW_THEMES.size
    when :font_style    then TROptions::FONT_STYLES.size
    when :speaker_style   then TROptions::SPEAKER_STYLES.size
    when :dialogue_quotes then TROptions::DIALOGUE_QUOTES.size
    when :text_speed   then TROptions::TEXT_SPEEDS.size
    when :skip_mode    then TROptions::SKIP_MODES.size
    when :battle_speed then TROptions::BATTLE_SPEEDS.size
    else 2
    end
  end

  def apply_change(key)
    case key
    when :display_mode, :resolution, :resizable_window, :always_on_top
      TROptions.apply_display(true)
    when :aspect_mode, :scale_filter
      TROptions::Scaler.mark_dirty
    when :brightness, :show_fps
      TROptions::Overlay.refresh
    when :window_opacity
      TROptions.bump_window_opacity
    when :font_style
      TROptions.apply_font_style
      call_handler(:font_changed)
    when :master_volume, :bgm_volume, :bgs_volume, :mute_all, :mute_unfocused
      TROptions.apply_audio_live
    end
    TROptions.save
  end
end

class Window_KeyCapture < Window_Base
  def initialize
    w = 420
    h = 120
    super((Graphics.width - w) / 2, (Graphics.height - h) / 2, w, h)
    @tr_fixed_opacity = true
    self.back_opacity = 245
    self.z = 300
    hide
  end

  def show_prompt(label, sym, seconds_left, is_pad = false)
    contents.clear
    reset_font_settings
    change_color(system_color)
    draw_text(0, 0, contents_width, line_height, "Rebind: #{label}", 1)
    change_color(normal_color)
    prompt = if is_pad
               TROptions::InputHook.pad_connected? ? "Press any controller button..." : "No XInput controller detected..."
             else
               "Press any new key..."
             end
    draw_text(0, 32, contents_width, line_height, prompt, 1)
    change_color(text_color(8))
    cancel_hint = (!is_pad && sym == :B) ? "Wait #{seconds_left}s to cancel" : "Press Esc or wait #{seconds_left}s to cancel"
    draw_text(0, 64, contents_width, line_height, cancel_hint, 1)
    show
  end
end

class Scene_Options < Scene_MenuBase
  class << self
    attr_accessor :initial_category
  end

  def start
    super
    create_help_window
    create_category_window
    create_options_window
    create_capture_window
    if Scene_Options.initial_category
      cat = Scene_Options.initial_category
      Scene_Options.initial_category = nil
      idx = [:graphics, :audio, :controls, :gameplay].index(cat)
      if idx
        @category_window.select(idx)
        @options_window.category = cat
      end
    end
    @capture_action = nil
    @capture_wait_release = false
    @capture_frames = 0
  end

  def category_help_text
    tabs = TROptions.tab_hint_label
    "Select a category with Left/Right and press Confirm.\n\\C[8]#{tabs} switches tabs anytime. Cancel saves and returns.\\C[0]"
  end

  def create_help_window
    @help_window = Window_Help.new(2)
    @help_window.set_text(category_help_text)
  end

  def create_category_window
    @category_window = Window_OptionsCategory.new
    @category_window.set_handler(:ok,       method(:on_category_ok))
    @category_window.set_handler(:cancel,   method(:on_options_exit))
    @category_window.set_handler(:pagedown, method(:next_category_bar))
    @category_window.set_handler(:pageup,   method(:prev_category_bar))
  end

  def create_options_window
    wy = @category_window.y + @category_window.height
    wh = Graphics.height - wy
    @options_window = Window_OptionsList.new(0, wy, Graphics.width, wh)
    @options_window.help_window = @help_window
    @options_window.set_handler(:cancel,       method(:on_list_cancel))
    @options_window.set_handler(:pagedown,     method(:next_category))
    @options_window.set_handler(:pageup,       method(:prev_category))
    @options_window.set_handler(:rebind,       method(:start_key_capture))
    @options_window.set_handler(:action,       method(:run_list_action))
    @options_window.set_handler(:font_changed, method(:refresh_all_windows))
    @options_window.deactivate
  end

  def create_capture_window
    @capture_window = Window_KeyCapture.new
  end

  def update
    if @capture_action
      update_basic
      update_key_capture
      return
    end
    super
    if @category_window.active && @options_window
      @options_window.category = @category_window.current_symbol
    end
  end

  def on_category_ok
    @options_window.category = @category_window.current_symbol
    @category_window.deactivate
    @options_window.activate
    @options_window.update_help
  end

  def on_list_cancel
    @options_window.deactivate
    @category_window.activate
    @help_window.set_text(category_help_text)
  end

  def next_category_bar
    idx = (@category_window.index + 1) % @category_window.item_max
    @category_window.select(idx)
    @options_window.category = @category_window.current_symbol
    @category_window.activate
  end

  def prev_category_bar
    idx = (@category_window.index - 1) % @category_window.item_max
    @category_window.select(idx)
    @options_window.category = @category_window.current_symbol
    @category_window.activate
  end

  def next_category
    idx = (@category_window.index + 1) % @category_window.item_max
    @category_window.select(idx)
    @options_window.category = @category_window.current_symbol
    @options_window.activate
  end

  def prev_category
    idx = (@category_window.index - 1) % @category_window.item_max
    @category_window.select(idx)
    @options_window.category = @category_window.current_symbol
    @options_window.activate
  end

  def start_key_capture
    item = @options_window.current_item
    return unless item && (item[:type] == :bind || item[:type] == :pad_bind)
    @capture_action = item
    @capture_is_pad = (item[:type] == :pad_bind)
    @capture_wait_release = true
    @capture_wait_frames = 45 # Cap wait-release at 0.75s so drifting triggers never soft-lock
    @capture_frames = 240 # 4 seconds at 60 FPS
    @options_window.deactivate
    TROptions::InputHook.capturing = true
    TROptions::InputHook.flush_latches
    @capture_window.show_prompt(item[:label], item[:key], 4, @capture_is_pad)
  end

  def update_key_capture
    if @capture_wait_release
      vk = TROptions::InputHook.newly_pressed_vk
      if vk == 0x1B && (@capture_is_pad || @capture_action[:key] != :B)
        Sound.play_cancel
        finish_key_capture(nil)
        return
      end
      @capture_wait_frames -= 1
      if !(TROptions::InputHook.any_vk_down? || TROptions::InputHook.any_pad_down?) || @capture_wait_frames <= 0
        @capture_wait_release = false
        TROptions::InputHook.flush_latches
      end
      return
    end

    @capture_frames -= 1
    if @capture_frames <= 0
      Sound.play_cancel
      finish_key_capture(nil)
      return
    end
    secs = (@capture_frames + 59) / 60
    @capture_window.show_prompt(@capture_action[:label], @capture_action[:key], [secs, 1].max, @capture_is_pad) if @capture_frames % 30 == 0

    if @capture_is_pad
      vk = TROptions::InputHook.newly_pressed_vk
      if vk == 0x1B
        Sound.play_cancel
        finish_key_capture(nil)
        return
      end
      pad_bit = TROptions::InputHook.newly_pressed_pad
      return unless pad_bit
      TROptions.rebind_pad(@capture_action[:key], pad_bit)
      Sound.play_ok
      finish_key_capture(pad_bit)
      return
    end

    vk = TROptions::InputHook.newly_pressed_vk
    return unless vk

    if vk == 0x1B && @capture_action[:key] != :B
      Sound.play_cancel
      finish_key_capture(nil)
      return
    end

    TROptions.rebind_primary(@capture_action[:key], vk)
    Sound.play_ok
    finish_key_capture(vk)
  end

  def finish_key_capture(_vk)
    @capture_action = nil
    @capture_is_pad = false
    @capture_window.hide
    # Wait briefly until captured key/button is released so it doesn't re-trigger menu
    20.times do
      update_basic
      break unless TROptions::InputHook.any_vk_down? || TROptions::InputHook.any_pad_down?
    end
    TROptions::InputHook.capturing = false
    TROptions::InputHook.flush_latches
    TROptions::InputHook.suppress_held_triggers
    @options_window.refresh
    @options_window.activate
    @options_window.update_help
  end

  def run_list_action
    item = @options_window.current_item
    return unless item
    if item[:key] == :reset_controls
      TROptions.set_preset(0)
      TROptions.set_pad_preset(0)
      @options_window.refresh
      @options_window.activate
      @options_window.update_help
    elsif item[:key] == :reset_all
      TROptions.reset_all
      refresh_all_windows
      @options_window.activate
    end
  end

  def refresh_options_list
    @options_window.refresh if @options_window && !@options_window.disposed?
  end

  def refresh_all_windows
    @help_window.refresh
    @category_window.refresh
    @options_window.refresh
    @options_window.update_help
  end

  def on_options_exit
    TROptions.save
    return_scene
  end
end



#==============================================================================
# ■ Initialize options at boot (before Main runs SceneManager.run)
#==============================================================================
module SceneManager
  class << self
    alias tr_orig_run run
    alias tr_orig_snapshot_for_background snapshot_for_background

    def run
      TROptions.init
      TROptions::EnglishFixes.apply if defined?(TROptions::EnglishFixes)
      TROptions::InputHook.reset_for_scene_run
      TROptions.skip_toggled = false
      TROptions::AudioHook.last_bgm = nil
      TROptions::AudioHook.last_bgs = nil
      TROptions::Overlay.refresh
      tr_orig_run
    end

    def snapshot_for_background
      TROptions::Overlay.with_hidden { tr_orig_snapshot_for_background }
    end
  end
end

TROptions.init
at_exit { TROptions::Scaler.shutdown rescue nil }
