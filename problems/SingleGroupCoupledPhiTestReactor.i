
[Mesh]
  parallel_type = DISTRIBUTED
  [fmg]
    type = FileMeshGenerator
    file = 'reactor_fat2_16.cpa.gz' # Must be the file name from SingleGroupCoupledMeshMaker
  []
[]
[Variables]
  [phi]
    order = FIRST
    family = LAGRANGE
    initial_condition = 1.0
  []
[]

[AuxVariables]
  [T]
    order = FIRST
    family = LAGRANGE
    initial_condition = 600.0
  []
  [power_density]
    order = CONSTANT
    family = MONOMIAL
  []
[]

[Kernels]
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
  [vacuum_outer]
    type = VacuumBC
    variable = phi
    boundary = 'ring Top Bottom'
  []
[]

[MultiApps]
  [thermal]
    type = FullSolveMultiApp
    input_files = 'SingleGroupCoupledTTestReactor.i'
    execute_on = 'TIMESTEP_END'
    keep_solution_during_restore = true
    update_old_solution_when_keeping_solution_during_restore = False
  []
[]

[Transfers]
  [phi_to_sub]
    type = MultiAppCopyTransfer
    to_multi_app = thermal
    source_variable = phi
    variable = phi
  []
  [T_from_sub]
    type = MultiAppCopyTransfer
    from_multi_app = thermal
    source_variable = T
    variable = T
  []
  [power_from_sub]
    type = MultiAppCopyTransfer
    from_multi_app = thermal
    source_variable = power_density
    variable = power_density
  []
[]

[Postprocessors]
  [phi_fuel_avg]
    type = ElementAverageValue
    variable = phi
    block = 'fuel'
    execute_on = 'INITIAL LINEAR TIMESTEP_END'
  []
  [total_power]
    type = ElementIntegralVariablePostprocessor
    variable = power_density
    block = 'fuel'
    execute_on = 'TIMESTEP_END'
  []
  [max_temp]
    type = NodalExtremeValue
    variable = T
    value_type = max
    execute_on = 'INITIAL TIMESTEP_END'
  []
  [avg_temp]
    type = ElementAverageValue
    variable = T
    execute_on = 'INITIAL TIMESTEP_END'
  []
  [k_eff]
    type = VectorPostprocessorComponent
    vectorpostprocessor = eigenvalues
    vector_name = eigen_values_real
    index = 0
    execute_on = 'TIMESTEP_END'
  []
[]

[VectorPostprocessors]
  [eigenvalues]
    type = Eigenvalues
    inverse_eigenvalue = true
    execute_on = 'TIMESTEP_END'
  []
[]

[Executioner]
  type = Eigenvalue
  #Solving use type Preconditioned Jacobian-Free Newton-Krylov, Matrix Only
  #That seems complicated, but basically here is what that means:
  #The first part, the PJFNK, is a way of solving the problem
  # It turns the problem A*phi = lambda *B*phi, where lambda is 1/k_eff
  #Into a system of two equations, or a vector function, R
  #                 [ A * phi - lambda * B *phi  ]
  # R(phi, lamda) = [ g(phi) - c                 ]    = 0
  # In this case, g(phi) - c is the normalization on the average flux, applied at the bottom

  # The Jacobian-free part means that rather than store all the real Jacobian matricies at each point, which would look like:
  #     [ A - B*lamda              -B*phi ]
  # J = [ partial g/ partial phi   0      ]

  # NOTE: The Jacobian matrix is all the first order derivatives of a vector value function at a given point in space.
  #       It is used to determine the change in values of our function R, to solve the flux

  #It stores a vector product instead, Jv, where v is the direction of "movement"
  #This vector product is:
  #
  # J(u)*v, which effectively equals [R(u + diff*v) - R(u)]/diff. 
  #Here, u is the position in space
  #Effectively, It is dR/du, but since we are working in FEA, we don't work across infinitely small distances,
  #We are working across finite differences, so we don't use dF/dx, we use the [f(x+h)-f(x)]/h formula, to get the value of J(u)*v 
  # This allows us to get a directional derivative, without having to calculate the full Jacobian J at each step.
  solve_type = PJFNKMO
  constant_matrices = true


  #Solver settings
  #HYPRE solving, with boomerAMG type. Use a corsening threshold of 0.5, and reset the GMRES "memory" ever 100 its
  petsc_options_iname = '-pc_type -pc_hypre_type -pc_hypre_boomeramg_strong_threshold -ksp_gmres_restart'
  petsc_options_value = 'hypre boomeramg 0.5 100'

  #Loop settings

  #How many free-power its to setup problem
  free_power_iterations = 6
  #How many maximum non-linear iterations
  nl_max_its = 30
  #Relative tolerance for non linear
  nl_rel_tol = 1e-9
  #Maximum tolerance for non linear
  nl_abs_tol = 1e-11
  #Tolerances for linear sub its of non linear solving
  l_tol = 1e-3
  l_max_its = 100

  #Normalizes flux average during operation, to allow for much faster convergence
  normalization = phi_fuel_avg
  normal_factor = 1.0

  # Outer Loop  Iteration settings
  fixed_point_max_its = 20
  fixed_point_rel_tol = 1e-6
  fixed_point_abs_tol = 1e-6
[]

[Outputs]
  exodus = true 
  # nemesis = false # Distributed parallel output, if the output uses too much ram, switch to this
  csv = true
  execute_on = 'FINAL'
[]