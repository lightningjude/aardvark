#include "FissionHeatKernels.h"

registerMooseObject("aardvarkApp", NormalizedFissionHeatKernel);

InputParameters
NormalizedFissionHeatKernel::validParams()
{
  InputParameters params = ADKernelValue::validParams();
  params.addParam<MaterialPropertyName>(
      "power_density_prop", "power_density_mat", "Unnormalized fission power density property");
  params.addRequiredParam<PostprocessorName>(
      "unnormalized_power",
      "Postprocessor giving the integral of kappa * Sigma_f * phi over all fuel blocks");
  params.addRequiredParam<Real>("target_power", "Target total reactor thermal power [W]");
  return params;
}

NormalizedFissionHeatKernel::NormalizedFissionHeatKernel(const InputParameters & parameters)
  : ADKernelValue(parameters),
    _unnorm_power_density(getADMaterialProperty<Real>("power_density_prop")),
    _unnormalized_power(getPostprocessorValue("unnormalized_power")),
    _target_power(getParam<Real>("target_power"))
{
}

ADReal
NormalizedFissionHeatKernel::precomputeQpResidual()
{
  if (_unnormalized_power <= 0.0)
    return 0.0;

  return -(_target_power / _unnormalized_power) * _unnorm_power_density[_qp];
}