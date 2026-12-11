#include "SingleGroupKernels.h"

registerMooseObject("aardvarkApp", SingleGroupNeutronLossKernel);
registerMooseObject("aardvarkApp", SingleGroupNeutronFissionKernel);

// --- SingleGroupNeutronLossKernel ---
InputParameters
SingleGroupNeutronLossKernel::validParams()
{
  InputParameters params = ADKernel::validParams();
  params.addClassDescription("Computes 1-group neutron diffusion leakage and absorption loss.");
  return params;
}

SingleGroupNeutronLossKernel::SingleGroupNeutronLossKernel(const InputParameters & parameters)
  : ADKernel(parameters),
    _D(getADMaterialProperty<Real>("D")),
    _sigma_a(getADMaterialProperty<Real>("sigma_a"))
{
}

ADReal
SingleGroupNeutronLossKernel::computeQpResidual()
{
  return _D[_qp] * _grad_u[_qp] * _grad_test[_i][_qp] +
         _sigma_a[_qp] * _u[_qp] * _test[_i][_qp];
}

// --- SingleGroupNeutronFissionKernel ---
InputParameters
SingleGroupNeutronFissionKernel::validParams()
{
  InputParameters params = ADKernel::validParams();
  params.addClassDescription("Computes 1-group neutron fission production source.");
  return params;
}

SingleGroupNeutronFissionKernel::SingleGroupNeutronFissionKernel(const InputParameters & parameters)
  : ADKernel(parameters),
    _nu_sigma_f(getADMaterialProperty<Real>("nu_sigma_f"))
{
}

ADReal
SingleGroupNeutronFissionKernel::computeQpResidual()
{
  return -_nu_sigma_f[_qp] * _u[_qp] * _test[_i][_qp];
}

