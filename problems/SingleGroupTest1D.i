# 1-Group Coupled Neutronics + Heat Conduction Eigenvalue Problem (1D Half-Slab)
# Left boundary (x = 0): Reflective / Insulated symmetry (natural BC, omitted from [BCs])
# Right boundary (x = 50 cm): Vacuum BC for phi, fixed temperature (580 K) for T

[Mesh]
  type = GeneratedMesh
  dim = 1
  nx = 100
  xmin = 0.0
  xmax = 50.0
[]

[Variables]
  [phi]
    order = FIRST
    family = LAGRANGE
    initial_condition = 1.0e13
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
    type = ADCoupledForce
    variable = T
    v = phi
    coef = 3.69e-13 # kappa * Sigma_f [W*cm^2 / n]
  []
[]

[Materials]
  # Constant neutronic and thermal properties
  [fuel_xs]
    type = ADGenericConstantMaterial
    prop_names  = 'D    nu_sigma_f  kappa_sigma_f  k_th'
    prop_values = '1.2  0.028       3.69e-13       0.15' # k_th in W/(cm*K)
  []

  # Doppler temperature feedback: Sigma_a(T) increases with sqrt(T)
  [doppler_sigma_a]
    type = ADParsedMaterial
    property_name = sigma_a
    coupled_variables = 'T'
    expression = '0.025 * (1.0 + 0.002 * (sqrt(T) - sqrt(600.0)))'
  []

  # Local volumetric power density q'''(x) = kappa * Sigma_f * phi [W/cm^3]
  [power_mat]
    type = ADParsedMaterial
    property_name = power_density_mat
    coupled_variables = 'phi'
    material_property_names = 'kappa_sigma_f'
    expression = 'kappa_sigma_f * phi'
  []
[]

[AuxVariables]
  [power_density]
    order = CONSTANT
    family = MONOMIAL
  []
[]

[AuxKernels]
  [project_power_density]
    type = ADMaterialRealAux
    variable = power_density
    property = power_density_mat
    execute_on = 'INITIAL LINEAR TIMESTEP_END'
  []
[]

[BCs]
  # Right boundary (x = 50 cm): Marshak vacuum BC for neutron flux
  [vacuum_right]
    type = VacuumBC
    variable = phi
    boundary = 'right'
  []

  # Right boundary (x = 50 cm): Fixed boundary temperature (580 K)
  # Note: Do NOT add EigenDirichletBC to T (T is not an eigenvalue variable)
  [temp_right]
    type = DirichletBC
    variable = T
    boundary = 'right'
    value = 580.0
  []
[]

[Postprocessors]
  # Total power per unit cross-sectional area [W/cm^2]
  [total_power]
    type = ElementIntegralVariablePostprocessor
    variable = power_density
    execute_on = 'INITIAL LINEAR TIMESTEP_END'
  []

  # Peak centerline temperature at x = 0 [K]
  [max_temp]
    type = NodalExtremeValue
    variable = T
    value_type = max
  []

  # Core-average temperature [K]
  [avg_temp]
    type = ElementAverageValue
    variable = T
  []
[]

[VectorPostprocessors]
  # Outputs k_eff = 1 / lambda to CSV
  [eigenvalues]
    type = Eigenvalues
    inverse_eigenvalue = true
  []
[]

[Executioner]
  type = Eigenvalue
  solve_type = NEWTON

  # Direct LU preconditioner works great for 1D coupled systems
  petsc_options_iname = '-pc_type'
  petsc_options_value = 'lu'

  free_power_iterations = 10
  nl_max_its = 100
  nl_rel_tol = 1e-8
  nl_abs_tol = 1e-10

  # Normalizes phi so total_power == normal_factor
  # (Set to 50.0 W/cm^2 so centerline T stays realistic for a 50 cm conductive slab)
  normalization = total_power
  normal_factor = 50.0
[]

[Outputs]
  exodus = true # Outputs phi, T, and power_density to SingleGroupTest_out.e
  csv = true    # Outputs k_eff, total_power, max_temp, and avg_temp to CSV
[]