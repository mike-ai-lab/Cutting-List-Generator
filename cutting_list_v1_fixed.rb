# Cutting List Generator V1 - FIXED VERSION
# Simple Cutting List Generator for SketchUp
# Version: 1.1 (Fixed)
# 
# Loading command for SketchUp Console:
# load 'C:/Users/mshke/AppData/Roaming/SketchUp/SketchUp 2025/SketchUp/Plugins/cutting_list_generator/cutting_list_v1_fixed.rb'

require 'sketchup.rb'

module CuttingListGenerator
  module V1Fixed
    
    # Extension information
    EXTENSION_NAME = "Cutting List Generator V1 (Fixed)"
    VERSION = "1.1"
    
    # Main class for the cutting list functionality
    class CuttingListTool
      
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
        
        # Generate the cutting list
        cutting_list = process_entity(selected_entity)
        
        # Display results
        display_cutting_list(cutting_list)
        
        # Log to console for inspection
        puts "=== Cutting List Generator V1 FIXED - Processing Complete ==="
        puts "Selected entity: #{selected_entity.class}"
        puts "Total unique pieces: #{cutting_list.length}"
        cutting_list.each_with_index do |piece, index|
          puts "Piece #{piece[:id]}: #{piece[:width]}mm × #{piece[:height]}mm (Qty: #{piece[:quantity]})"
        end
        puts "=== End of Cutting List ==="
      end
      
      private
      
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
        face_dimensions = []
        faces.each_with_index do |face, index|
          # Get the vertices of the face
          vertices = face.outer_loop.vertices
          puts "DEBUG: Face #{index + 1} has #{vertices.length} vertices"
          
          # Calculate face dimensions properly
          dimensions = calculate_face_dimensions(face)
          if dimensions
            face_dimensions << dimensions
            puts "DEBUG: Face #{index + 1} dimensions: #{dimensions[:width]}mm × #{dimensions[:height]}mm"
          else
            puts "DEBUG: Face #{index + 1} - Could not calculate dimensions (not rectangular)"
          end
        end
        
        puts "DEBUG: Total processable faces: #{face_dimensions.length}"
        
        # Group identical dimensions and count quantities
        grouped_dimensions = {}
        face_dimensions.each do |dim|
          # Create a key for grouping (ensure consistent ordering)
          key = [dim[:width], dim[:height]].sort.join("x")
          
          if grouped_dimensions[key]
            grouped_dimensions[key][:quantity] += 1
          else
            grouped_dimensions[key] = {
              width: dim[:width],
              height: dim[:height],
              quantity: 1
            }
          end
        end
        
        # Convert to array with piece IDs
        cutting_list = []
        piece_id = 'A'
        grouped_dimensions.each do |key, data|
          cutting_list << {
            id: piece_id,
            width: data[:width],
            height: data[:height],
            quantity: data[:quantity]
          }
          piece_id = piece_id.next
        end
        
        cutting_list
      end
      
      def self.calculate_face_dimensions(face)
        # Get the vertices of the face's outer loop
        vertices = face.outer_loop.vertices
        
        # For now, let's handle rectangular faces (4 vertices)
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
          # So we should have two pairs of equal distances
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
        
        # For non-rectangular faces or complex shapes, use bounding box as fallback
        bounds = face.bounds
        width = (bounds.width * 25.4).round(1)
        height = (bounds.height * 25.4).round(1)
        
        if width > 0 && height > 0
          return { width: width, height: height }
        end
        
        nil
      end
      
      def self.display_cutting_list(cutting_list)
        if cutting_list.empty?
          UI.messagebox("No valid faces found in the selected entity.")
          return
        end
        
        # Create HTML content for the dialog
        html_content = generate_html_table(cutting_list)
        
        # Create and show dialog
        dialog = UI::HtmlDialog.new(
          {
            :dialog_title => "Cutting List Generator V1 (Fixed)",
            :preferences_key => "cutting_list_v1_fixed",
            :scrollable => true,
            :resizable => true,
            :width => 500,
            :height => 400,
            :left => 200,
            :top => 200,
            :min_width => 400,
            :min_height => 300,
            :max_width => 800,
            :max_height => 600,
            :style => UI::HtmlDialog::STYLE_DIALOG
          }
        )
        
        dialog.set_html(html_content)
        dialog.show
      end
      
      def self.generate_html_table(cutting_list)
        html = <<-HTML
<!DOCTYPE html>
<html>
<head>
    <title>Cutting List V1 Fixed</title>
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
            background-color: #f5f5f5;
        }
        .summary {
            margin-top: 20px;
            padding: 10px;
            background-color: #e8f5e8;
            border-radius: 4px;
        }
    </style>
</head>
<body>
    <div class="header">
        <h2>Cutting List Generator (FIXED)</h2>
        <div class="version">Version 1.1</div>
    </div>
    
    <table>
        <thead>
            <tr>
                <th>Piece ID</th>
                <th>Width (mm)</th>
                <th>Height (mm)</th>
                <th>Quantity</th>
            </tr>
        </thead>
        <tbody>
HTML

        cutting_list.each do |piece|
          html += <<-HTML
            <tr>
                <td>#{piece[:id]}</td>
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
        Total pieces: #{total_pieces}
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
      puts "Loading command: load 'C:/Users/mshke/AppData/Roaming/SketchUp/SketchUp 2025/SketchUp/Plugins/cutting_list_generator/cutting_list_v1_fixed.rb'"
    end
  end
end

# Initialize the extension when loaded
CuttingListGenerator::V1Fixed.initialize_extension