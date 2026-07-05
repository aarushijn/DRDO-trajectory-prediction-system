function makeProjectZip(projectRoot, zipFile)
%MAKEPROJECTZIP Create a zip containing only MATLAB project scripts/docs.

if isfile(zipFile)
    delete(zipFile);
end

scriptFiles = dir(fullfile(projectRoot, "*.m"));
files = {fullfile(projectRoot, "README_ref3_project.md")};

for k = 1:numel(scriptFiles)
    files{end+1, 1} = fullfile(scriptFiles(k).folder, scriptFiles(k).name); %#ok<AGROW>
end

zip(zipFile, files, projectRoot);
end
