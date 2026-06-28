classdef LinearAlgebraCalculatorApp < matlab.apps.AppBase
    % 线性代数计算器

    properties (Access = public)
        UIFigure matlab.ui.Figure
        StartPanel matlab.ui.container.Panel
        MainPanel matlab.ui.container.Panel

        TitleLabel matlab.ui.control.Label
        AuthorLabel matlab.ui.control.Label
        LogoAxes matlab.ui.control.UIAxes
        VersionLabel matlab.ui.control.Label
        EnterButton matlab.ui.control.Button
        StartHintLabel matlab.ui.control.Label

        InputCard matlab.ui.container.Panel
        ResultCard matlab.ui.container.Panel
        ControlTitleLabel matlab.ui.control.Label
        ControlHintLabel matlab.ui.control.Label
        ResultSectionTitleLabel matlab.ui.control.Label
        MatrixALabel matlab.ui.control.Label
        MatrixAEditField matlab.ui.control.EditField
        MatrixBLabel matlab.ui.control.Label
        MatrixBEditField matlab.ui.control.EditField
        OperationDropDownLabel matlab.ui.control.Label
        OperationDropDown matlab.ui.control.DropDown
        ArithmeticDropDownLabel matlab.ui.control.Label
        ArithmeticDropDown matlab.ui.control.DropDown
        FlipDirectionDropDownLabel matlab.ui.control.Label
        FlipDirectionDropDown matlab.ui.control.DropDown
        OrthogonalityModeLabel matlab.ui.control.Label
        OrthogonalityModeDropDown matlab.ui.control.DropDown
        ComputeButton matlab.ui.control.Button
        BackButton matlab.ui.control.Button

        ResultLabel matlab.ui.control.Label
        ResultEditField matlab.ui.control.EditField
        ResultTable matlab.ui.control.Table
        OrthogonalityLabel matlab.ui.control.Label
        VectorSpaceLabel matlab.ui.control.Label
        VectorSpaceTable matlab.ui.control.Table
    end

    methods (Access = private)
        function startupFcn(app)
            app.MainPanel.Visible = 'off';
            app.StartPanel.Visible = 'on';
            app.VersionLabel.Text = ['v1.0  ', datestr(now, 'yyyy-mm-dd')];

            app.OperationDropDown.Items = {'四则运算', '翻转', '正交性', '向量空间'};
            app.OperationDropDown.Value = '四则运算';
            app.ArithmeticDropDown.Items = {'加法', '减法', '乘法', '除法'};
            app.ArithmeticDropDown.Value = '加法';
            app.FlipDirectionDropDown.Items = {'上下翻转', '左右翻转'};
            app.FlipDirectionDropDown.Value = '上下翻转';
            app.OrthogonalityModeDropDown.Items = {'单矩阵正交', '双矩阵正交'};
            app.OrthogonalityModeDropDown.Value = '单矩阵正交';

            app.MatrixAEditField.Value = '[1 2; 3 4]';
            app.MatrixBEditField.Value = '[5 6; 7 8]';

            app.clearOutputs();
            app.updateModeUI();
        end

        function EnterButtonPushed(app, ~)
            app.StartPanel.Visible = 'off';
            app.MainPanel.Visible = 'on';
        end

        function BackButtonPushed(app, ~)
            app.MainPanel.Visible = 'off';
            app.StartPanel.Visible = 'on';
        end

        function OperationChanged(app, ~)
            app.updateModeUI();
            app.clearOutputs();
        end

        function OrthogonalityModeChanged(app, ~)
            app.updateModeUI();
            app.clearOutputs();
        end

        function ComputeButtonPushed(app, ~)
            try
                switch app.OperationDropDown.Value
                    case '四则运算'
                        A = app.parseMatrix(app.MatrixAEditField.Value);
                        B = app.parseMatrix(app.MatrixBEditField.Value);
                        app.computeArithmetic(A, B);
                    case '翻转'
                        A = app.parseMatrix(app.MatrixAEditField.Value);
                        app.computeFlip(A);
                    case '正交性'
                        A = app.parseMatrix(app.MatrixAEditField.Value);
                        if strcmp(app.OrthogonalityModeDropDown.Value, '双矩阵正交')
                            B = app.parseMatrix(app.MatrixBEditField.Value);
                            app.computeOrthogonality(A, B);
                        else
                            app.computeOrthogonality(A, []);
                        end
                    case '向量空间'
                        A = app.parseMatrix(app.MatrixAEditField.Value);
                        app.computeVectorSpace(A);
                end
            catch ME
                uialert(app.UIFigure, ME.message, '输入或计算错误');
                app.clearOutputs();
            end
        end

        function updateModeUI(app)
            op = app.OperationDropDown.Value;
            needsB = strcmp(op, '四则运算') || ...
                (strcmp(op, '正交性') && strcmp(app.OrthogonalityModeDropDown.Value, '双矩阵正交'));

            app.setLabeledControlState(app.MatrixBLabel, app.MatrixBEditField, needsB);
            app.setLabeledControlState(app.ArithmeticDropDownLabel, app.ArithmeticDropDown, strcmp(op, '四则运算'));
            app.setLabeledControlState(app.FlipDirectionDropDownLabel, app.FlipDirectionDropDown, strcmp(op, '翻转'));
            app.setLabeledControlState(app.OrthogonalityModeLabel, app.OrthogonalityModeDropDown, strcmp(op, '正交性'));

            if strcmp(op, '四则运算')
                app.MatrixALabel.Text = '矩阵 A';
                app.MatrixBLabel.Text = '矩阵 B';
            elseif strcmp(op, '翻转')
                app.MatrixALabel.Text = '待翻转矩阵';
                app.MatrixBLabel.Text = '矩阵 B';
            elseif strcmp(op, '正交性')
                app.MatrixALabel.Text = '矩阵 A';
                app.MatrixBLabel.Text = '矩阵 B';
            else
                app.MatrixALabel.Text = '待分析矩阵';
                app.MatrixBLabel.Text = '矩阵 B';
            end
        end

        function setLabeledControlState(~, labelHandle, controlHandle, isEnabled)
            if isEnabled
                labelHandle.FontColor = [0.15 0.15 0.15];
                controlHandle.Enable = 'on';
                controlHandle.BackgroundColor = [1 1 1];
            else
                labelHandle.FontColor = [0.60 0.60 0.60];
                controlHandle.Enable = 'off';
                controlHandle.BackgroundColor = [0.94 0.94 0.94];
            end
        end

        function M = parseMatrix(~, str)
            if isstring(str) || ischar(str)
                M = str2num(str); %#ok<ST2NM>
            elseif isnumeric(str)
                M = str;
            else
                error('请输入合法的矩阵格式，例如 [1 2; 3 4]。');
            end

            if isempty(M) || ~isnumeric(M)
                error('矩阵解析失败，请检查输入格式。');
            end
        end

        function computeArithmetic(app, A, B)
            switch app.ArithmeticDropDown.Value
                case '加法'
                    if ~isequal(size(A), size(B))
                        error('加法要求 A 和 B 维度一致。');
                    end
                    result = A + B;
                    app.showMatrixResult(result, sprintf('加法结果：%s', mat2str(result)));
                case '减法'
                    if ~isequal(size(A), size(B))
                        error('减法要求 A 和 B 维度一致。');
                    end
                    result = A - B;
                    app.showMatrixResult(result, sprintf('减法结果：%s', mat2str(result)));
                case '乘法'
                    if size(A, 2) ~= size(B, 1)
                        error('乘法要求 A 的列数等于 B 的行数。');
                    end
                    result = A * B;
                    app.showMatrixResult(result, sprintf('乘法结果：%s', mat2str(result)));
                case '除法'
                    if size(B, 1) ~= size(B, 2)
                        error('除法要求 B 为方阵。');
                    end
                    if size(A, 2) ~= size(B, 1)
                        error('除法要求 A 的列数等于 B 的阶数。');
                    end
                    if rcond(B) < 1e-12
                        error('矩阵 B 不可逆，无法执行除法。');
                    end
                    result = A / B;
                    app.showMatrixResult(result, sprintf('除法结果：%s', mat2str(result)));
            end
        end

        function computeFlip(app, A)
            if strcmp(app.FlipDirectionDropDown.Value, '上下翻转')
                result = flipud(A);
                app.showMatrixResult(result, sprintf('上下翻转结果：%s', mat2str(result)));
            else
                result = fliplr(A);
                app.showMatrixResult(result, sprintf('左右翻转结果：%s', mat2str(result)));
            end
        end

        function computeOrthogonality(app, A, B)
            tol = 1e-10;
            app.clearOutputs();

            if isempty(B)
                if size(A, 1) ~= size(A, 2)
                    error('单矩阵正交判断要求输入方阵。');
                end
                isOrtho = norm(A' * A - eye(size(A)), 'fro') < tol;
                app.OrthogonalityLabel.Text = ['正交性结果：', app.boolText(isOrtho, '是正交矩阵', '不是正交矩阵')];
                app.ResultEditField.Value = '已完成单矩阵正交性判断。';
            else
                if size(A, 1) ~= size(B, 1)
                    error('双矩阵正交判断要求 A 和 B 的行数一致。');
                end
                isOrtho = norm(A' * B, 'fro') < tol;
                app.OrthogonalityLabel.Text = ['正交性结果：', app.boolText(isOrtho, '彼此正交', '不彼此正交')];
                app.ResultEditField.Value = '已完成双矩阵正交性判断。';
            end
        end

        function computeVectorSpace(app, A)
            [~, pivotCols] = rref(A);
            if isempty(pivotCols)
                basis = zeros(size(A, 1), 0);
            else
                basis = A(:, pivotCols);
            end

            app.clearOutputs();
            app.ResultEditField.Value = sprintf('列空间基向量已显示，共 %d 个。', size(basis, 2));
            app.VectorSpaceTable.Data = num2cell(basis);
            app.ResultTable.Data = num2cell(basis);
        end

        function showMatrixResult(app, matrixData, text)
            app.clearOutputs();
            app.ResultEditField.Value = text;
            app.ResultTable.Data = num2cell(matrixData);
        end

        function clearOutputs(app)
            app.ResultEditField.Value = '';
            app.ResultTable.Data = {};
            app.VectorSpaceTable.Data = {};
            app.OrthogonalityLabel.Text = '正交性结果：';
        end

        function text = boolText(~, cond, yesText, noText)
            if cond
                text = yesText;
            else
                text = noText;
            end
        end

        function UIFigureCloseRequest(app, ~)
            delete(app);
        end

        function createComponents(app)
            app.UIFigure = uifigure('Visible', 'off');
            app.UIFigure.Position = [100 100 1120 720];
            app.UIFigure.Name = '线性代数计算器';
            app.UIFigure.Color = [0.97 0.98 1.0];
            app.UIFigure.CloseRequestFcn = createCallbackFcn(app, @UIFigureCloseRequest, true);

            app.StartPanel = uipanel(app.UIFigure, ...
                'Position', [0 0 1120 720], ...
                'BackgroundColor', [0.97 0.98 1.0], ...
                'BorderType', 'none');
            app.TitleLabel = uilabel(app.StartPanel, ...
                'Text', '线性代数计算器', ...
                'FontSize', 28, ...
                'FontWeight', 'bold', ...
                'HorizontalAlignment', 'center', ...
                'Position', [390 575 340 42]);
            app.AuthorLabel = uilabel(app.StartPanel, ...
                'Text', '作者：林曼卿', ...
                'FontSize', 14, ...
                'HorizontalAlignment', 'center', ...
                'Position', [435 535 250 24]);
            app.LogoAxes = uiaxes(app.StartPanel, 'Position', [405 325 310 180]);
            app.LogoAxes.Box = 'on';
            app.LogoAxes.XColor = [0.3 0.3 0.7];
            app.LogoAxes.YColor = [0.3 0.3 0.7];
            app.LogoAxes.Color = [1 1 1];
            axis(app.LogoAxes, 'off');
            t = linspace(0, 2 * pi, 300);
            plot(app.LogoAxes, cos(t), sin(t), 'LineWidth', 3, 'Color', [0.2 0.45 0.95]);
            hold(app.LogoAxes, 'on');
            plot(app.LogoAxes, 0.5 * cos(t), 0.5 * sin(t), '--', 'LineWidth', 1.5, 'Color', [0.9 0.4 0.2]);
            hold(app.LogoAxes, 'off');
            app.VersionLabel = uilabel(app.StartPanel, ...
                'Text', 'v1.0', ...
                'FontSize', 13, ...
                'HorizontalAlignment', 'center', ...
                'Position', [470 285 180 22]);
            app.StartHintLabel = uilabel(app.StartPanel, ...
                'Text', '点击下方按钮进入主计算界面', ...
                'FontSize', 11, ...
                'HorizontalAlignment', 'center', ...
                'FontColor', [0.35 0.35 0.35], ...
                'Position', [430 250 260 20]);
            app.EnterButton = uibutton(app.StartPanel, 'push', ...
                'Text', '进入计算器', ...
                'FontSize', 15, ...
                'BackgroundColor', [0.2 0.45 0.95], ...
                'FontColor', [1 1 1], ...
                'Position', [438 205 245 42]);
            app.EnterButton.ButtonPushedFcn = createCallbackFcn(app, @EnterButtonPushed, true);

            app.MainPanel = uipanel(app.UIFigure, ...
                'Position', [0 0 1120 720], ...
                'BackgroundColor', [0.97 0.98 1.0], ...
                'BorderType', 'none');

            app.InputCard = uipanel(app.MainPanel, ...
                'Position', [30 60 350 610], ...
                'BackgroundColor', [1 1 1], ...
                'BorderType', 'line', ...
                'HighlightColor', [0.8 0.84 0.93]);
            app.ControlTitleLabel = uilabel(app.InputCard, ...
                'Text', '功能控制区', ...
                'FontSize', 20, ...
                'FontWeight', 'bold', ...
                'Position', [20 560 160 28]);
            app.ControlHintLabel = uilabel(app.InputCard, ...
                'Text', '根据所选功能自动启用对应输入项', ...
                'FontSize', 11, ...
                'FontColor', [0.4 0.4 0.4], ...
                'Position', [20 535 220 18]);

            app.OperationDropDownLabel = uilabel(app.InputCard, 'Text', '功能选择', 'FontSize', 13, 'Position', [20 485 100 22]);
            app.OperationDropDown = uidropdown(app.InputCard, ...
                'Position', [20 455 150 30], ...
                'BackgroundColor', [1 1 1]);
            app.OperationDropDown.ValueChangedFcn = createCallbackFcn(app, @OperationChanged, true);

            app.ArithmeticDropDownLabel = uilabel(app.InputCard, 'Text', '四则运算类型', 'FontSize', 13, 'Position', [190 485 120 22]);
            app.ArithmeticDropDown = uidropdown(app.InputCard, 'Position', [190 455 130 30], 'BackgroundColor', [1 1 1]);

            app.FlipDirectionDropDownLabel = uilabel(app.InputCard, 'Text', '翻转方向', 'FontSize', 13, 'Position', [20 405 100 22]);
            app.FlipDirectionDropDown = uidropdown(app.InputCard, 'Position', [20 375 150 30], 'BackgroundColor', [1 1 1]);

            app.OrthogonalityModeLabel = uilabel(app.InputCard, 'Text', '正交判断模式', 'FontSize', 13, 'Position', [190 405 120 22]);
            app.OrthogonalityModeDropDown = uidropdown(app.InputCard, ...
                'Position', [190 375 130 30], ...
                'BackgroundColor', [1 1 1]);
            app.OrthogonalityModeDropDown.ValueChangedFcn = createCallbackFcn(app, @OrthogonalityModeChanged, true);

            app.MatrixALabel = uilabel(app.InputCard, 'Text', '矩阵 A', 'FontSize', 13, 'Position', [20 320 120 22]);
            app.MatrixAEditField = uieditfield(app.InputCard, 'text', 'Position', [20 290 300 30]);
            app.MatrixBLabel = uilabel(app.InputCard, 'Text', '矩阵 B', 'FontSize', 13, 'Position', [20 240 120 22]);
            app.MatrixBEditField = uieditfield(app.InputCard, 'text', 'Position', [20 210 300 30]);

            app.ComputeButton = uibutton(app.InputCard, 'push', ...
                'Text', '计算', ...
                'FontSize', 14, ...
                'BackgroundColor', [0.16 0.58 0.35], ...
                'FontColor', [1 1 1], ...
                'Position', [20 145 145 38]);
            app.ComputeButton.ButtonPushedFcn = createCallbackFcn(app, @ComputeButtonPushed, true);
            app.BackButton = uibutton(app.InputCard, 'push', ...
                'Text', '返回上一级', ...
                'FontSize', 14, ...
                'BackgroundColor', [0.55 0.55 0.55], ...
                'FontColor', [1 1 1], ...
                'Position', [175 145 145 38]);
            app.BackButton.ButtonPushedFcn = createCallbackFcn(app, @BackButtonPushed, true);

            app.ResultCard = uipanel(app.MainPanel, ...
                'Position', [410 60 680 610], ...
                'BackgroundColor', [1 1 1], ...
                'BorderType', 'line', ...
                'HighlightColor', [0.8 0.84 0.93]);
            app.ResultSectionTitleLabel = uilabel(app.ResultCard, ...
                'Text', '结果展示区', ...
                'FontSize', 20, ...
                'FontWeight', 'bold', ...
                'Position', [20 560 160 28]);

            app.ResultLabel = uilabel(app.ResultCard, 'Text', '结果文本', 'FontSize', 14, 'FontWeight', 'bold', 'Position', [20 510 100 22]);
            app.ResultEditField = uieditfield(app.ResultCard, ...
                'text', ...
                'Editable', 'off', ...
                'BackgroundColor', [0.98 0.99 1.0], ...
                'Position', [20 475 635 30]);

            app.ResultTable = uitable(app.ResultCard, 'Position', [20 215 300 235]);
            app.OrthogonalityLabel = uilabel(app.ResultCard, ...
                'Text', '正交性结果：', ...
                'FontSize', 13, ...
                'Position', [350 420 280 22]);
            app.VectorSpaceLabel = uilabel(app.ResultCard, ...
                'Text', '向量空间基', ...
                'FontSize', 14, ...
                'FontWeight', 'bold', ...
                'Position', [350 380 100 22]);
            app.VectorSpaceTable = uitable(app.ResultCard, 'Position', [350 215 305 145]);

            app.UIFigure.Visible = 'on';
        end
    end

    methods (Access = public)
        function app = LinearAlgebraCalculatorApp
            createComponents(app);
            registerApp(app, app.UIFigure);
            runStartupFcn(app, @startupFcn);
            if nargout == 0
                clear app
            end
        end

        function delete(app)
            if isvalid(app.UIFigure)
                delete(app.UIFigure);
            end
        end
    end
end
