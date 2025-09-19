%% Wind Turbine Simulator - MATLAB Script Version
% This script creates an interactive wind turbine simulator with 3D visualization,
% part selection, parameter display, and real-time performance graphs.

function WindTurbineSimulatorScript()
    % Clear existing variables and figures
    clear; close all; clc;
    
    % Create main figure
    fig = figure('Name', 'Wind Turbine Simulator', ...
                 'Position', [100, 100, 1200, 700], ...
                 'NumberTitle', 'off', ...
                 'Color', [0.95, 0.95, 0.95], ...
                 'CloseRequestFcn', @closeFigure);
    
    % Create layout panels
    leftPanel = uipanel('Parent', fig, ...
                        'Position', [0.01, 0.01, 0.28, 0.98], ...
                        'Title', 'Controls and Parameters', ...
                        'BackgroundColor', [0.9, 0.9, 0.9], ...
                        'FontSize', 12, ...
                        'FontWeight', 'bold');
                    
    rightPanel = uipanel('Parent', fig, ...
                         'Position', [0.3, 0.01, 0.69, 0.98], ...
                         'Title', 'Visualization and Monitoring', ...
                         'BackgroundColor', [0.9, 0.9, 0.9], ...
                         'FontSize', 12, ...
                         'FontWeight', 'bold');
    
    % Create 3D visualization axes
    ax = axes('Parent', rightPanel, ...
              'Position', [0.05, 0.55, 0.9, 0.4], ...
              'Box', 'on', ...
              'GridLineStyle', '-');
    hold(ax, 'on');
    grid(ax, 'on');
    view(ax, 30, 30);
    xlabel(ax, 'X (m)');
    ylabel(ax, 'Y (m)');
    zlabel(ax, 'Z (m)');
    title(ax, 'Wind Turbine 3D Model');
    axis(ax, 'equal');
    
    % Create tab group for graphs
    tabGroup = uitabgroup('Parent', rightPanel, ...
                          'Position', [0.05, 0.05, 0.9, 0.45]);
    
    % Power output tab
    powerTab = uitab(tabGroup, 'Title', 'Power Output');
    powerAxes = axes('Parent', powerTab, ...
                     'Position', [0.1, 0.15, 0.85, 0.75]);
    grid(powerAxes, 'on');
    title(powerAxes, 'Power Output (kW)');
    xlabel(powerAxes, 'Time (s)');
    ylabel(powerAxes, 'Power (kW)');
    
    % Rotation speed tab
    speedTab = uitab(tabGroup, 'Title', 'Rotation Speed');
    speedAxes = axes('Parent', speedTab, ...
                     'Position', [0.1, 0.15, 0.85, 0.75]);
    grid(speedAxes, 'on');
    title(speedAxes, 'Rotation Speed (RPM)');
    xlabel(speedAxes, 'Time (s)');
    ylabel(speedAxes, 'Speed (RPM)');
    
    % Stress monitoring tab
    stressTab = uitab(tabGroup, 'Title', 'Blade Stress');
    stressAxes = axes('Parent', stressTab, ...
                      'Position', [0.1, 0.15, 0.85, 0.75]);
    grid(stressAxes, 'on');
    title(stressAxes, 'Blade Stress (MPa)');
    xlabel(stressAxes, 'Time (s)');
    ylabel(stressAxes, 'Stress (MPa)');
    
    % Part selection listbox
    uicontrol('Parent', leftPanel, ...
              'Style', 'text', ...
              'String', 'Select Turbine Part:', ...
              'Position', [20, 550, 200, 25], ...
              'BackgroundColor', [0.9, 0.9, 0.9], ...
              'FontSize', 11, ...
              'FontWeight', 'bold');
          
    partList = uicontrol('Parent', leftPanel, ...
                         'Style', 'listbox', ...
                         'String', {'Tower', 'Nacelle', 'Hub', 'Blade 1', 'Blade 2', 'Blade 3', 'Generator'}, ...
                         'Position', [20, 450, 200, 100], ...
                         'Callback', @partSelected, ...
                         'FontSize', 10);
    
    % Parameter display
    paramLabel = uicontrol('Parent', leftPanel, ...
                           'Style', 'text', ...
                           'String', 'Parameters for Selected Part:', ...
                           'Position', [20, 420, 200, 25], ...
                           'BackgroundColor', [0.9, 0.9, 0.9], ...
                           'FontSize', 11, ...
                           'FontWeight', 'bold');
    
    paramValue = uicontrol('Parent', leftPanel, ...
                           'Style', 'edit', ...
                           'String', 'Select a part to view parameters', ...
                           'Max', 10, ...
                           'Min', 0, ...
                           'Position', [20, 300, 200, 120], ...
                           'HorizontalAlignment', 'left', ...
                           'BackgroundColor', 'white', ...
                           'FontSize', 10, ...
                           'Enable', 'inactive');
    
    % Control panel
    controlLabel = uicontrol('Parent', leftPanel, ...
                             'Style', 'text', ...
                             'String', 'No controls available', ...
                             'Position', [20, 270, 200, 25], ...
                             'BackgroundColor', [0.9, 0.9, 0.9], ...
                             'FontSize', 11, ...
                             'FontWeight', 'bold');
    
    controlSlider = uicontrol('Parent', leftPanel, ...
                              'Style', 'slider', ...
                              'Position', [20, 240, 200, 20], ...
                              'Callback', @controlChanged, ...
                              'Visible', 'off');
    
    controlEdit = uicontrol('Parent', leftPanel, ...
                            'Style', 'edit', ...
                            'String', '0', ...
                            'Position', [180, 210, 40, 25], ...
                            'Callback', @controlEditChanged, ...
                            'Visible', 'off');
    
    % Wind speed control
    uicontrol('Parent', leftPanel, ...
              'Style', 'text', ...
              'String', 'Wind Speed (m/s):', ...
              'Position', [20, 170, 200, 25], ...
              'BackgroundColor', [0.9, 0.9, 0.9], ...
              'FontSize', 11, ...
              'FontWeight', 'bold');
    
    windSlider = uicontrol('Parent', leftPanel, ...
                           'Style', 'slider', ...
                           'Min', 0, ...
                           'Max', 25, ...
                           'Value', 10, ...
                           'Position', [20, 140, 200, 20], ...
                           'Callback', @windSpeedChanged);
    
    windValue = uicontrol('Parent', leftPanel, ...
                          'Style', 'text', ...
                          'String', '10 m/s', ...
                          'Position', [180, 110, 40, 25], ...
                          'BackgroundColor', [0.9, 0.9, 0.9]);
    
    % Simulation control buttons
    uicontrol('Parent', leftPanel, ...
              'Style', 'pushbutton', ...
              'String', 'Start Simulation', ...
              'Position', [20, 60, 200, 30], ...
              'Callback', @startSimulation, ...
              'BackgroundColor', [0.4, 0.8, 0.4], ...
              'FontSize', 11, ...
              'FontWeight', 'bold');
    
    uicontrol('Parent', leftPanel, ...
              'Style', 'pushbutton', ...
              'String', 'Reset Simulation', ...
              'Position', [20, 20, 200, 30], ...
              'Callback', @resetSimulation, ...
              'BackgroundColor', [0.8, 0.4, 0.4], ...
              'FontSize', 11, ...
              'FontWeight', 'bold');
    
    % Initialize simulation data
    simulationData = struct(...
        'Time', 0, ...
        'Power', 0, ...
        'Speed', 0, ...
        'Stress', 0, ...
        'Running', false, ...
        'Timer', [], ...
        'WindSpeed', 10, ...
        'BladeAngle', 5, ...
        'YawAngle', 0, ...
        'GeneratorLoad', 0.8, ...
        'SelectedPart', '' ...
    );
    
    % Create wind turbine model
    turbineParts = createWindTurbineModel(ax);
    
    % Store handles in figure for callbacks
    handles = struct(...
        'Figure', fig, ...
        'Axes', ax, ...
        'PowerAxes', powerAxes, ...
        'SpeedAxes', speedAxes, ...
        'StressAxes', stressAxes, ...
        'PartList', partList, ...
        'ParamValue', paramValue, ...
        'ControlLabel', controlLabel, ...
        'ControlSlider', controlSlider, ...
        'ControlEdit', controlEdit, ...
        'WindSlider', windSlider, ...
        'WindValue', windValue, ...
        'TurbineParts', turbineParts, ...
        'SimulationData', simulationData ...
    );
    
    guidata(fig, handles);
    
    % Initialize plots
    initializePlots(handles);
    
    % Set up part selection
    partSelected(partList, []);
    
    % Display initial information
    fprintf('Wind Turbine Simulator Initialized\n');
    fprintf('Instructions:\n');
    fprintf('1. Select a turbine part from the list to view its parameters\n');
    fprintf('2. Adjust wind speed using the slider\n');
    fprintf('3. Click "Start Simulation" to begin\n');
    fprintf('4. Monitor performance in the graphs\n');
    
    %% Nested Functions for Callbacks and Operations
    
    function partSelected(~, ~)
        handles = guidata(fig);
        selectedPart = handles.PartList.String{handles.PartList.Value};
        handles.SimulationData.SelectedPart = selectedPart;
        
        % Update parameter display based on selected part
        switch selectedPart
            case 'Tower'
                paramText = sprintf('Height: 80 m\nDiameter: 1 m\nMaterial: Steel\nMass: 50 tons');
                setControls(handles, 'Yaw Angle', 'deg', -180, 180, 0);
                
            case 'Nacelle'
                paramText = sprintf('Length: 4 m\nWidth: 2 m\nHeight: 4 m\nWeight: 15 tons');
                setControls(handles, 'Yaw Angle', 'deg', -180, 180, 0);
                
            case 'Hub'
                paramText = sprintf('Diameter: 4 m\nMaterial: Cast Iron\nBlade Count: 3');
                setControls(handles, 'Blade Angle', 'deg', -5, 25, 5);
                
            case {'Blade 1', 'Blade 2', 'Blade 3'}
                paramText = sprintf('Length: 8.5 m\nMaterial: Fiberglass\nAirfoil: NACA 4415');
                setControls(handles, 'Blade Angle', 'deg', -5, 25, 5);
                
            case 'Generator'
                paramText = sprintf('Power: 2 MW\nEfficiency: 95%%\nVoltage: 690 V');
                setControls(handles, 'Load Factor', '', 0.1, 1, 0.8);
                
            otherwise
                paramText = 'Select a part to view parameters';
                hideControls(handles);
        end
        
        handles.ParamValue.String = paramText;
        guidata(fig, handles);
    end
    
    function setControls(handles, label, unit, minVal, maxVal, currentVal)
        handles.ControlLabel.String = [label ' (' unit ')'];
        handles.ControlSlider.Min = minVal;
        handles.ControlSlider.Max = maxVal;
        handles.ControlSlider.Value = currentVal;
        handles.ControlEdit.String = num2str(currentVal);
        handles.ControlSlider.Visible = 'on';
        handles.ControlEdit.Visible = 'on';
    end
    
    function hideControls(handles)
        handles.ControlLabel.String = 'No controls available';
        handles.ControlSlider.Visible = 'off';
        handles.ControlEdit.Visible = 'off';
    end
    
    function controlChanged(~, ~)
        handles = guidata(fig);
        value = handles.ControlSlider.Value;
        handles.ControlEdit.String = num2str(value);
        
        % Update the appropriate parameter based on selected part
        switch handles.SimulationData.SelectedPart
            case {'Nacelle', 'Tower'}
                handles.SimulationData.YawAngle = value;
                
            case {'Hub', 'Blade 1', 'Blade 2', 'Blade 3'}
                handles.SimulationData.BladeAngle = value;
                
            case 'Generator'
                handles.SimulationData.GeneratorLoad = value;
        end
        
        guidata(fig, handles);
    end
    
    function controlEditChanged(~, ~)
        handles = guidata(fig);
        value = str2double(handles.ControlEdit.String);
        
        if ~isnan(value)
            % Validate the value against slider limits
            if value < handles.ControlSlider.Min
                value = handles.ControlSlider.Min;
            elseif value > handles.ControlSlider.Max
                value = handles.ControlSlider.Max;
            end
            
            handles.ControlSlider.Value = value;
            handles.ControlEdit.String = num2str(value);
            
            % Update the appropriate parameter based on selected part
            switch handles.SimulationData.SelectedPart
                case {'Nacelle', 'Tower'}
                    handles.SimulationData.YawAngle = value;
                    
                case {'Hub', 'Blade 1', 'Blade 2', 'Blade 3'}
                    handles.SimulationData.BladeAngle = value;
                    
                case 'Generator'
                    handles.SimulationData.GeneratorLoad = value;
            end
        end
        
        guidata(fig, handles);
    end
    
    function windSpeedChanged(~, ~)
        handles = guidata(fig);
        windSpeed = handles.WindSlider.Value;
        handles.WindValue.String = sprintf('%d m/s', round(windSpeed));
        handles.SimulationData.WindSpeed = windSpeed;
        guidata(fig, handles);
    end
    
    function startSimulation(~, ~)
        handles = guidata(fig);
        
        if handles.SimulationData.Running
            % Stop the simulation
            stop(handles.SimulationData.Timer);
            delete(handles.SimulationData.Timer);
            handles.SimulationData.Running = false;
            guidata(fig, handles);
        else
            % Start the simulation
            handles.SimulationData.Running = true;
            handles.SimulationData.Timer = timer(...
                'ExecutionMode', 'fixedRate', ...
                'Period', 0.1, ...
                'TimerFcn', @(~,~) updateSimulation(handles));
            start(handles.SimulationData.Timer);
            guidata(fig, handles);
        end
    end
    
    function resetSimulation(~, ~)
        handles = guidata(fig);
        
        % Stop the timer if running
        if handles.SimulationData.Running
            stop(handles.SimulationData.Timer);
            delete(handles.SimulationData.Timer);
        end
        
        % Reset simulation data
        handles.SimulationData.Time = 0;
        handles.SimulationData.Power = 0;
        handles.SimulationData.Speed = 0;
        handles.SimulationData.Stress = 0;
        handles.SimulationData.Running = false;
        handles.SimulationData.WindSpeed = 10;
        handles.SimulationData.BladeAngle = 5;
        handles.SimulationData.YawAngle = 0;
        handles.SimulationData.GeneratorLoad = 0.8;
        
        % Reset controls
        handles.WindSlider.Value = 10;
        handles.WindValue.String = '10 m/s';
        
        % Reset plots
        initializePlots(handles);
        
        guidata(fig, handles);
    end
    
    function updateSimulation(handles)
        % Update simulation data
        handles.SimulationData.Time(end+1) = handles.SimulationData.Time(end) + 0.1;
        
        % Calculate performance metrics based on current settings
        windFactor = handles.SimulationData.WindSpeed / 15;
        loadFactor = handles.SimulationData.GeneratorLoad;
        yawFactor = 1 - abs(handles.SimulationData.YawAngle) / 180;
        bladeFactor = 1 - (handles.SimulationData.BladeAngle - 5) / 30;
        
        % Power calculation
        handles.SimulationData.Power(end+1) = 2000 * windFactor * loadFactor * yawFactor * bladeFactor;
        
        % Rotation speed calculation
        handles.SimulationData.Speed(end+1) = min(20, handles.SimulationData.WindSpeed * 0.8 / ...
            (1 + handles.SimulationData.BladeAngle/5)) * (1 - handles.SimulationData.GeneratorLoad/10);
        
        % Stress calculation
        handles.SimulationData.Stress(end+1) = 50 + 30 * sin(handles.SimulationData.Time(end)) + ...
            10 * handles.SimulationData.WindSpeed/15;
        
        % Keep only last 100 data points
        if length(handles.SimulationData.Time) > 100
            handles.SimulationData.Time = handles.SimulationData.Time(end-99:end);
            handles.SimulationData.Power = handles.SimulationData.Power(end-99:end);
            handles.SimulationData.Speed = handles.SimulationData.Speed(end-99:end);
            handles.SimulationData.Stress = handles.SimulationData.Stress(end-99:end);
        end
        
        % Update plots
        plot(handles.PowerAxes, handles.SimulationData.Time, handles.SimulationData.Power, 'b-', 'LineWidth', 1.5);
        title(handles.PowerAxes, 'Power Output (kW)');
        xlabel(handles.PowerAxes, 'Time (s)');
        grid(handles.PowerAxes, 'on');
        
        plot(handles.SpeedAxes, handles.SimulationData.Time, handles.SimulationData.Speed, 'r-', 'LineWidth', 1.5);
        title(handles.SpeedAxes, 'Rotation Speed (RPM)');
        xlabel(handles.SpeedAxes, 'Time (s)');
        grid(handles.SpeedAxes, 'on');
        
        plot(handles.StressAxes, handles.SimulationData.Time, handles.SimulationData.Stress, 'g-', 'LineWidth', 1.5);
        title(handles.StressAxes, 'Blade Stress (MPa)');
        xlabel(handles.StressAxes, 'Time (s)');
        grid(handles.StressAxes, 'on');
        
        % Update the figure data
        guidata(handles.Figure, handles);
    end
    
    function initializePlots(handles)
        % Initialize plots with empty data
        plot(handles.PowerAxes, 0, 0, 'b-', 'LineWidth', 1.5);
        title(handles.PowerAxes, 'Power Output (kW)');
        xlabel(handles.PowerAxes, 'Time (s)');
        grid(handles.PowerAxes, 'on');
        
        plot(handles.SpeedAxes, 0, 0, 'r-', 'LineWidth', 1.5);
        title(handles.SpeedAxes, 'Rotation Speed (RPM)');
        xlabel(handles.SpeedAxes, 'Time (s)');
        grid(handles.SpeedAxes, 'on');
        
        plot(handles.StressAxes, 0, 0, 'g-', 'LineWidth', 1.5);
        title(handles.StressAxes, 'Blade Stress (MPa)');
        xlabel(handles.StressAxes, 'Time (s)');
        grid(handles.StressAxes, 'on');
    end
    
    function closeFigure(~, ~)
        % Clean up function when closing the figure
        handles = guidata(fig);
        
        % Stop the timer if running
        if handles.SimulationData.Running
            stop(handles.SimulationData.Timer);
            delete(handles.SimulationData.Timer);
        end
        
        % Delete the figure
        delete(fig);
    end
