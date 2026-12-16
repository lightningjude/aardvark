#pragma once

#include "ADKernelValue.h"

class NormalizedFissionHeatKernel : public ADKernelValue
{
public:
  static InputParameters validParams();
  NormalizedFissionHeatKernel(const InputParameters & parameters);

protected:
  ADReal precomputeQpResidual() override;

  const ADMaterialProperty<Real> & _unnorm_power_density;
  const PostprocessorValue & _unnormalized_power;
  const Real _target_power;
};