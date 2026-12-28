#include "antenna.hpp"
#include "checked_read.hpp"

#include <algorithm>
#include <glm/geometric.hpp>
#include <glm/gtx/intersect.hpp>
#include <glm/gtx/normal.hpp>

acre::signal::antenna::antenna(std::istream & stream_, const AntennaPolarization polarization_, const float32_t internalLoss_dBm_ )
: _polarization(polarization_), _internalLos_dBm(internalLoss_dBm_), _gain_map(nullptr) {
    acre::read_value(stream_, _min_frequency);
    acre::read_value(stream_, _max_frequency);
    acre::read_value(stream_, _frequency_step);

    acre::read_value(stream_, _total_entries);
    acre::read_value(stream_, _width);
    acre::read_value(stream_, _height);

    acre::read_value(stream_, _elevation_step);
    acre::read_value(stream_, _direction_step);

    // Written so that NaN is rejected as well
    if (!(_frequency_step > 0.0f && _elevation_step > 0.0f && _direction_step > 0.0f)) {
        throw std::runtime_error("Invalid antenna steps");
    }

    // Checked one by one, so that the product cannot overflow
    const uint64_t max_entries = acre::remaining_bytes(stream_) / sizeof(antenna_gain_entry);
    if (_width == 0u || _height == 0u || _total_entries == 0u
        || _width > max_entries || _height > (max_entries / _width)
        || _total_entries > (max_entries / (static_cast<uint64_t>(_width) * _height))) {
        throw std::runtime_error("Invalid antenna dimensions");
    }
    const size_t map_size = static_cast<size_t>(_width) * _height * _total_entries;

    std::unique_ptr<antenna_gain_entry[]> gain_map(new antenna_gain_entry[map_size]);
    acre::read_exact(stream_, gain_map.get(), sizeof(antenna_gain_entry) * map_size);
    _gain_map = gain_map.release();
}

float32_t acre::signal::antenna::gain(const glm::vec3 dir_antenna_, const glm::vec3 dir_signal_, const float32_t f_)
{
    if ((f_ < _min_frequency) || ((f_ + _frequency_step) > _max_frequency)){
        return -1000.0f;
    }
    if (glm::length(dir_signal_) <= 0.0f) {
        return 0.0f; // cannot get direction if antennas have same position
    }

    const glm::vec3 dir_antenna_v = glm::normalize(dir_antenna_);
    const float32_t elev_antenna = asinf(dir_antenna_v.z)*57.2957795f;
    const float32_t dir_antenna = atan2f(dir_antenna_v.x, dir_antenna_v.y)*57.2957795f;

    const glm::vec3 dir_signal_v = glm::normalize(dir_signal_);
    const float32_t elev_signal = asinf(dir_signal_v.z)*57.2957795f;
    const float32_t dir_signal = atan2f(dir_signal_v.x, dir_signal_v.y)*57.2957795f;

    float32_t dir = fmodf(dir_antenna + dir_signal, 360.0f);
    float32_t elev = elev_antenna + elev_signal;

    if (elev > 90.0f || elev < -90.0f) {
        dir = fmodf(dir + 180.0f, 360.0f);
        if (elev < -90.0f) {
            elev = -90.0f + (std::fabs(elev) - 90.0f);
        }
        else {
            elev = 90.0f - (elev - 90.0f);
        }
    }

    if (dir < 0.0f) {
        dir = dir + 360.0f;
    }

    elev = 90.0f - std::fabs(elev);

    const float32_t lower_freq_gain = _get_gain(f_, dir, elev);
    const float32_t upper_freq_gain = _get_gain(f_ + _frequency_step, dir, elev);

    const float32_t lower_freq = f_ - fmodf(f_, _frequency_step);
    const float32_t upper_freq = lower_freq + _frequency_step;

    const float32_t total_gain = _interp(f_, lower_freq, upper_freq, lower_freq_gain, upper_freq_gain);

    return total_gain;
}

acre::signal::AntennaPolarization acre::signal::antenna::getPolarization() {
    return this->_polarization;
}

void acre::signal::antenna::setPolarization(const AntennaPolarization polarization_) {
    this->_polarization = polarization_;
}

float32_t acre::signal::antenna::getInternalLoss_dBm() {
    return this->_internalLos_dBm;
}
void acre::signal::antenna::setInternalLoss_dBm(const float32_t internalLos_dBm_) {
    this->_internalLos_dBm = internalLos_dBm_;
}

float32_t acre::signal::antenna::_get_gain(const float32_t f_, const float32_t dir_, const float32_t elev_)
{
    uint32_t f_index = (uint32_t)std::floor((f_ - _min_frequency)/_frequency_step);
    if (f_index > _total_entries - 1u){
        f_index = _total_entries - 1u;
    }
    const uint32_t dir_index_min = std::min((uint32_t)std::floor(dir_ / _direction_step), _height - 1u);
    uint32_t dir_index_max = (uint32_t)std::floor((dir_ + _direction_step) / _direction_step);

    if (dir_index_max > _height - 1u) {
        dir_index_max = 0u;
    }

    const uint32_t elev_index_min = std::min((uint32_t)std::floor(elev_ / _elevation_step), _width - 1u);
    uint32_t elev_index_max = (uint32_t)std::floor((elev_ + _elevation_step) / _elevation_step);
    if (elev_index_max > _width - 1u) {
        elev_index_max = _width - 1u;
    }

    const float32_t gain_d_min_e_min = _gain_map[f_index * (_width * _height) + (dir_index_min * _width) + elev_index_min].v;
    const float32_t gain_d_min_e_max = _gain_map[f_index * (_width * _height) + (dir_index_min * _width) + elev_index_max].v;

    const float32_t gain_d_max_e_min = _gain_map[f_index * (_width * _height) + (dir_index_max * _width) + elev_index_min].v;
    const float32_t gain_d_max_e_max = _gain_map[f_index * (_width * _height) + (dir_index_max * _width) + elev_index_max].v;

    const float32_t dir_min = dir_ - fmodf(dir_, _direction_step);
    const float32_t dir_max = dir_min + _direction_step;

    const float32_t elev_min = elev_ - fmodf(elev_, _elevation_step);
    const float32_t elev_max = elev_min + _elevation_step;

    const float32_t elev_lower_gain = _interp(dir_, dir_min, dir_max, gain_d_min_e_min, gain_d_max_e_min);
    const float32_t elev_upper_gain = _interp(dir_, dir_min, dir_max, gain_d_min_e_max, gain_d_max_e_max);

    const float32_t total_gain = _interp(elev_, elev_min, elev_max, elev_lower_gain, elev_upper_gain);

    return total_gain;
}

float32_t acre::signal::antenna::_interp(const float32_t g_, const float32_t g1_, const float32_t g2_, const float32_t d1_, const float32_t d2_) {
    return d1_ + (std::max((g_ - g1_), 0.00001f) / std::max((g2_ - g1_), 0.00001f))*(d2_ - d1_);
}
