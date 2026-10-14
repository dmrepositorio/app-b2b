import json
import sys
import os
import re
from enum import Enum

class Config(Enum):
    DEVELOPMENT = "development"
    STAGING = "staging"
    PRODUCTION = "production"
    
class Type(Enum):
    APK = "apk"
    AAB = "aab"


def config_to_launch_name(config: Config) -> str:
    if config == Config.DEVELOPMENT:
        return "JS [DEV]"
    elif config == Config.STAGING:
        return "JS [STG]"
    elif config == Config.PRODUCTION:
        return "JS [PROD] Release"
    else:
        raise ValueError(f"Invalid config: {config}")

def type_to_launch_name(type: Type) -> str:
    if type == Type.APK:
        return "apk"
    elif type == Type.AAB:
        return "appbundle"
    else:
        raise ValueError(f"Invalid type: {type}")
    
def clean_launch_args(launch_args: list) -> list:
    filter_args = ["--web-renderer", "html"]
    return [x for x in launch_args if x not in filter_args]

if len(sys.argv) < 2:
    print("Usage: python build_apk.py <config>")
    sys.exit(1)

# Get the config from the command line
config = Config(sys.argv[1])
type = Type(sys.argv[2]) if len(sys.argv) > 2 else Type.APK
version_arg = sys.argv[3] if len(sys.argv) > 3 else None

if not re.match(r"\d+\.\d+\.\d+\+\d+", version_arg):
    print("Invalid version format. Should be in the format 1.0.0+1")
    exit(1)


# Load JSON
with open(".vscode\\launch.json", "r") as file:
    data = json.load(file)

selected_config = [x for x in data["configurations"] if x["name"] == config_to_launch_name(config)]

if len(selected_config) == 0:
    print(f"Could not find launch configuration for {config_to_launch_name(config)}")
    sys.exit(1)

launch_args = clean_launch_args(selected_config[0]["args"])

version = "99.99.99" if version_arg is None else version_arg.split("+")[0]
build_number = 99 if version_arg is None else version_arg.split("+")[1]


print(f"Building {type.name.upper()} for {config_to_launch_name(config)} with version {version}+{build_number}")

launch_args = [f"--build-name={version}", f"--build-number={build_number}"] + launch_args

if type == Type.AAB:
    launch_args.append("--release")
    launch_args.append("--obfuscate")
    launch_args.append("--split-debug-info=/out/android/app.arm64.symbols")

#Update the pubspec.yaml with the new version
# with open("pubspec.yaml", "r") as file:
#     pubspec = file.read()

# pubspec = pubspec.split("\n")
# version_line = [x for x in range(len(pubspec)) if "version" in pubspec[x]][0]
# pubspec[version_line] = f"version: {version}+{build_number}"

# with open("pubspec.yaml", "w") as file:
#     file.write("\n".join(pubspec))

os.system(f"flutter build {type_to_launch_name(type)} {' '.join(launch_args) }")