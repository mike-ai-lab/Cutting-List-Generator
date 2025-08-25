# Cutting List Generator V2 - Advanced Version
# Comprehensive Cutting List Generator for SketchUp with Color Coding and Face Highlighting
# Version: 2.0
# 
# Loading command for SketchUp Console:
# load 'C:/Users/mshke/AppData/Roaming/SketchUp/SketchUp 2025/SketchUp/Plugins/cutting_list_generator/cutting_list_v2_advanced.rb'

require 'sketchup.rb'

module CuttingListGenerator
  module V2Advanced
    
    # Extension information
    EXTENSION_NAME = "Cutting List Generator V2 (Advanced)"
    VERSION = "2.0"
    
    # Color palette for piece identification
    COLORS = [
      [255, 0, 0],     # Red
      [0, 255, 0],     # Green
      [0, 0, 255],     # Blue
      [255, 255, 0],   # Yellow
      [255, 0, 255],   # Magenta
      [0, 255, 255],   # Cyan
      [255, 128, 0],   # Orange
      [128, 0, 255],   # Purple
      [255, 192, 203], # Pink
      [0, 128, 0],     # Dark Green
      [128, 128, 128], # Gray
      [255, 165, 0],   # Orange Red
      [75, 0, 130],    # Indigo
      [238, 130, 238], # Violet
      [255, 20, 147],  # Deep Pink
      [0, 191, 255],   # Deep Sky Blue
      [50, 205, 50],   # Lime Green
      [255, 69, 0],    # Red Orange
      [186, 85, 211],  # Medium Orchid
      [255, 215, 0]    # Gold
    ]
    
    # Main class for the cutting list functionality
    class CuttingListTool
      @@processed_entity = nil
      @@face_mapping = {}
      @@dialog = nil
      
      def self.generate_cutting_list
        model = Sketchup.active_model
        selection = model.selection
        
        # Check if something is selected
        if selection.empty?
          UI.messagebox("Please select a Group or Component first.")
          return
        end
        
        # Check if only one item is selected
        if selection.length > 1
          UI.messagebox("Please select only one Group or Component.")
          return
        end
        
        selected_entity = selection.first
        
        # Check if selection is a Group or Component
        unless selected_entity.is_a?(Sketchup::Group) || selected_entity.is_a?(Sketchup::ComponentInstance)
          UI.messagebox("Please select a Group or Component.")
          return
        end
        
        # Create a duplicate for processing
        duplicate_entity = create_duplicate(selected_entity)
        
        # Make component unique if it's a component instance
        if duplicate_entity.is_a?(Sketchup::ComponentInstance)
          duplicate_entity.make_unique
        end
        
        # Store reference to processed entity
        @@processed_entity = duplicate_entity
        
        # Generate the cutting list
        cutting_list = process_entity(duplicate_entity)
        
        # Apply colors to faces
        apply_colors_to_faces(duplicate_entity, cutting_list)
        
        # Display results
        display_cutting_list(cutting_list)
        
        # Log to console for inspection
        puts "=== Cutting List Generator V2 ADVANCED - Processing Complete ==="
        puts "Selected entity: #{selected_entity.class}"
        puts "Processed duplicate entity: #{duplicate_entity.class}"
        puts "Total unique pieces: #{cutting_list.length}"
        cutting_list.each do |piece|
          puts "Piece #{piece[:id]}: #{piece[:width]}mm × #{piece[:height]}mm (Qty: #{piece[:quantity]}) - Color: RGB(#{piece[:color].join(',')})"
        end
        puts "=== End of Cutting List ==="
      end
      
      def self.highlight_faces(piece_id)
        return unless @@processed_entity && @@face_mapping[piece_id]
        
        model = Sketchup.active_model
        
        # Clear current selection
        model.selection.clear
        
        # Add faces to selection for highlighting
        faces_to_highlight = @@face_mapping[piece_id]
        faces_to_highlight.each do |face|
          model.selection.add(face) if face.valid?
        end
        
        puts "Highlighted #{faces_to_highlight.length} faces for Piece #{piece_id}"
      end
      
      private
      
      def self.create_duplicate(entity)
        model = Sketchup.active_model
        
        # Get the transformation of the original entity
        original_transform = entity.transformation
        
        # Calculate offset position (place duplicate next to original)
        bounds = entity.bounds
        offset_distance = bounds.width + (bounds.width * 0.1) # 10% spacing
        offset_vector = Geom::Vector3d.new(offset_distance, 0, 0)
        new_transform = Geom::Transformation.translation(offset_vector) * original_transform
        
        # Create the duplicate
        if entity.is_a?(Sketchup::Group)
          duplicate = model.entities.add_group(entity.entities.to_a)
          duplicate.transformation = new_transform
        elsif entity.is_a?(Sketchup::ComponentInstance)
          duplicate = model.entities.add_instance(entity.definition, new_transform)
        end
        
        duplicate
      end
      
      def self.process_entity(entity)
        faces = []
        
        # Get all faces from the entity
        if entity.is_a?(Sketchup::Group)
          faces = entity.entities.grep(Sketchup::Face)
        elsif entity.is_a?(Sketchup::ComponentInstance)
          faces = entity.definition.entities.grep(Sketchup::Face)
        end
        
        puts "DEBUG: Found #{faces.length} faces in the entity"
        
        # Process each face to get dimensions
        face_data = []
        faces.each_with_index do |face, index|
          dimensions = calculate_face_dimensions(face)
          if dimensions
            face_data << {
              face: face,
              width: dimensions[:width],
              height: dimensions[:height]
            }
            puts "DEBUG: Face #{index + 1} dimensions: #{dimensions[:width]}mm × #{dimensions[:height]}mm"
          else
            puts "DEBUG: Face #{index + 1} - Could not calculate dimensions"
          end
        end
        
        puts "DEBUG: Total processable faces: #{face_data.length}"
        
        # Group identical dimensions and count quantities
        grouped_dimensions = {}
        face_data.each do |data|
          # Create a key for grouping (ensure consistent ordering)
          key = [data[:width], data[:height]].sort.join("x")
          
          if grouped_dimensions[key]
            grouped_dimensions[key][:quantity] += 1
            grouped_dimensions[key][:faces] << data[:face]
          else
            grouped_dimensions[key] = {
              width: data[:width],
              height: data[:height],
              quantity: 1,
              faces: [data[:face]]
            }
          end
        end
        
        # Convert to array with piece IDs and colors
        cutting_list = []
        piece_id = 1
        color_index = 0
        
        grouped_dimensions.each do |key, data|
          color = COLORS[color_index % COLORS.length]
          
          cutting_list << {
            id: piece_id,
            width: data[:width],
            height: data[:height],
            quantity: data[:quantity],
            color: color,
            faces: data[:faces]
          }
          
          # Store face mapping for highlighting
          @@face_mapping[piece_id] = data[:faces]
          
          piece_id += 1
          color_index += 1
        end
        
        cutting_list
      end
      
      def self.calculate_face_dimensions(face)
        # Get the vertices of the face's outer loop
        vertices = face.outer_loop.vertices
        
        # For rectangular faces (4 vertices)
        if vertices.length == 4
          # Get the positions of all vertices
          points = vertices.map { |v| v.position }
          
          # Calculate distances between consecutive vertices
          distances = []
          4.times do |i|
            next_i = (i + 1) % 4
            distance = points[i].distance(points[next_i])
            distances << (distance * 25.4).round(1) # Convert to mm
          end
          
          # For a rectangle, opposite sides should be equal
          unique_distances = distances.uniq.sort
          
          if unique_distances.length == 2
            return {
              width: unique_distances[1],  # larger dimension
              height: unique_distances[0]  # smaller dimension
            }
          elsif unique_distances.length == 1
            # Square
            return {
              width: unique_distances[0],
              height: unique_distances[0]
            }
          end
        end
        
        # For non-rectangular faces, use bounding box as fallback
        bounds = face.bounds
        width = (bounds.width * 25.4).round(1)
        height = (bounds.height * 25.4).round(1)
        
        if width > 0 && height > 0
          return { width: width, height: height }
        end
        
        nil
      end
      
      def self.apply_colors_to_faces(entity, cutting_list)
        model = Sketchup.active_model
        
        cutting_list.each do |piece|
          # Create material for this piece
          material_name = "CuttingList_Piece_#{piece[:id]}"
          material = model.materials[material_name]
          
          if material.nil?
            material = model.materials.add(material_name)
            material.color = Sketchup::Color.new(piece[:color][0], piece[:color][1], piece[:color][2])
          end
          
          # Apply material to faces
          piece[:faces].each do |face|
            face.material = material if face.valid?
          end
        end
      end
      
      def self.display_cutting_list(cutting_list)
        if cutting_list.empty?
          UI.messagebox("No valid faces found in the selected entity.")
          return
        end
        
        # Create HTML content for the dialog
        html_content = generate_html_table(cutting_list)
        
        # Create and show dialog
        @@dialog = UI::HtmlDialog.new(
          {
            :dialog_title => "Cutting List Generator V2 (Advanced)",
            :preferences_key => "cutting_list_v2_advanced",
            :scrollable => true,
            :resizable => true,
            :width => 600,
            :height => 500,
            :left => 200,
            :top => 200,
            :min_width => 500,
            :min_height => 400,
            :max_width => 1000,
            :max_height => 800,
            :style => UI::HtmlDialog::STYLE_DIALOG
          }
        )
        
        # Add callback for row clicks
        @@dialog.add_action_callback("highlight_piece") do |context, piece_id|
          highlight_faces(piece_id.to_i)
        end
        
        @@dialog.set_html(html_content)
        @@dialog.show
      end
      
      def self.generate_html_table(cutting_list)
        html = <<-HTML