end

%% Helper function to create the wind turbine model
function turbineParts = createWindTurbineModel(ax)
    hold(ax, 'on');
    
    % Tower (cylinder)
    [x, y, z] = cylinder(0.5);
    z = z * 80;
    tower = surf(ax, x, y, z, 'FaceColor', [0.6 0.6 0.6], 'EdgeColor', 'none');
    
    % Nacelle (box)
    [x, y, z] = meshgrid(-2:4:2, -1:2:1, 78:4:82);
    nacelle = surf(ax, x(:,[1 3 3 1 1]), y(:,[1 3 3 1 1]), z(:,[1 1 3 3 1]),...
        'FaceColor', [0.8 0.2 0.2], 'EdgeColor', 'none');
    
    % Hub (sphere)
    [x, y, z] = sphere;
    hub = surf(ax, 2*x+4, 2*y, 2*z+80, 'FaceColor', [0.3 0.3 0.3], 'EdgeColor', 'none');
    
    % Blades (3 airfoils)
    blade_points = [0 0; 0.1 1; 1 8; 0.2 8.5; 0 8.5];
    blades = gobjects(1, 3);
    
    for i = 1:3
        angle = (i-1) * 120;
        x_blade = blade_points(:,2) .* cosd(angle) - blade_points(:,1) .* sind(angle);
        y_blade = blade_points(:,2) .* sind(angle) + blade_points(:,1) .* cosd(angle);
        z_blade = zeros(size(x_blade)) + 80;
        
        blades(i) = patch(ax, x_blade+4, y_blade, z_blade,...
            [0.9 0.9 0.9], 'FaceAlpha', 0.8, 'EdgeColor', 'none');
    end
    
    % Generator (cylinder inside nacelle)
    [x, y, z] = cylinder(0.3);
    z = z * 2 + 78;
    generator = surf(ax, x+2, y, z, 'FaceColor', [0.2 0.2 0.8], 'EdgeColor', 'none');
    
    hold(ax, 'off');
    axis(ax, 'equal');
    view(ax, 30, 30);
    grid(ax, 'on');
    xlabel(ax, 'X (m)');
    ylabel(ax, 'Y (m)');
    zlabel(ax, 'Z (m)');
    title(ax, 'Wind Turbine 3D Model');
    
    % Store all parts in a structure
    turbineParts = struct(...
        'Tower', tower, ...
        'Nacelle', nacelle, ...
        'Hub', hub, ...
        'Blades', blades, ...
        'Generator', generator ...
    );
end