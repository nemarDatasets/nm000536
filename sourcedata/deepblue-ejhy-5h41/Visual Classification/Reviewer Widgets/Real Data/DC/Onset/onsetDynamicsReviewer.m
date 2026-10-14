% 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Originally written by S. Gliske (sgliske@umich.edu)
% Purpose: The class for the hfoValidationWigit
% (c) 2015 University of Michigan
% All rights reserved.
%
% This is a modified version of S. Gliske's code
% Purpose: The class for the onsetDynamicsReviewer
% Changes: Modified to present seizure data (filtered and raw) and provide buttons for
% bifurcation classification. 
% Modified nominally by D. Crisp (dncrisp@umich.edu)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%
classdef onsetDynamicsReviewer < handle
    % properties
    properties
        handles
        lastAskedTic
        saveFreq
        startTic
        reviewerID
        fs
        waveforms
        times
        numWaveforms
        idx
        order
        label
    end

    % methods
    methods
        
        % constructor
        function obj = onsetDynamicsReviewer
            % times
            obj.saveFreq = 300;
            obj.lastAskedTic = uint64(0);
            obj.startTic = tic;

            % load data
            f = load('DC_Coupled_onsetAll_SteveStyle.mat');
            obj.fs = f.fs;
            obj.waveforms = f.waveforms;
            obj.times = f.times;
            clear f;

            % reset the seed
            rng('shuffle');

            % prep for plotting and indicing
            obj.idx = 1;
            obj.numWaveforms = length(obj.waveforms);
            obj.label = zeros(1,obj.numWaveforms);
            obj.order = randperm(obj.numWaveforms);

            obj.reviewerID = inputdlg( 'Please enter a unique reviewer ID', 'ReviewerID', 1, {'reviewer-A'} );
            if( isempty(obj.reviewerID) || isempty(obj.reviewerID{1}) )
               waitfor(errordlg('You must enter a non-empty string as a reviewer ID', 'Invalid input'));
               return
            end
            obj.reviewerID = obj.reviewerID{1};

            % make window
            ar = get(0,'ScreenSize');
            width = 0.9*(ar(3)-ar(1));
            height = 0.4*(ar(4)-ar(2));
            p = 50+[0 0 width height];
            obj.handles.fig = figure('Toolbar','figure','Menubar','none','Position',p,'WindowKeyPressFcn',@obj.keyPress); %,'KeyPressFcn',@obj.keyPress
            
            % Make GUI controls
            
            % background color
            set( obj.handles.fig, 'color', 'w');
            bgc = get(obj.handles.fig,'color');
            
            % buttons
            obj.handles.previousButton = uicontrol(obj.handles.fig,...
                'units','normalized','style','pushbutton',...
                'string','Back','fontsize',10,'callback',@obj.backFcn,...
                'position',[0.91,0.59,0.08,0.05]);
            obj.handles.nextButton = uicontrol(obj.handles.fig,...
                'units','normalized','style','pushbutton',...
                'string','Forward','fontsize',10,'callback',@obj.nextFcn,...
                'position',[0.91,0.52,0.08,0.05]);
