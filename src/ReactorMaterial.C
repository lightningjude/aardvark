#include "ReactorMaterial.h"

registerMooseObject("aardvarkApp", ReactorMaterial);

InputParameters
ReactorMaterial::validParams()
{
  InputParameters params = Material::validParams();
  params.addClassDescription("Computes 1-group cross-sections, Doppler feedback, thermal conductivity, and power density.");

  params.addRequiredParam<Real>("D", "Diffusion coefficient [cm]");
  params.addRequiredParam<Real>("sigma_a_ref", "Reference macroscopic absorption cross-section at T_ref [1/cm]");
  params.addParam<Real>("nu_sigma_f", 0.0, "Fission neutron production cross-section [1/cm]");
  params.addParam<Real>("kappa_sigma_f", 0.0, "Energy release fission cross-section [W*cm^2/n]");
  params.addRequiredParam<Real>("k_th", "Thermal conductivity [W/(m*K)]");
  params.addParam<Real>("doppler_coeff", 0.0, "Doppler feedback coefficient [1/sqrt(K)]");
  params.addParam<Real>("T_ref", 600.0, "Reference temperature for Doppler feedback [K]");

  params.addRequiredCoupledVar("phi", "Scalar neutron flux variable");
  params.addRequiredCoupledVar("T", "Temperature variable [K]");

  return params;
}

ReactorMaterial::ReactorMaterial(const InputParameters & parameters)
  : Material(parameters),
    _D_val(getParam<Real>("D")),
    _sigma_a_ref(getParam<Real>("sigma_a_ref")),
    _nu_sigma_f_val(getParam<Real>("nu_sigma_f")),
    _kappa_sigma_f_val(getParam<Real>("kappa_sigma_f")),
    _k_th_val(getParam<Real>("k_th")),
    _doppler_coeff(getParam<Real>("doppler_coeff")),
    _T_ref(getParam<Real>("T_ref")),
    _phi(adCoupledValue("phi")),
    _T(adCoupledValue("T")),
    _D(declareADProperty<Real>("D")),
    _sigma_a(declareADProperty<Real>("sigma_a")),
    _nu_sigma_f(declareADProperty<Real>("nu_sigma_f")),
    _kappa_sigma_f(declareADProperty<Real>("kappa_sigma_f")),
    _k_th(declareADProperty<Real>("k_th")),
    _power_density(declareADProperty<Real>("power_density_mat"))
{
}

void
ReactorMaterial::computeQpProperties()
{
  using std::sqrt;

  _D[_qp] = _D_val;
  _nu_sigma_f[_qp] = _nu_sigma_f_val;
  _kappa_sigma_f[_qp] = _kappa_sigma_f_val;
  _k_th[_qp] = _k_th_val/100.0;

  // Doppler temperature feedback (safely zero if doppler_coeff = 0 in clad/reflector)
  _sigma_a[_qp] = _sigma_a_ref * (1.0 + _doppler_coeff * (sqrt(_T[_qp]) - sqrt(_T_ref)));

  // Local volumetric power density q''' = kappa * Sigma_f * phi
  _power_density[_qp] = _kappa_sigma_f_val * _phi[_qp];
}
