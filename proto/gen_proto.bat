@echo off
cd /d "%~dp0.."

set backups=lib\modules\more\data_and_storage\providers\proto
for %%f in (proto\*.proto) do protoc --experimental_allow_proto3_optional --proto_path=proto --dart_out=%backups% %%f
protoc --proto_path=proto/mihon --dart_out=lib/models/proto proto/mihon/mihon_extension_store.proto

rem Only the messages are used.
for %%d in (%backups% lib\models\proto) do del /q %%d\*.pbenum.dart %%d\*.pbjson.dart %%d\*.pbserver.dart 2>nul