%            obj.handles.zoomButton = uicontrol(obj.handles.fig,...
%                'units','normalized','style','pushbutton',...
%                'string','Zoom','fontsize',10,'callback',@obj.zoomFcn,...
%                'position',[0.91,0.42,0.08,0.05]);
            obj.handles.saveButton = uicontrol(obj.handles.fig,...
                'units','normalized','style','pushbutton',...
                'string','Save','fontsize',10,'callback',@obj.confirmSaveFcn,...
                'position',[0.91,0.32,0.08,0.05]);
            obj.handles.loadButton = uicontrol(obj.handles.fig,...
                'units','normalized','style','pushbutton',...
                'string','Load','fontsize',10,'callback',@obj.loadFcn,...
                'position',[0.91,0.25,0.08,0.05]);
            obj.handles.closeButton = uicontrol(obj.handles.fig,...
                'units','normalized','style','pushbutton',...
                'string','Close','fontsize',10,'callback',@obj.closeFcn,...
                'position',[0.91,0.18,0.08,0.05]);
            
            % text
            obj.handles.status = uicontrol(obj.handles.fig,...
                'units','normalized','style','text',...
                'string',sprintf('%d/%d', obj.idx, obj.numWaveforms),'fontsize',18,'fontweight','bold',...
                'backgroundcolor',bgc,'Enable','off',...
                'horizontalalign','right',...
                'position',[0.90,0.09,0.09,0.05]);
            
            % axis
            obj.handles.ax = axes('position',[0.05 0.1 0.85 0.85],...
                'parent',obj.handles.fig );
            set(obj.handles.ax,'visible','off')
            

            % radio buttons
            obj.handles.r(1) = uicontrol(obj.handles.fig,'Style','radiobutton',...
                'backgroundcolor',bgc*0.75,'units','normalized',...
                'String','SN',...
                'Position',[0.91 0.71 0.08 0.05],...
                'callback',@obj.snBtnFcn,...
                'HandleVisibility','on');
            
            obj.handles.r(2) = uicontrol(obj.handles.fig,'Style','radiobutton',...
                'backgroundcolor',bgc*0.75,'units','normalized',...
                'String','SNIC',...
                'Position',[0.91 0.76 0.08 0.05],...
                'callback',@obj.snicBtnFcn,...
                'HandleVisibility','on');
            
            obj.handles.r(4) = uicontrol(obj.handles.fig,'Style','radiobutton',...
                'backgroundcolor',bgc*0.75,'units','normalized',...
                'String','SubH',...
                'Position',[0.91 0.81 0.08 0.05],...
                'callback',@obj.subhBtnFcn,...
                'HandleVisibility','on');
            
            obj.handles.r(3) = uicontrol(obj.handles.fig,'Style','radiobutton',...
                'backgroundcolor',bgc*0.75,'units','normalized',...
                'String','SupH',...
                'Position',[0.91 0.86 0.08 0.05],...
                'callback',@obj.suphBtnFcn,...
                'HandleVisibility','on');
            
            

            % draw the first one
            redraw(obj);

            % force save now to make sure directory is writable
            ask2save(obj);
        end
        
        %%%% CALLBACKS %%%%
        function snBtnFcn(obj,~,~,~)
            set( obj.handles.r(2:4), 'value', 0); 
            obj.label(obj.order(obj.idx)) = 1;
            nextFcn(obj);
        end
        
        function snicBtnFcn(obj,~,~,~)
            set( obj.handles.r([1,3,4]), 'value', 0); 
            obj.label(obj.order(obj.idx)) = 2;
            nextFcn(obj);
        end
        
        function suphBtnFcn(obj,~,~,~)
            set( obj.handles.r(1:3), 'value', 0); 
            obj.label(obj.order(obj.idx)) = 3;
            nextFcn(obj);
        end
        
        function subhBtnFcn(obj,~,~,~)
            set( obj.handles.r([1,2,4]), 'value', 0); 
            obj.label(obj.order(obj.idx)) = 4;
            nextFcn(obj);
        end     
        
        function nextFcn(obj,~,~,~)
            if( obj.idx < obj.numWaveforms )
                obj.idx = obj.idx + 1;
                redraw(obj);
            end
        end

        function backFcn(obj,~,~,~)
            if( obj.idx > 1 )
                obj.idx = obj.idx - 1;
                redraw(obj);
            end
        end

        function redraw(obj)
            pause(0.1);

            % redraw the plot
            trueIdx = obj.order(obj.idx);
            timeVec = (1:length(obj.waveforms{trueIdx}))/obj.fs(trueIdx);
            dVec = obj.waveforms{trueIdx};
            dVec = dVec - mean(dVec);
            
            % raw data
            plot( timeVec, dVec, 'parent', obj.handles.ax );
            hold on
            
            shift = max(dVec)*2;
            % raw seizure 
            seizureTimeI = timeVec > obj.times(trueIdx,1) & timeVec < obj.times(trueIdx,2);
            plot(timeVec(seizureTimeI), dVec(seizureTimeI), 'parent', obj.handles.ax);
            
            % filtered data
            hpFilt = designfilt('highpassiir', 'FilterOrder', 8,...
                'PassBandFrequency',1', 'PassbandRipple', 0.2,...
                'SampleRate', obj.fs(trueIdx));
            filtdata = filtfilt(hpFilt,dVec) + shift;
            
            if min(filtdata) < max(dVec)
                shiftPlus = max(dVec)-min(filtdata);
                filtdata = filtdata+shiftPlus;
            end
            plot( timeVec, filtdata, 'parent', obj.handles.ax );
            
            % filtered seizure
            seizureTimeI = timeVec > obj.times(trueIdx,1) & timeVec < obj.times(trueIdx,2);
            plot(timeVec(seizureTimeI), filtdata(seizureTimeI), 'parent', obj.handles.ax);
            hold off   
            
            % fix the string
            set(obj.handles.status,'string',sprintf('%d/%d', obj.idx, obj.numWaveforms));

            % reset the radio buttons
            set( obj.handles.r, 'value', 0);
            if( obj.label(obj.order(obj.idx)) > 0 )
                set( obj.handles.r(obj.label(obj.order(obj.idx))), 'value', 1);
            end

            ask2save(obj);
        end

        function ask2save(obj)
           if( toc(obj.lastAskedTic) > obj.saveFreq )
              obj.handles.dialog = dialog('Position',[300 300 250 150],'Name','Confirm Save',...
                         'KeyPressFcn',@obj.keyPressYN);
              
              txt = uicontrol('Parent',obj.handles.dialog,...
                         'Style','text',...
                         'Position',[20 80 210 40],...
                         'horizontalalign','left',...
                         'String','Would you like to save now? WARNING: Pressing "Yes" will overwrite previous data under this name.');
              
              obj.handles.fcn = @obj.safeSaveFcn;
              yesBtn = uicontrol('Parent',obj.handles.dialog,...
                         'Position',[70 20 50 25],...
                         'String','Yes',...
                         'Callback',@obj.safeSaveFcn);
              noBtn = uicontrol('Parent',obj.handles.dialog,...
                         'Position',[135 20 50 25],...
                         'String','No',...
                         'Callback','delete(gcf)');

              waitfor(obj.handles.dialog);
              obj.handles.dialog = [];

              % reset time
              obj.lastAskedTic = tic;
           end
        end
   
        function confirmSaveFcn(obj,h,~,~)
           obj.handles.dialog = dialog('Position',[300 300 250 150],'Name','Confirm Save',...
                         'KeyPressFcn',@obj.keyPressYN);
           
           if( nargin > 1 && ischar(h) )
              str = h;
           else
              str = 'Saving will overwrite previously saved results.  Do you really want to save?';
           end

           txt = uicontrol('Parent',obj.handles.dialog,...
                      'Style','text',...
                      'Position',[20 80 210 60],...
                      'horizontalalign','left',...
                      'String',str);
           
           obj.handles.fcn = @obj.safeSaveFcn;
           yesBtn = uicontrol('Parent',obj.handles.dialog,...
                      'Position',[70 20 50 25],...
                      'String','Yes',...
                      'Callback',@obj.safeSaveFcn);
           noBtn = uicontrol('Parent',obj.handles.dialog,...
                      'Position',[135 20 50 25],...
                      'String','No',...
                      'Callback','delete(gcf)');

           waitfor(obj.handles.dialog);
           obj.handles.dialog = [];

           % reset time
           obj.lastAskedTic = tic;
        end

        function safeSaveFcn(obj,~,~,~)
           % save
           idx = obj.idx;
           order = obj.order;
           label = obj.label;
           save( ['onsetResults_DC.' obj.reviewerID '.mat'],'idx','label','order');

           % reset time
           obj.lastAskedTic = tic;

           % clear dialog box
           if( ~isempty(obj.handles.dialog) )
              delete(obj.handles.dialog);
              obj.handles.dialog = [];
           end
        end

        function loadFcn(obj,~,~,~)
           obj.handles.dialog = dialog('Position',[300 300 250 150],'Name','Confirm Load',...
                         'KeyPressFcn',@obj.keyPressYN);
           
           txt = uicontrol('Parent',obj.handles.dialog,...
                      'Style','text',...
                      'Position',[20 80 210 40],...
                      'horizontalalign','left',...
                      'String','Loading will over-write current status.  Proceed?');
           
           obj.handles.fcn = @obj.safeLoad;
           yesBtn = uicontrol('Parent',obj.handles.dialog,...
                      'Position',[70 20 50 25],...
                      'String','Yes',...
                      'Callback',@obj.safeLoad);
           noBtn = uicontrol('Parent',obj.handles.dialog,...
                      'Position',[135 20 50 25],...
                      'String','No',...
                      'Callback','delete(gcf)');

           waitfor(obj.handles.dialog);
           obj.handles.dialog = [];
        end

        function safeLoad(obj,h,~,~)
           % load
            f = load( ['onsetResults.' obj.reviewerID '.mat'],'idx','label','order');
            obj.idx = f.idx;
            obj.order = f.order;
            obj.label = f.label;

           % clear dialog
           if( ~isempty(obj.handles.dialog) )
              delete(obj.handles.dialog);
              obj.handles.dialog = [];
           end

           % reset time
           obj.lastAskedTic = tic;

           % redraw
           redraw(obj);
        end

        function closeFcn(obj,~,~,~)
            % confirm if really want to exit
           obj.handles.dialog = dialog('Position',[300 300 250 150],'Name','Confirm Exit',...
                         'KeyPressFcn',@obj.keyPressYN);
           
           txt = uicontrol('Parent',obj.handles.dialog,...
                      'Style','text',...
                      'Position',[20 80 210 40],...
                      'horizontalalign','left',...
                      'String','Do you really want to exit?');
           
           obj.handles.fcn = @obj.reallyClose;
           yesBtn = uicontrol('Parent',obj.handles.dialog,...
                      'Position',[70 20 50 25],...
                      'String','Yes',...
                      'Callback',@obj.reallyClose);
           noBtn = uicontrol('Parent',obj.handles.dialog,...
                      'Position',[135 20 50 25],...
                      'String','No',...
                      'Callback','delete(gcf)');
        end

        function reallyClose(obj,~,~,~)
            % save handle to close later
            temp = obj.handles.dialog;

            % force save
            confirmSaveFcn(obj,'You are about to exit.  Do you want to save first?');

            % close
            if( ~isempty(obj.handles.dialog) )
               delete obj.handles.dialog
               obj.handles.dialog = [];
            end
            if( ~isempty(temp) )
               close(temp);
            end
            close(obj.handles.fig);

            toc(obj.startTic);
        end

        function keyPress(obj,~,e)
           switch e.Key
              case '1'
                 pause(0.1);
                 snBtnFcn(obj);
              case '2'
                 pause(0.1);
                 snicBtnFcn(obj);
              case '3'
                 pause(0.1);
                 subhBtnFcn(obj);
              case '4'
                 pause(0.1);
                 suphBtnFcn(obj)   
%              case 'z'
%                 zoomFcn(obj);
              case 's'
                 confirmSaveFcn(obj);
              case 'l'
                 loadFcn(obj);
              case {'c','escape'}
                 closeFcn(obj);
              case { 'f', 'rightarrow', 'pagedown' }
                 nextFcn(obj);
              case { 'b', 'leftarrow', 'pageup' }
                 backFcn(obj);
           end
        end

        function keyPressYN(obj,~,e)
           switch e.Key
              case 'n'
                 delete(obj.handles.dialog);
                 obj.handles.dialog = [];
              case 'y'
                 obj.handles.fcn(obj);
           end
        end

        function zoomFcn(obj,~,~,~)
            A = inputdlg( {'X min','X max','Y min','Y max'}, 'Zoom', 1, arrayfun( @(x) sprintf('%.3f', x), axis(), 'UniformOutput', false) )
            a = axis();
            for i=1:4
               if( ~isempty(A(i)) )
                  a(i) = str2num(A{i});
               end
            end
            axis(a);
        end

    end
            
end