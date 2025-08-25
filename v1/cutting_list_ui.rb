# Cutting List Generator V1 - UI Module
# Version: 1.0

module CuttingListGenerator
  module V1
    module UI
      
      def self.display_cutting_list(cutting_list)
        if cutting_list.empty?
          ::UI.messagebox("No valid faces found in the selected entity.")
          return
        end
        
        # Create HTML content for the dialog
        html_content = generate_html_table(cutting_list)
        
        # Create and show dialog
        dialog = ::UI::HtmlDialog.new(
          {
            :dialog_title => "Cutting List Generator V1",
            :preferences_key => "cutting_list_v1",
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
            :style => ::UI::HtmlDialog::STYLE_DIALOG
          }
        )
        
        dialog.set_html(html_content)
        dialog.show
      end
      
      def self.show_error(message)
        ::UI.messagebox(message)
      end
      
      private
      
      def self.generate_html_table(cutting_list)
        html = <<-HTML
<!DOCTYPE html>
<html>
<head>
    <title>Cutting List V1</title>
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
        <h2>Cutting List Generator</h2>
        <div class="version">Version 1.0</div>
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
  end
end