<!DOCTYPE html>
<html>
<head>
    <title>Cutting List V2 Advanced</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            margin: 20px;
            background-color: #f5f5f5;
        }
        .header {
            text-align: center;
            color: #333;
            margin-bottom: 20px;
        }
        .version {
            color: #666;
            font-size: 12px;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            background-color: white;
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
        }
        th, td {
            border: 1px solid #ddd;
            padding: 12px;
            text-align: center;
        }
        th {
            background-color: #4CAF50;
            color: white;
            font-weight: bold;
        }
        tr:nth-child(even) {
            background-color: #f9f9f9;
        }
        tr:hover {
            background-color: #e3f2fd;
            cursor: pointer;
        }
        .color-box {
            display: inline-block;
            width: 20px;
            height: 20px;
            border: 1px solid #333;
            margin-right: 8px;
            vertical-align: middle;
        }
        .summary {
            margin-top: 20px;
            padding: 10px;
            background-color: #e8f5e8;
            border-radius: 4px;
        }
        .instructions {
            margin-bottom: 15px;
            padding: 10px;
            background-color: #fff3cd;
            border-radius: 4px;
            font-size: 14px;
        }
    </style>
    <script>
        function highlightPiece(pieceId) {
            window.sketchup.highlight_piece(pieceId);
        }
    </script>
