

#Broken old work, do not run, it will take forever, and then crash


#Total power
pwr = 1.0e5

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


[Variables]
  [phi]
    order = FIRST
    family = LAGRANGE
    initial_condition = 1.0
  []
  [T]
    order = FIRST
    family = LAGRANGE
    initial_condition = 600.0
  []
[]

[Kernels]
  # --- 1. Neutronics Kernels (Custom C++ Kernels) ---
  [loss]
    type = SingleGroupNeutronLossKernel
    variable = phi
  []
  [fission]
    type = SingleGroupNeutronFissionKernel
    variable = phi
    extra_vector_tags = 'eigen'
    extra_matrix_tags = 'eigen'
    block = 'fuel'
  []

  # --- 2. Heat Conduction Kernels (Core Framework Objects) ---
  # Diffusion term: + k_th * grad(T) . grad(v)
  [heat_conduction]
    type = ADMatDiffusion
    variable = T
    diffusivity = k_th
  []
  # Volumetric fission heat source: - (kappa * Sigma_f * phi) * v
  [fission_heat_source]
    type = NormalizedFissionHeatKernel
    variable = T
    block = 'fuel'
    power_density_prop = power_density_mat
    unnormalized_power = unnormalized_power
    target_power = ${pwr}
  []
[]

[Materials]
  [fuel]
    #Fast Spectrum 19.75% HALEU
    type = ReactorMaterial
    block = 'fuel'
    phi = phi #Flux
    T = T #Temp
    D = 1.6 # Neutron Diffusion Coefficient
    sigma_a_ref = 0.024 #Absorbtion cross section
    nu_sigma_f = 0.039 #Neutrons emitted per fission
    kappa_sigma_f = 4.85e-13 #Energy Released per fission
    k_th = 28 #W/(m*K)
    doppler_coeff = 0.002
    T_ref = 800
    phi_integral = phi_fuel_integral
    target_power = ${pwr}
  []
  [cool]
    #Fast Spectrum 19.75% HALEU
    type = ReactorMaterial
    block = 'cool'
    phi = phi #Flux
    T = T #Temp
    D = 4.5 # Neutron Diffusion Coefficient
    sigma_a_ref = 0.007 #Absorbtion cross section
    nu_sigma_f = 0.0 #Neutrons emitted per fission
    kappa_sigma_f = 0.0 #Energy Released per fission
    k_th = 70 #W/(m*K)
    doppler_coeff = 0.00
    T_ref = 700
  []
  [clad]
    #Fast Spectrum 19.75% HALEU
    type = ReactorMaterial
    block = 'clad'
    phi = phi #Flux
    T = T #Temp
    D = 1.4 # Neutron Diffusion Coefficient
    sigma_a_ref = 0.0050 #Absorbtion cross section
    nu_sigma_f = 0.0 #Neutrons emitted per fission
    kappa_sigma_f = 0.0 #Energy Released per fission
    k_th = 26 #W/(m*K)
    doppler_coeff = 0.00
    T_ref = 750
  []
[]

[BCs]
  [vacuum_outer]
    type = VacuumBC
    variable = phi
    boundary = 'ring Top Bottom'
  []
  [temp_outer]
    type = DirichletBC
    variable = T
    boundary = 'ring Top Bottom'
    value = 580.0
  []
[]

[AuxVariables]
  [unnorm_power_density]
    order = CONSTANT
    family = MONOMIAL
  []
  [power_density]
    order = CONSTANT
    family = MONOMIAL
  []
[]

[AuxKernels]
  [project_unnorm_power]
    type = ADMaterialRealAux
    variable = unnorm_power_density
    property = power_density_mat
    block = 'fuel'
    execute_on = 'INITIAL TIMESTEP_END'
  []
  [project_power_density]
    type = NormalizationAux
    variable = power_density
    source_variable = unnorm_power_density
    normalization = unnormalized_power
    normal_factor = ${pwr}
    block = 'fuel'
    execute_on = 'INITIAL TIMESTEP_END'
  []
[]

[Preconditioning]
  active = 'FSP'
  [FSP]
    type = FSP
    topsplit = 'phi_T'
    full = true
    [phi_T]
      splitting = 'phi T'
      splitting_type = multiplicative
    []
    [phi]
      vars = 'phi'
      petsc_options_iname = '-ksp_type -pc_type -pc_hypre_type -pc_hypre_boomeramg_strong_threshold'
      petsc_options_value = 'preonly hypre boomeramg 0.5'
    []
    [T]
      vars = 'T'
      petsc_options_iname = '-ksp_type -pc_type -pc_hypre_type -pc_hypre_boomeramg_strong_threshold'
      petsc_options_value = 'preonly hypre boomeramg 0.5'
    []
  []
[]

[Postprocessors]
  #Old Method
  [phi_fuel_integral]
    type = ElementIntegralVariablePostprocessor
    variable = phi
    block = 'fuel'
    force_preaux = true
    execute_on = 'INITIAL LINEAR TIMESTEP_END'
  []
  [unnormalized_power]
    type = ADElementIntegralMaterialProperty
    mat_prop = power_density_mat
    block = 'fuel' # With multiple enrichments, list all fuel blocks: 'fuel_low fuel_high'
    force_preaux = true
    execute_on = 'INITIAL LINEAR TIMESTEP_END'
  []
  [total_power]
    type = ElementIntegralVariablePostprocessor
    variable = power_density
    block = 'fuel'
    execute_on = 'INITIAL TIMESTEP_END'
  []
  [max_temp]
    type = NodalExtremeValue
    variable = T
    value_type = max
    execute_on = 'TIMESTEP_END'
  []
  [avg_temp]
    type = ElementAverageValue
    variable = T
    execute_on = 'TIMESTEP_END'
  []
  [k_eff]
    type = VectorPostprocessorComponent
    vectorpostprocessor = eigenvalues
    vector_name = eigen_values_real
    index = 0
    execute_on = 'TIMESTEP_END'
  []
  [phi_fuel_avg]
    type = ElementAverageValue
    variable = phi
    block = 'fuel'
    execute_on = 'INITIAL LINEAR TIMESTEP_END'
  []
[]

[VectorPostprocessors]
  [eigenvalues]
    type = Eigenvalues
    inverse_eigenvalue = true
    execute_on = 'TIMESTEP_END'
  []
[]

[Debug]
  show_var_residual_norms = true
[]

[Executioner]
  type = Eigenvalue
  solve_type = PJFNK
  automatic_scaling = true

  petsc_options = '-eps_power_ksp_gmres_modifiedgramschmidt -eps_power_ksp_converged_reason'
  petsc_options_iname = '-eps_power_ksp_type -eps_power_ksp_pc_side -eps_power_ksp_gmres_restart -eps_power_ksp_max_it'
  petsc_options_value = 'fgmres right 150 100'

  free_power_iterations = 10
  nl_max_its = 100
  nl_rel_tol = 1e-8
  nl_abs_tol = 1e-9

  l_tol = 1e-2
  l_max_its = 100

  # Normalizes phi, to be mesh independent
  normalization = phi_fuel_avg
  normal_factor = 1.0
[]

[Outputs]
  hide = 'unnorm_power_density'
  exodus = true # Outputs phi, T, and power_density to SingleGroupTest_out.e
  csv = true    # Outputs k_eff, total_power, max_temp, and avg_temp to CSV
[]


#Checkl performance
#[Outputs]
#  exodus = false
#  csv = false
#  [perf_graph]
#    type = PerfGraphOutput
#    execute_on = 'FINAL'
#    level = 2
#    heaviest_branch = true
#  []
#[]
