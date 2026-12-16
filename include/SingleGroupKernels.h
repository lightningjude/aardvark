#pragma once

#include "ADKernel.h"

#include "ADIntegratedBC.h"

class SingleGroupNeutronLossKernel : public ADKernel
{
public:
  static InputParameters validParams();
  SingleGroupNeutronLossKernel(const InputParameters & parameters);

protected:
  ADReal computeQpResidual() override;

  const ADMaterialProperty<Real> & _D;
  const ADMaterialProperty<Real> & _sigma_a;
};

class SingleGroupNeutronFissionKernel : public ADKernel
{
public:
  static InputParameters validParams();
  SingleGroupNeutronFissionKernel(const InputParameters & parameters);

protected:
  ADReal computeQpResidual() override;

  const ADMaterialProperty<Real> & _nu_sigma_f;
};
