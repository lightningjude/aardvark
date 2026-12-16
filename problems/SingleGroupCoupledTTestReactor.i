pwr = 1.0e5

[Mesh]
  parallel_type = DISTRIBUTED
  [fmg]
    type = FileMeshGenerator
    file = 'reactor_fat2_16.cpa.gz' # Must be same as in SingleGroupCoupledPhi...
  []
[]

[Variables]
  [T]
    order = FIRST
    family = LAGRANGE
    initial_condition = 600.0
  []
[]

[AuxVariables]
  [phi]
    order = FIRST
    family = LAGRANGE
    initial_condition = 1.0
  []
  [unnorm_power_density]
    order = CONSTANT
    family = MONOMIAL
  []
  [power_density]
    order = CONSTANT
    family = MONOMIAL
  []
[]

[Kernels]
  [heat_conduction]
    type = ADMatDiffusion
    variable = T
    diffusivity = k_th
  []
  [fission_heat_source]
    type = NormalizedFissionHeatKernel
    variable = T
    block = 'fuel'
    power_density_prop = power_density_mat
    unnormalized_power = unnormalized_power
    target_power = ${pwr}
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

[Materials]
  [fuel]
    type = ReactorMaterial
    block = 'fuel'
    phi = phi
    T = T
    D = 1.6
    sigma_a_ref = 0.024
    nu_sigma_f = 0.039
    kappa_sigma_f = 4.85e-13
    k_th = 28
    doppler_coeff = 0.002
    T_ref = 800
  []
  [cool]
    type = ReactorMaterial
    block = 'cool'
    phi = phi
    T = T
    D = 4.5
    sigma_a_ref = 0.007
    nu_sigma_f = 0.0
    kappa_sigma_f = 0.0
    k_th = 70
    doppler_coeff = 0.0
    T_ref = 700
  []
  [clad]
    type = ReactorMaterial
    block = 'clad'
    phi = phi
    T = T
    D = 1.4
    sigma_a_ref = 0.0050
    nu_sigma_f = 0.0
    kappa_sigma_f = 0.0
    k_th = 26
    doppler_coeff = 0.0
    T_ref = 750
  []
[]

[BCs]
  [temp_outer]
    type = DirichletBC
    variable = T
    boundary = 'ring Top Bottom'
    value = 580.0
  []
[]

[Postprocessors]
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
    block = 'fuel'
    force_preaux = true
    execute_on = 'INITIAL LINEAR TIMESTEP_END'
  []
[]

[Executioner]
  type = Steady
  solve_type = NEWTON

  petsc_options_iname = '-pc_type -pc_hypre_type -pc_hypre_boomeramg_strong_threshold'
  petsc_options_value = 'hypre boomeramg 0.5'

  nl_max_its = 10
  nl_rel_tol = 1e-8
  nl_abs_tol = 1e-7
  l_tol = 1e-5
  l_max_its = 100
[]

[Outputs]
  # Since the main file will output everything, we don't want any output from this
  exodus = false
  nemesis = false
[]