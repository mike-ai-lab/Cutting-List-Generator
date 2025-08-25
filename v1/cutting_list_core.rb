# Cutting List Generator V1 - Core Module
# Version: 1.0

module CuttingListGenerator
  module V1
    module Core
      
      # Process a selected entity and extract face dimensions
      def self.process_entity(entity)
        faces = extract_faces(entity)
        face_dimensions = calculate_dimensions(faces)
        group_identical_pieces(face_dimensions)
      end
      
      private
      
      def self.extract_faces(entity)
        if entity.is_a?(Sketchup::Group)
          entity.entities.grep(Sketchup::Face)
        elsif entity.is_a?(Sketchup::ComponentInstance)
          entity.definition.entities.grep(Sketchup::Face)
        else
          []
        end
      end
      
      def self.calculate_dimensions(faces)
        dimensions = []
        faces.each do |face|
          bounds = face.bounds
          width = (bounds.width * 25.4).round(1)  # Convert to mm
          height = (bounds.height * 25.4).round(1) # Convert to mm
          
          # Only process faces with meaningful dimensions
          if width > 0 && height > 0
            dimensions << { width: width, height: height }
          end
        end
        dimensions
      end
      
      def self.group_identical_pieces(face_dimensions)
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
    end
  end
end