</head>
<body>
    <div class="header">
        <h2>Cutting List Generator (ADVANCED)</h2>
        <div class="version">Version 2.0</div>
    </div>
    
    <div class="instructions">
        <strong>Instructions:</strong> Click on any row to highlight the corresponding faces in SketchUp.
    </div>
    
    <table>
        <thead>
            <tr>
                <th>Piece ID</th>
                <th>Color</th>
                <th>Width (mm)</th>
                <th>Height (mm)</th>
                <th>Quantity</th>
            </tr>
        </thead>
        <tbody>
HTML

        cutting_list.each do |piece|
          color_style = "background-color: rgb(#{piece[:color].join(',')});"
          rgb_text = "RGB(#{piece[:color].join(',')})"
          
          html += <<-HTML
            <tr onclick="highlightPiece(#{piece[:id]})" style="cursor: pointer;">
                <td><strong>#{piece[:id]}</strong></td>
                <td>
                    <span class="color-box" style="#{color_style}"></span>
                    #{rgb_text}
                </td>
                <td>#{piece[:width]}</td>
                <td>#{piece[:height]}</td>
                <td>#{piece[:quantity]}</td>
            </tr>
HTML
        end

        total_pieces = cutting_list.sum { |piece| piece[:quantity] }
        unique_pieces = cutting_list.length

        html += <<-HTML
        </tbody>
    </table>
    
    <div class="summary">
        <strong>Summary:</strong><br>
        Unique piece types: #{unique_pieces}<br>
        Total pieces: #{total_pieces}<br>
        <br>
        <strong>Features:</strong><br>
        • Duplicate created next to original<br>
        • Color-coded faces for easy identification<br>
        • Click rows to highlight faces in SketchUp<br>
        • Numeric piece IDs (unlimited scaling)
    </div>
</body>
</html>
HTML

        html
      end
    end
    
    # Create menu item
    def self.create_menu
      menu = UI.menu("Plugins")
      menu.add_item("#{EXTENSION_NAME}") {
        CuttingListTool.generate_cutting_list
      }
    end
    
    # Initialize the extension
    def self.initialize_extension
      create_menu
      puts "#{EXTENSION_NAME} loaded successfully!"
      puts "Loading command: load 'C:/Users/mshke/AppData/Roaming/SketchUp/SketchUp 2025/SketchUp/Plugins/cutting_list_generator/cutting_list_v2_advanced.rb'"
    end
  end
end

# Initialize the extension when loaded
CuttingListGenerator::V2Advanced.initialize_extension