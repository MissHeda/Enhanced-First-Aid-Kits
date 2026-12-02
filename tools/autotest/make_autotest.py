"""Builds the throwaway @efak_autotest mod: a VR mission (one medic) that runs test_acme.sqf on start.
Not part of EFAK. Start Arma with run.ps1, which calls this first."""
import hashlib
import os
import struct
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "@efak_autotest")

CONFIG = """class CfgPatches {
    class efak_autotest {
        units[] = {};
        weapons[] = {};
        requiredVersion = 2;
        requiredAddons[] = {"cba_xeh", "efak_core"};
    };
};
class CfgMissions {
    class Missions {
        class EFAKTest {
            directory = "efak_autotest\\missions\\EFAKTest.VR";
        };
    };
};
class Extended_DisplayLoad_EventHandlers {
    class RscDisplayMain {
        efak_autotest = "diag_log format ['EFAK-AUTO vanilla missions: %1', ('true' configClasses (configFile >> 'CfgMissions' >> 'Missions')) select [0, 6] apply {[configName _x, getText (_x >> 'directory')]}]; diag_log format ['EFAK-AUTO main menu: cfg=%1 sqm=%2 done=%3', isClass (configFile >> 'CfgMissions' >> 'Missions' >> 'EFAKTest'), fileExists '\\efak_autotest\\missions\\EFAKTest.VR\\mission.sqm', !isNil {uiNamespace getVariable 'efak_autotest_started'}]; if (isNil {uiNamespace getVariable 'efak_autotest_started'}) then {uiNamespace setVariable ['efak_autotest_started', true]; [] spawn {uiSleep 3; diag_log 'EFAK-AUTO playMission'; playMission ['', '\\efak_autotest\\missions\\EFAKTest.VR']; }};";
    };
};
class Extended_PostInit_EventHandlers {
    class efak_autotest {
        init = "if (hasInterface && {missionName == 'EFAKTest'}) then {diag_log 'EFAK-TEST mission started'; execVM '\\efak_autotest\\test.sqf'};";
    };
};
"""

SQM = r"""version=54;
class EditorData
{
	moveGridStep=1;
	angleGridStep=0.2617994;
	scaleGridStep=1;
	autoGroupingDist=10;
	toggles=1;
	class ItemIDProvider
	{
		nextID=2;
	};
	class Camera
	{
		pos[]={4000,8.5,3992};
		dir[]={0,-0.4,0.9};
		up[]={0,0.9,0.4};
		aside[]={1,0,0};
	};
};
binarizationWanted=0;
sourceName="EFAKTest";
addons[]=
{
	"A3_Characters_F"
};
class AddonsMetaData
{
	class List
	{
		items=1;
		class Item0
		{
			className="A3_Characters_F";
			name="Arma 3 Alpha - Characters and Clothing";
			author="Bohemia Interactive";
			url="https://www.arma3.com";
		};
	};
};
randomSeed=4711;
class ScenarioData
{
	author="EFAK autotest";
};
class Mission
{
	class Intel
	{
		timeOfChanges=1800.0002;
		startWeather=0;
		startWind=0.1;
		startWaves=0.1;
		forecastWeather=0;
		forecastWind=0.1;
		forecastWaves=0.1;
		forecastLightnings=0.1;
		year=2035;
		month=6;
		day=24;
		hour=12;
		minute=0;
		startFogDecay=0.014;
		forecastFogDecay=0.014;
	};
	class Entities
	{
		items=1;
		class Item0
		{
			dataType="Group";
			side="West";
			class Entities
			{
				items=1;
				class Item0
				{
					dataType="Object";
					class PositionInfo
					{
						position[]={4000,5.0014391,4000};
					};
					side="West";
					flags=7;
					class Attributes
					{
						isPlayer=1;
					};
					id=1;
					type="B_medic_F";
				};
			};
			class Attributes
			{
			};
			id=0;
		};
	};
};
"""

DESCRIPTION = """briefing = 0;
debriefing = 0;
onLoadMission = "EFAK autotest";
"""


def build(files, prefix):
    head = b"\0" + struct.pack("<5I", 0x56657273, 0, 0, 0, 0)
    head += b"prefix\0" + prefix.encode() + b"\0\0"
    data = b""
    for name, body in files.items():
        raw = body.encode()
        head += name.encode() + b"\0" + struct.pack("<5I", 0, len(raw), 0, 0, len(raw))
        data += raw
    head += b"\0" + struct.pack("<5I", 0, 0, 0, 0, 0)
    blob = head + data
    return blob + b"\0" + hashlib.sha1(blob).digest()


test = open(os.path.join(HERE, "test_acme.sqf"), encoding="utf-8").read()
# In the mission the script runs by itself: wait for the game, quit marker at the end.
test = "waitUntil {time > 3 && {!isNull player}};\nsleep 5;\n" + test

files = {
    "config.cpp": CONFIG,
    "test.sqf": test,
    "missions\\EFAKTest.VR\\mission.sqm": SQM,
    "missions\\EFAKTest.VR\\description.ext": DESCRIPTION,
}
addons = os.path.join(OUT, "addons")
os.makedirs(addons, exist_ok=True)
with open(os.path.join(addons, "efak_autotest.pbo"), "wb") as f:
    f.write(build(files, "efak_autotest"))
print(os.path.join(addons, "efak_autotest.pbo"))
