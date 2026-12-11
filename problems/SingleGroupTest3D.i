# 1-Group Coupled Neutronics + Heat Conduction Eigenvalue Problem (1D Half-Slab)
# Left boundary (x = 0): Reflective / Insulated symmetry (natural BC, omitted from [BCs])
# Right boundary (x = 50 cm): Vacuum BC for phi, fixed temperature (580 K) for T

[Mesh]
  type = GeneratedMesh
  dim = 3
  nx = 20
  ny = 20
  nz = 20
  xmin = 0.0
  xmax = 50.0
  ymin = 0.0
  ymax = 50.0
  zmin = 0.0
  zmax = 50.0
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
  [fuel]
    #Fast Spectrum 19.75% HALEU
    type = ReactorMaterial
    phi = phi #Flux
    T = T #Temp
    D = 1.6 # Neutron Diffusion Coefficient
    sigma_a_ref = 0.024 #Absorbtion cross section
    nu_sigma_f = 0.039 #Neutrons emitted per fission
    kappa_sigma_f = 4.85e-13 #Energy Released per fission
    k_th = 28 #W/(m*K)
    doppler_coeff = 0.002
    T_ref = 800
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
  [vacuum_outer]
    type = VacuumBC
    variable = phi
    boundary = 'right top front'
  []
  [temp_outer]
    type = DirichletBC
    variable = T
    boundary = 'right top front'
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
  solve_type = PJFNK

  petsc_options_iname = '-pc_type -pc_hypre_type'
  petsc_options_value = 'hypre    boomeramg'

  free_power_iterations = 10
  nl_max_its = 100
  nl_rel_tol = 1e-8
  nl_abs_tol = 1e-10

  # Normalizes phi so total_power == normal_factor
  # (Set to 50.0 W/cm^2 so centerline T stays realistic for a 50 cm conductive slab)
  normalization = total_power
  normal_factor = 1.0e5
[]

[Outputs]
  exodus = true # Outputs phi, T, and power_density to SingleGroupTest_out.e
  csv = true    # Outputs k_eff, total_power, max_temp, and avg_temp to CSV
[]
