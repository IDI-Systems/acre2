#include "AcreSettings.h"
#include "Log.h"
#include <fstream>

// Relative to the working directory, only used if the configuration folder is not usable
static const std::string fallbackPath{"acre2.ini"};

acre::Result CAcreSettings::save(std::string filename) {
    // Write the shit out by hand for now
    std::ofstream iniFile;

    iniFile.open(filename, std::ios::trunc);
    if (!iniFile.is_open()) {
        return acre::Result::error;
    }
    iniFile << "[acre2]\n";
    iniFile << "lastVersion = " << ACRE_VERSION << ";\n";
    iniFile << "globalVolume = " << this->m_GlobalVolume << ";\n";
    iniFile << "premixGlobalVolume = " << this->m_PremixGlobalVolume << ";\n";
    iniFile << "disableRadioNoise = " << (this->m_DisableRadioNoise ? "true" : "false") << ";\n";
    iniFile << "disableUnmuteClients = " << (this->m_DisableUnmuteClients ? "true" : "false") << ";\n";
    iniFile << "disableTS3ChannelSwitch = " << (this->m_DisableTS3ChannelSwitch ? "true" : "false") << ";\n";

    //LOG("Config Save: %f,%f", m_GlobalVolume, m_PremixGlobalVolume);
    iniFile.flush();
    iniFile.close();

    return acre::Result::ok;
}

acre::Result CAcreSettings::load(std::string filename) {
    // Remember path even if file does not exist yet, so later saves end up in the same file
    this->m_Path = filename;

    // Write the shit out by hand for now
    ini_reader config(filename);

    if (config.ParseError() < 0) {
        LOG("Failed to load ACRE ini file. Using defaults...");
        if (this->save(filename) != acre::Result::ok && filename != fallbackPath) {
            LOG("Failed to create ACRE ini file. Using fallback file in the working directory...");
            return this->load(fallbackPath);
        }
        return acre::Result::error;
    } else {
        LOG("Successfully loaded ACRE ini file (any failures above can be ignored).");
    }

    this->m_LastVersion = config.Get("acre2", "lastVersion", ACRE_VERSION);
    this->m_GlobalVolume = (float)config.GetReal("acre2", "globalVolume", 1.0f);
    this->m_PremixGlobalVolume = (float)config.GetReal("acre2", "premixGlobalVolume", 1.0f);
    this->m_DisableRadioNoise = config.GetBoolean("acre2", "disableRadioNoise", false);
    this->m_DisableUnmuteClients = config.GetBoolean("acre2", "disableUnmuteClients", false);
    this->m_DisableTS3ChannelSwitch = config.GetBoolean("acre2", "disableTS3ChannelSwitch", false);

    //LOG("Config Load: %f,%f", m_GlobalVolume, m_PremixGlobalVolume);

    return acre::Result::ok;
}

acre::Result CAcreSettings::save() {
    // Write the shit out by hand for now
    return this->save(this->m_Path);
}
acre::Result CAcreSettings::load() {
    // Write the shit out by hand for now
    return load(this->m_Path);
}

CAcreSettings::CAcreSettings() :
    m_GlobalVolume(1.0f),
    m_PremixGlobalVolume(1.0f),
    m_DisablePosition(false),
    m_DisableMuting(false),
    m_EnableAudioTest(false),
    m_DisableRadioNoise(false),
    m_DisableUnmuteClients(false),
    m_DisableTS3ChannelSwitch(false),
    m_LastVersion(ACRE_VERSION),
    m_Path(fallbackPath)
    {
    // Set defaults!
    // Loaded by the engine once the configuration path is known
    //LOG("Config Singleton Initialized");
}


CAcreSettings::~CAcreSettings() {

}
