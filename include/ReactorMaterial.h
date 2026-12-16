#pragma once

#include "Material.h"

class ReactorMaterial : public Material
{
public:
  static InputParameters validParams();
  ReactorMaterial(const InputParameters & parameters);

protected:
  void computeQpProperties() override;

  // Input parameters
  const Real _D_val;
  const Real _sigma_a_ref;
  const Real _nu_sigma_f_val;
  const Real _kappa_sigma_f_val;
  const Real _k_th_val;
  const Real _doppler_coeff;
  const Real _T_ref;
  const Real _target_power;

  const PostprocessorValue * const _phi_integral;

  // Coupled variables (AD values so automatic differentiation tracks derivatives!)
  const ADVariableValue & _phi;
  const ADVariableValue & _T;

  // Declared AD material properties
  ADMaterialProperty<Real> & _D;
  ADMaterialProperty<Real> & _sigma_a;
  ADMaterialProperty<Real> & _nu_sigma_f;
  ADMaterialProperty<Real> & _kappa_sigma_f;
  ADMaterialProperty<Real> & _k_th;
  ADMaterialProperty<Real> & _power_density;

};
