function data = read_smell_data(path,flag)
%% flag为可选，如填写1，为强制重新将txt转mat，并删除原有mat；
%% 读取指定路径下的文件
%% 如果路径下有同名的mat文件，读取mat文件并返回数据
%% 如果路径下没有同名mat，读取txt文件并保存成mat，返回数据

%% (暂未实现)填写2，重新将txt转mat，如已有mat，新的mat增加后缀-1（可延续）


% 拆解path为路径、文件名、扩展名
[pathstr, name, ext] = fileparts(path);

%判断是否为txt
ext = lower(ext);
if ~strcmp(ext,'.txt')
    error('数据文件名要求为.txt');
end
    
if nargin==1
    if exist([pathstr,'\',name,'.mat'],'file')
        %读取数据并返回
        load([pathstr,'\',name,'.mat']);
        return;
    else
        % 读取数据
        txt_data = importdata(path);
        if isstruct(txt_data)
            data = txt_data.data;
            % 存成mat
            save([pathstr,'\',name,'.mat'],'data');
            %返回数据
            clear txt_data
            return
        else
            data = txt_data;
            save([pathstr,'\',name,'.mat'],'data');
            %返回数据
            clear txt_data
            return            
        end
    end
elseif nargin==2
    if flag == 1
        %强制重新将txt转mat，并删除原有mat
        if exist([pathstr,'\',name,'.mat'],'file')
            delete([pathstr,'\',name,'.mat']);
        end

        % 读取数据
        txt_data = importdata(path);
        if isstruct(txt_data)
            data = txt_data.data;
            % 存成mat
            save([pathstr,'\',name,'.mat'],'data');
            %返回数据
            clear txt_data
            disp([pathstr,'\',name,'.mat']);
            return
        else
            data = txt_data;
            save([pathstr,'\',name,'.mat'],'data');
            %返回数据
            clear txt_data
            disp([pathstr,'\',name,'.mat']);
            return
        end
    end    
end
