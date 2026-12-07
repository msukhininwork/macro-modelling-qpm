Class 3: run a simple pre-built QPM end to end

Run the scripts in this order (each one can be run on its own after a00):

a00_setup.m        start IRIS (IRIS must already be on the path, see IRIS_install_MATLAB_Online.docx)
a01_read_model.m   read, solve and check the steady state of the two-equation model
a02_irf.m          10 pp inflation shock; compare the table with the hand calculation
a03_calibrate.m    the same IRF with a weaker policy reaction (c_pi = 2.5 vs 1.5)
a04_filter.m       Kalman filter on Ukrainian data with the very small model
a05_forecast.m     a first forecast with no judgment (run a04 first)

models\ua_model_ar.model          two equations: inflation and the policy rate
models\ua_model_ar_calib.model    the same model with named parameters
models\ua_model_verysmall.model   four core equations plus trends and gaps
data\ua_data.csv                  quarterly data from the course materials

Results (filter.mat, forecast.csv) are written to the results folder.
Tested with MATLAB R2023a and IRIS 20220720.
