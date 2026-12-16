#To run, you must first run this file with --split-mesh --split-file, and then put that file into CoupledT and CoupledPhi
[Mesh]
  final_generator = fat2
  parallel_type = DISTRIBUTED
  [pin]
    type = HexagonConcentricCircleAdaptiveBoundaryMeshGenerator
    num_sectors_per_side = '4 4 4 4 4 4'
    hexagon_size = 5.0
    ring_radii = '3'
    ring_intervals = '1'
    background_block_ids = '2'
    background_block_names = 'clad'
    ring_block_ids = '1'
    ring_block_names = 'fuel'
    external_boundary_id='9'
    external_boundary_name = 'edge'
  []
  [pat]
    type = FlexiblePatternGenerator
    inputs = 'pin'
    boundary_type = HEXAGON
    boundary_size = '${fparse 30*sqrt(3.0)}'
    boundary_sectors = 10
    hex_patterns = '0 0;
                   0 0 0;
                    0 0'
    hex_pitches = '17.5'
    background_subdomain_id = '3'
    background_subdomain_name = 'cool'
    external_boundary_id = '10000'
    external_boundary_name = 'edges'
  []  
  [fat1]
    type = AdvancedExtruderGenerator
    input = 'pat'
    heights = '100'
    num_layers = '10' # Increased from 1 — see note below
    direction = '0 0 1'
    bottom_boundary = 'Bottom'
    top_boundary = 'Top'
    show_info = true  # Optional: prints all sidesets to terminal for verification
  []
  [sup_pat]
    type = FlexiblePatternGenerator
    inputs = 'pin'
    boundary_type = HEXAGON
    boundary_size = '${fparse 190*sqrt(3.0)}'
    boundary_sectors = 10
    hex_patterns = '0 0 0 0 0 0 0 0 0 0;
                   0 0 0 0 0 0 0 0 0 0 0;
                  0 0 0 0 0 0 0 0 0 0 0 0;
                 0 0 0 0 0 0 0 0 0 0 0 0 0;
                0 0 0 0 0 0 0 0 0 0 0 0 0 0;
               0 0 0 0 0 0 0 0 0 0 0 0 0 0 0;
              0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0;
             0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0;
            0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0;
           0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0;
            0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0;
             0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0;
              0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0;
               0 0 0 0 0 0 0 0 0 0 0 0 0 0 0;
                0 0 0 0 0 0 0 0 0 0 0 0 0 0;
                 0 0 0 0 0 0 0 0 0 0 0 0 0;
                  0 0 0 0 0 0 0 0 0 0 0 0;
                   0 0 0 0 0 0 0 0 0 0 0;
                    0 0 0 0 0 0 0 0 0 0'
    hex_pitches = '17.5'
    background_subdomain_id = '3'
    background_subdomain_name = 'cool'
    external_boundary_id = '10000'
    external_boundary_name = 'edges'
  []
  [sup_ext]
    type = PeripheralTriangleMeshGenerator
    input = 'sup_pat'
    peripheral_ring_block_name = 'cool'
    peripheral_ring_radius = 205
    peripheral_ring_num_segments = 100
    external_boundary_name = 'ring'
  []
  [fat2]
    type = AdvancedExtruderGenerator
    input = 'sup_ext'
    heights = '200 200 200'
    num_layers = '10 40 10' # Increased from 1 — see note below
    direction = '0 0 1'
    bottom_boundary = 'Bottom'
    top_boundary = 'Top'
    show_info = true  # Optional: prints all sidesets to terminal for verification
  []
[]