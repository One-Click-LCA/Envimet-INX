module Envimet::EnvimetInx
  module Prompt

    # Urban structures of the surrounding area. The position in the list is the
    # number in the INX file (TUrbanStructure of ENVI-met): append only.
    URBAN_STRUCTURES = [
      "Compact high-rise",
      "Compact mid-rise",
      "Compact low-rise",
      "Open high-rise",
      "Open mid-rise",
      "Open low-rise",
      "Lightweight low-rise",
      "Large low-rise",
      "Sparsely built",
      "Heavy industry",
      "European perimeter block",
      "Open row housing",
      "Historic dense core / old town",
      "Dense high-rise residential (tower blocks)",
      "Dense low-rise vernacular (shophouse / hutong)",
      "Downtown high-rise core (CBD)",
      "Detached suburban housing",
      "Urban park / green space",
      "Dense trees / forest",
      "Scattered trees",
      "Bush, scrub",
      "Low plants / grassland",
      "Cropland / agriculture",
      "Wetland / marsh",
      "Bare soil or sand",
      "Bare rock or paved",
      "Open water"
    ].freeze
    # What ENVI-met assumes for a file without a surrounding area
    DEFAULT_URBAN_STRUCTURE = "Compact mid-rise"

    # Indoor climate of a building and its number in the INX file
    INDOOR_MODES = {
      "Use the setting for the whole simulation" => -1,
      "Free-running - no heating, no cooling" => 0,
      "Heated, windows can be opened" => 1,
      "Mixed mode - windows first, cooling as backup" => 2,
      "Fully conditioned - sealed, heated and cooled" => 3
    }.freeze

    # Use of a building and its number in the INX file
    BUILDING_USES = {
      "Not stated - mixed use" => 0,
      "Residential - occupied 17:00 to 08:00" => 1,
      "Office - occupied 08:00 to 17:00" => 2,
      "Hall / single storey - warehouse, sports hall, church" => 4
    }.freeze

    # UI of the surrounding area
    # @param values [Hash] current values, nil for the standard ones
    # @return [Hash] use, left, right, front and rear; nil if cancelled
    def self.show_surrounding_prompt(values=nil)
      default = URBAN_STRUCTURES.index(DEFAULT_URBAN_STRUCTURE)
      values ||= { use: 1, left: default, right: default,
        front: default, rear: default }
      borders = [:left, :right, :front, :rear]

      prompts = [
        "Use surrounding area (Y/N)",
        "Left border (West)",
        "Right border (East)",
        "Front border (South)",
        "Rear border (North)"
      ]
      defaults = [values[:use] == 1 ? "Y" : "N"] +
        borders.map { |b| URBAN_STRUCTURES[values[b]] }
      options = ["Y|N"] + [URBAN_STRUCTURES.join("|")] * 4

      input = UI.inputbox(prompts,
        defaults,
        options,
        "Surrounding Area",
        MB_OK)
      return unless input

      res = { use: input.first == "Y" ? 1 : 0 }
      borders.each_with_index do |b, i|
        res[b] = URBAN_STRUCTURES.index(input[i + 1])
      end
      res
    end

    def self.get_grid_selection
      prompts = [
        "Type",
      ]

      defaults = [
        "equidistant"
      ]
      
      grid_type = Geometry::Grid::GRID_TYPE

      options = [grid_type.join("|")]

      input = UI.inputbox(prompts, 
        defaults,
        options, 
        "Select Grid Type", 
        MB_OK)
      
      input.first if input && !input.join.empty? 
    end

    # UI of the grid
    # @param bbox [Array] min point and max point
    # @param type [String] grid type to use 'equidistant', 'telescope' or 'combined'
    # @param type [Hash] default values (others grid info)
    # @return [Array, Hash] min point, max point, grid info 
    def self.get_grid_by_prompt(bbox, type, values=nil)
      message = nil
      others = nil

      if type == "equidistant"
        defaults = [15, 3.0, 3.0, 3.0, 0.0]
        unless values.nil?
          defaults = [
            values[:num_z],
            values[:dim_x],
            values[:dim_y],
            values[:dim_z],
            values[:rotation]
          ]
        end

        prompts = [
          "Num Z cells", 
          "Dim X(m)", 
          "Dim Y(m)", 
          "Dim Z(m)",
          "Rotation(0°-360° clockwise) [0.0 North]:"]
        results = UI.inputbox(prompts, 
          defaults, 
          "Create Equidistant Grid")

        if results
          num_z, dim_x, dim_y, dim_z, rotation = results
          others = { 
            grid_type: type.to_sym,
            dim_x: dim_x,
            dim_y: dim_y,
            dim_z: dim_z,
            num_z: num_z,
            rotation: rotation
          }
          return bbox, others
        end
      else
        type == "telescope" ? 
          message = "Create Telescope Grid" :
          message = "Create Combined Grid"
      
        defaults = [15, 3.0, 3.0, 3.0, 6.0, 8.0, 0.0]
        unless values.nil?
          defaults = [
            values[:num_z],
            values[:dim_x],
            values[:dim_y],
            values[:dim_z],
            values[:start_telescope_height],
            values[:telescope],
            values[:rotation]
          ]
        end

        prompts = [
          "Num Z cells", 
          "Dim X(m)", 
          "Dim Y(m)", 
          "Dim Z(m)", 
          "Start Telescope Height", 
          "Telescope",
          "Rotation(0°-360° clockwise) [0.0 North]:"
        ]
        results = UI.inputbox(prompts, 
          defaults, 
          message)

        if results
          num_z, dim_x, dim_y, dim_z, \
            start_telescope, telescope, rotation = results
          others = { 
            grid_type: type.to_sym,
            num_z: num_z,
            dim_x: dim_x,
            dim_y: dim_y,
            dim_z: dim_z,
            telescope: telescope,
            start_telescope_height: start_telescope,
            rotation: rotation
          }
          return bbox, others
        end
      end
    end


    def self.is_custom_code_correct?(code, default="000000")
      code.length == 6 && code != default
    end

    # Select type by prompt
    def self.select_by_type_prompt
      prompts = [
        "Type",
      ]

      defaults = [
        "building"
      ]
      
      envimet_type = [
        "building",
        "grid",
        "soil",
        "simple_plant",
        "plant3d",
        "terrain",
        "source",
        "receptor"
      ].sort

      options = [envimet_type.join("|")]

      input = UI.inputbox(prompts, 
        defaults,
        options, 
        "Select Envimet Entities", 
        MB_OK)
      
      input.first if input && !input.join.empty?
    end

    # UI of the building
    # @return [Tuple] tuple with inputs for group 
    def self.show_building_prompt
      keyword = "building"
      gkeyword = "greening"

      # get materials
      wall = Envimet::EnvimetInx.preparation.materials[keyword].keys.sort
      greening = Envimet::EnvimetInx.preparation.materials[gkeyword].keys.sort

      prompts = [
        "Name", 
        "Wall Material", 
        "Roof Material", 
        "Green Wall Material", 
        "Green Roof Material",
        "BSF (Y/N)",
        "Indoor Climate",
        "Building Use",
        "[OPTIONAL] Custom Wall Material Code (E.g. 0000CM)",
        "[OPTIONAL] Custom Roof Material Code (E.g. 0000CM)",
        "[OPTIONAL] Custom Green Wall Material Material Code (E.g. 0000CM)",
        "[OPTIONAL] Custom Green Roof Material Code (E.g. 0000CM)",
      ]

      defaults = [
        "SKP BUILDING",
        "DEFAULT", 
        "DEFAULT", 
        "DEFAULT",
        "DEFAULT",
        "N",
        INDOOR_MODES.keys.first,
        BUILDING_USES.keys.first,
        "000000",
        "000000",
        "000000",
        "000000",
      ]
      
      options = ["", 
        wall.join("|"), 
        wall.join("|"), 
        greening.join("|"), 
        greening.join("|"),
        "Y|N",
        INDOOR_MODES.keys.join("|"),
        BUILDING_USES.keys.join("|")
      ]

      input = UI.inputbox(prompts, 
        defaults,
        options, 
        "Create Envimet Building", 
        MB_OK)

      if input && !input.join.empty?
        n, w, r, gw, gr, ibsf, indoor, use, cw, cr, cgw, cgr = input

        w = is_custom_code_correct?(cw) ? cw \
          : Envimet::EnvimetInx.preparation.materials[keyword][w]
        r = is_custom_code_correct?(cr) ? cr \
          : Envimet::EnvimetInx.preparation.materials[keyword][r]
        gw = is_custom_code_correct?(cgw) ? cgw \
          : Envimet::EnvimetInx.preparation.materials[gkeyword][gw]
        gr = is_custom_code_correct?(cgr) ? cgr \
          : Envimet::EnvimetInx.preparation.materials[gkeyword][gr]

        bsf = (ibsf == "Y") ? "1" : "0"

        UI.messagebox("[ENVIMET]: Building #{n} #{w} #{r} #{gw} #{gr}")

        return n, w, r, gw, gr, bsf, INDOOR_MODES[indoor], BUILDING_USES[use]
      end
    end

    def self.show_receptor_prompt
      prompts = [
        "Unique Name"
      ]

      defaults = [
        "SKP RECEPTOR #{rand(0...999999)}"
      ]
      
      options = []

      input = UI.inputbox(prompts, 
        defaults,
        options, 
        "Create Envimet Receptor", 
        MB_OK)

      if input && !input.join.empty?
        name = input.first
        
        name
      end
    end

    # Common 2D elements
    # @param keyword [string] type to select 
    # @return [string] material for group
    def self.show_common_prompt(keyword)
      # get materials
      material = Envimet::EnvimetInx.preparation.materials[keyword].keys.sort

      prompts = [
        "Material", 
        "[OPTIONAL] Custom Material Code (E.g. 0000CM)"
      ]

      defaults = [
        "DEFAULT", 
        "000000"
      ]
      
      options = [
        material.join("|") 
      ]

      input = UI.inputbox(prompts, 
        defaults,
        options, 
        "Create Envimet #{keyword.capitalize}", 
        MB_OK)
      
      if input && !input.join.empty?
        mat, custom_mat = input

        m = is_custom_code_correct?(custom_mat) ? custom_mat \
          : Envimet::EnvimetInx.preparation.materials[keyword][mat]

        UI.messagebox("[ENVIMET]: #{keyword.capitalize} #{mat}")
        return m
      end
    end

    # Show plant3d prompt
    def self.show_plant3d_prompt
      res = show_common_prompt("plant3d")
      res unless res.nil?
    end

    # Show soil prompt
    def self.show_soil_prompt
      res = show_common_prompt("soil")
      res unless res.nil?
    end

    # Show simple plant prompt
    def self.show_simple_plant_prompt
      res = show_common_prompt("simple_plant")
      res unless res.nil?
    end

    # Show source prompt
    def self.show_source_prompt
      res = show_common_prompt("source")
      res unless res.nil?
    end

    # Show rotation prompt
    def self.show_rotation_prompt
      prompts = [
        "Rotation(0°-360° clockwise) [0.0 North]:"
      ]
      defaults = [0.0]
      options = []

      input = UI.inputbox(prompts, 
        defaults,
        options, 
        "Edit Grid rotation", 
        MB_OK)
      
      if input && !input.join.empty?
        UI.messagebox("[ENVIMET]: Grid rotation updated.")
        return input.first
      end
    end

    # Show z cells prompt
    def self.show_z_cells_prompt
      prompts = [
        "Number of z cells:"
      ]
      defaults = [15]
      options = []

      input = UI.inputbox(prompts, 
        defaults,
        options, 
        "Edit Grid z cells", 
        MB_OK)
      
      if input && !input.join.empty?
        UI.messagebox("[ENVIMET]: Grid z cells updated.")
        return input.first
      end
    end
  end # end Prompt
end # end Envimet::EnvimetInx