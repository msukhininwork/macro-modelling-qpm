%% main_georgia.m: Project 2 (Georgia) from scratch
% Runs everything in order. Change the IRIS folder in g00_setup.m first
clear; close all; clc;
cd(fileparts(mfilename('fullpath')));
g00_setup;        % IRIS
g02_model;        % Georgia parameters, steady state
g03_data;         % data as of 21.10.2026
g04_filter;       % history 2010Q1-2026Q3
g05_forecast;     % forecast 2026Q4-2029Q3: (a), (b), neutral 8%
g06_irf_check;    % rate shock vs the IMF estimate
