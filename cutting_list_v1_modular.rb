# Cutting List Generator V1 - Modular Version
# Simple Cutting List Generator for SketchUp
# Version: 1.0
# 
# Loading command for SketchUp Console:
# load 'cutting_list_v1_modular.rb'

require 'sketchup.rb'

# Load the modular components
extension_path = File.dirname(__FILE__)
require File.join(extension_path, 'v1', 'cutting_list_core.rb')
require File.join(extension_path, 'v1', 'cutting_list_ui.rb')

module CuttingListGenerator
  module V1
    
    # Extension information
    EXTENSION_NAME = "Cutting List Generator V1"
    VERSION = "1.0"
    
    # Main class for the cutting list functionality
    class CuttingListTool
      
      def self.generate_cutting_list
        model = Sketchup.active_model
        selection = model.selection
        
        # Validate selection
        return unless validate_selection(selection)
        
        selected_entity = selection.first
        
        # Generate the cutting list using core module
        cutting_list = Core.process_entity(selected_entity)
        
        # Display results using UI module
        UI.display_cutting_list(cutting_list)
        
        # Log to console for inspection
        log_results(selected_entity, cutting_list)
      end
      
      private
      
      def self.validate_selection(selection)
        if selection.empty?
          UI.show_error("Please select a Group or Component first.")
          return false
        end
        
        if selection.length > 1
          UI.show_error("Please select only one Group or Component.")
          return false
        end
        
        selected_entity = selection.first
        unless selected_entity.is_a?(Sketchup::Group) || selected_entity.is_a?(Sketchup::ComponentInstance)
          UI.show_error("Please select a Group or Component.")
          return false
        end
        
        true
      end
      
      def self.log_results(entity, cutting_list)
        puts "=== Cutting List Generator V1 - Processing Complete ==="
        puts "Selected entity: #{entity.class}"
        puts "Total unique pieces: #{cutting_list.length}"
        cutting_list.each_with_index do |piece, index|
          puts "Piece #{piece[:id]}: #{piece[:width]}mm × #{piece[:height]}mm (Qty: #{piece[:quantity]})"
        end
        puts "=== End of Cutting List ==="
      end
    end
    
    # Create menu item
    def self.create_menu
      menu = ::UI.menu("Plugins")
      menu.add_item("#{EXTENSION_NAME}") {
        CuttingListTool.generate_cutting_list
      }
    end
    
    # Initialize the extension
    def self.initialize_extension
      create_menu
      puts "#{EXTENSION_NAME} loaded successfully!"
      puts "Loading command: load 'cutting_list_v1_modular.rb'"
    end
  end
end

# Initialize the extension when loaded
CuttingListGenerator::V1.initialize_extension