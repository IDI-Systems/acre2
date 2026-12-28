// Frequency range (MHz) a relay forwards over a radio with the behaviour "all", class name is the radio's base class
// A radio that isn't listed only forwards the frequency it is set to
class GVAR(radios) {
    class ACRE_PRC117F {
        frequencyMin = 30;
        frequencyMax = 512;
    };
    class ACRE_PRC152: ACRE_PRC117F {};
    class ACRE_PRC148: ACRE_PRC117F {};
    class ACRE_PRC77 {
        frequencyMin = 30;
        frequencyMax = 76;
    };
    class ACRE_SEM70 {
        frequencyMin = 30;
        frequencyMax = 80;
    };
};
