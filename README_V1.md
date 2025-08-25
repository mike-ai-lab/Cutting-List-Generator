# Cutting List Generator V1

## Overview
Simple Cutting List Generator for SketchUp that generates a basic cutting list from a selected Group or Component, showing each face's rectangular bounding dimensions (Width × Height) and quantities of identical pieces.

## Version Information
- **Version:** 1.0
- **Identifier:** Cutting List_V1

## Features
- Process Groups and Components
- Extract face dimensions (Width × Height)
- Group identical pieces and count quantities
- Display results in HTML dialog
- Console logging for inspection

## Installation & Usage

### Loading the Extension
In SketchUp's Ruby Console, use one of these commands:

**Single file version:**
```ruby
load 'cutting_list_v1.rb'
```

**Modular version (recommended):**
```ruby
load 'cutting_list_v1_modular.rb'
```

### How to Use
1. Select a single Group or Component in SketchUp
2. Go to **Plugins** menu → **Cutting List Generator V1**
3. View the cutting list in the dialog that appears

### Example Output
For a box 1m × 0.5m × 0.3m:

| Piece | Width | Height | Qty |
|-------|-------|--------|-----|
| A     | 1000  | 500    | 2   |
| B     | 1000  | 300    | 2   |
| C     | 500   | 300    | 2   |

## File Structure
```
cutting_list_generator/
├── cutting_list_v1.rb              # Single file version
├── cutting_list_v1_modular.rb      # Main loader (modular)
├── v1/
│   ├── cutting_list_core.rb        # Core processing logic
│   └── cutting_list_ui.rb          # UI and display logic
├── extension_development_initial_idea.txt
└── README_V1.md
```

## Console Logging
The extension provides detailed console output for inspection:
- Selected entity type
- Number of unique pieces
- Individual piece dimensions and quantities

## Limitations (V1)
- Only handles rectangular faces
- No material thickness consideration
- No rotation handling
- Basic labeling (A, B, C, etc.)
- Dimensions in millimeters only

## Next Version Features (Planned)
- Material thickness handling
- Custom labeling
- Export functionality
- Multiple unit support
- Advanced face processing