setlocal
set errorlevel=dummy
set errorlevel=
echo Generating G:/Common files/Apps/timeflow/windows/flutter/ephemeral/flutter_windows.dll, G:/Common files/Apps/timeflow/windows/flutter/ephemeral/flutter_export.h, G:/Common files/Apps/timeflow/windows/flutter/ephemeral/flutter_windows.h, G:/Common files/Apps/timeflow/windows/flutter/ephemeral/flutter_messenger.h, G:/Common files/Apps/timeflow/windows/flutter/ephemeral/flutter_plugin_registrar.h, G:/Common files/Apps/timeflow/windows/flutter/ephemeral/flutter_texture_registrar.h, G:/Common files/Apps/timeflow/windows/flutter/ephemeral/cpp_client_wrapper/core_implementations.cc, G:/Common files/Apps/timeflow/windows/flutter/ephemeral/cpp_client_wrapper/standard_codec.cc, G:/Common files/Apps/timeflow/windows/flutter/ephemeral/cpp_client_wrapper/plugin_registrar.cc, G:/Common files/Apps/timeflow/windows/flutter/ephemeral/cpp_client_wrapper/flutter_engine.cc, G:/Common files/Apps/timeflow/windows/flutter/ephemeral/cpp_client_wrapper/flutter_view_controller.cc, _phony_
setlocal
"C:\Program Files\Microsoft Visual Studio\18\Community\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe" -E env FLUTTER_ROOT=G:\Desktop\Projects\hello_world_app\flutter_windows_3.44.6-stable\flutter "PROJECT_DIR=G:\Common files\Apps\timeflow" FLUTTER_ROOT=G:\Desktop\Projects\hello_world_app\flutter_windows_3.44.6-stable\flutter "FLUTTER_EPHEMERAL_DIR=G:\Common files\Apps\timeflow\windows\flutter\ephemeral" "PROJECT_DIR=G:\Common files\Apps\timeflow" "FLUTTER_TARGET=G:\Common files\Apps\timeflow\lib\main.dart" DART_DEFINES=RkxVVFRFUl9WRVJTSU9OPTMuNDQuNg==,RkxVVFRFUl9DSEFOTkVMPXN0YWJsZQ==,RkxVVFRFUl9HSVRfVVJMPWh0dHBzOi8vZ2l0aHViLmNvbS9mbHV0dGVyL2ZsdXR0ZXIuZ2l0,RkxVVFRFUl9GUkFNRVdPUktfUkVWSVNJT049ZWU4MGYwOGJiZg==,RkxVVFRFUl9FTkdJTkVfUkVWSVNJT049ODM2NzVlZDI3Ng==,RkxVVFRFUl9EQVJUX1ZFUlNJT049My4xMi4y DART_OBFUSCATION=false TRACK_WIDGET_CREATION=true TREE_SHAKE_ICONS=false "PACKAGE_CONFIG=G:\Common files\Apps\timeflow\.dart_tool\package_config.json" G:/Desktop/Projects/hello_world_app/flutter_windows_3.44.6-stable/flutter/packages/flutter_tools/bin/tool_backend.bat windows-x64 Debug
if %errorlevel% neq 0 goto :cmEnd
:cmEnd
endlocal & call :cmErrorLevel %errorlevel% & goto :cmDone
:cmErrorLevel
exit /b %1
:cmDone
if %errorlevel% neq 0 goto :VCEnd
echo Building Custom Rule G:/Common files/Apps/timeflow/windows/flutter/CMakeLists.txt
setlocal
"C:\Program Files\Microsoft Visual Studio\18\Community\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe" "-SG:/Common files/Apps/timeflow/windows" "-BG:/Common files/Apps/timeflow/build/windows/x64" --check-stamp-file "G:/Common files/Apps/timeflow/build/windows/x64/flutter/CMakeFiles/generate.stamp"
if %errorlevel% neq 0 goto :cmEnd
:cmEnd
endlocal & call :cmErrorLevel %errorlevel% & goto :cmDone
:cmErrorLevel
exit /b %1
:cmDone
if %errorlevel% neq 0 goto :VCEnd
setlocal
:cmEnd
endlocal & call :cmErrorLevel %errorlevel% & goto :cmDone
:cmErrorLevel
exit /b %1
:cmDone
if %errorlevel% neq 0 goto :VCEnd

:VCEnd
exit %errorlevel%
