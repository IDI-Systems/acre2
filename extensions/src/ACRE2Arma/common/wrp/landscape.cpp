#include "landscape.hpp"
#include <cmath>
#include <exception>

acre::wrp::landscape::landscape(const std::string &path_) {
    std::ifstream stream(path_, std::ifstream::binary);
    _process(stream);
    stream.close();
}

acre::wrp::landscape::landscape(std::istream &stream_) {
    _process(stream_);
}

acre::wrp::LandscapeResult acre::wrp::landscape::parse(const std::string &path_) {
    std::ifstream stream(path_, std::ifstream::binary);
    _process(stream);
    stream.close();

    return failure;
}

acre::wrp::LandscapeResult acre::wrp::landscape::parse(std::istream &stream_) {
    _process(stream_);

    return failure;
}

acre::wrp::landscape::~landscape() {
}

bool acre::wrp::landscape::_read_binary_tree_block(std::istream &stream_, const uint32_t bit_length, const uint32_t block_size, const uint32_t cell_size, const uint32_t block_offset_x, const uint32_t block_offset_y, const uint32_t depth)
{
    // Each level splits a block into 4x4, so valid grids are only a few levels deep
    constexpr uint32_t max_depth = 16u;
    if (depth > max_depth) {
        throw std::runtime_error("Grid block nested too deeply");
    }

    uint32_t blockSize = 1;
    if (block_size != 0) {
        blockSize = static_cast<uint32_t>(ceil((log10(block_size) / log10(2.0)) / 2.0));
        blockSize = static_cast<uint32_t>(pow(2, 2.0 * blockSize));
    }

    const uint32_t current_block_size = blockSize / 4u;//256..64..16..1

    uint16_t packet_flag = 0;
    acre::read_value(stream_, packet_flag);

    for (int32_t bit_count = 0; bit_count < 16; bit_count++, packet_flag >>= 1) {
        const uint32_t current_block_offset_x = block_offset_x + (bit_count % 4) * blockSize*bit_length;// 0,1,2,3
        const uint32_t current_block_offset_y = block_offset_y + ((bit_count / 4) * blockSize); // 0,1,2,3

        if (packet_flag & 1) {
            if (!_read_binary_tree_block(stream_, bit_length, current_block_size, cell_size, current_block_offset_x, current_block_offset_y, depth + 1u)) {
                return false;
            }
        } else {
            uint16_t A = 0, B = 0;
            acre::read_exact(stream_, &A, bit_length);
            acre::read_exact(stream_, &B, bit_length);
            if (!A && !B) {
                continue; // filler
            }

            if ((current_block_offset_x >= cell_size) || (current_block_offset_y >= cell_size)) {
                return false;
            }

            for (uint32_t iy = 0u; iy < current_block_offset_y; iy++) {
                for (uint32_t ix = 0u; ix < current_block_size; ix++)
                {
                    const int32_t OffsetAB = ((current_block_offset_y + iy)*cell_size) + current_block_offset_x + ix;
                    //_Grid[OffsetAB] = A; _Grid[OffsetAB + ThisBlockSize.x] = B;
                }
            }
        }
    }
    return true;
}

void acre::wrp::landscape::_read_header(std::istream &stream_) {
    acre::read_exact(stream_, filetype, 4);
    filetype[4] = 0x00;

    const bool is_8wvr = strcmp(filetype, "8WVR") == 0;
    if (!is_8wvr) { // OPRW/ACRE
        acre::read_value(stream_, version);
        if (version > 24) {
            acre::read_value(stream_, some_bit);
        }
    }

    acre::read_value(stream_, layer_size_x);
    acre::read_value(stream_, layer_size_y);
    acre::read_value(stream_, map_size_x);
    acre::read_value(stream_, map_size_y);
    acre::read_value(stream_, cell_size);

    // Everything below is sized by these, with this limit none of the products can overflow
    if (map_size_x == 0u || map_size_y == 0u || map_size_x > max_grid_size || map_size_y > max_grid_size
        || layer_size_x > max_grid_size || layer_size_y > max_grid_size) {
        throw std::runtime_error("Invalid grid dimensions");
    }

    map_grid_size = is_8wvr ? cell_size : (cell_size * layer_size_x / map_size_x);
    if (!std::isfinite(map_grid_size) || map_grid_size <= 0.0f) {
        throw std::runtime_error("Invalid cell size");
    }
}

void acre::wrp::landscape::_use_flat_terrain() {
    // Insert 1 peak in the middle.
    peaks.clear();
    peaks.push_back(vector3<float32_t>((map_size_x * map_grid_size)/2.0f, (map_size_y * map_grid_size)/2.0f, 0.0f));

    // Fill elevation grid with 0 data.
    elevations.data.assign(static_cast<size_t>(map_size_x) * map_size_y, 0.0f);
    failure = LandscapeResult::Recovered;
}

bool acre::wrp::landscape::_process(std::istream &stream_) {
    failure = LandscapeResult::Failure;
    try {
        _read_header(stream_);
    } catch (const std::exception &e) {
        // Without a usable header there is nothing to recover
        LOG(ERROR) << "WRP header exception: " << e.what();
        return false;
    }
    failure = LandscapeResult::Success;

    if (strcmp(filetype, "8WVR") == 0) {
        try {
            // elevations (Elevations   [TerrainGridSize.y][TerrainGridSize.x];)
            elevations = compressed<float32_t>(stream_, map_size_x * map_size_x, false, false, version);
        } catch (const std::exception &e) {
            LOG(ERROR) << "WRP Parsing exception: " << e.what();
            _use_flat_terrain();
        }

        //Generate peaks.
        return true;
    }

    // Failure is only likely on recompression/reading gridblocks.
    try {
        uint8_t flag = 0; // Determines if the blocks are present.

        /* GridBlock - CellEnv */
        acre::read_value(stream_, flag);
        if (flag == '\x1') {
            _read_binary_tree_block(stream_, sizeof(uint16_t), 16, map_size_x, 0, 0);
        } else {
            // Grid is not present, read the fill bits.
            uint32_t fill_bits = 0;
            acre::read_value(stream_, fill_bits);
        }

        /* GridBlock - CfgEnvSounds */
        acre::read_value(stream_, flag);
        if (flag == '\x1') {
            _read_binary_tree_block(stream_, sizeof(uint16_t), 16, map_size_x, 0, 0);
        } else {
            // Grid is not present, read the fill bits.
            uint32_t fill_bits = 0;
            acre::read_value(stream_, fill_bits);
        }

        uint32_t peak_count = 0;
        acre::read_value(stream_, peak_count);
        if (peak_count > acre::remaining_bytes(stream_) / (3u * sizeof(float32_t))) {
            throw std::runtime_error("Peak count larger than file");
        }

        std::vector<float32_t> peak_floats(static_cast<size_t>(peak_count) * 3u);
        acre::read_exact(stream_, peak_floats.data(), peak_floats.size() * sizeof(float32_t));

        for (size_t i = 0u; i < peak_floats.size(); i += 3u) {
            peaks.push_back(vector3<float32_t>(peak_floats[i], peak_floats[i + 1u], peak_floats[i + 2u]));
        }

        /* GridBlock - RvmatLayerIndex*/
        acre::read_value(stream_, flag);
        if (flag == '\x1') {
            _read_binary_tree_block(stream_, sizeof(int16_t), 16, layer_size_x, 0, 0);
        } else {
            // Grid is not present, read the fill bits.
            uint32_t fill_bits = 0;
            acre::read_value(stream_, fill_bits);
        }

        /* CHEEKY HACK for our dummy Tanoa WRP */
        if (strcmp(filetype, "ACRE") == 0) {
            elevations = compressed<float32_t>(stream_, map_size_x * map_size_x, false, false, version);
        } else {
            //Random clutter
            if (version <= 20) {
                compressed<int16_t> test_demcompress_old = compressed<int16_t>(stream_, layer_size_x*layer_size_y, true, false, version); // int16_t
            } else {
                compressed<uint8_t> test_demcompress1 = compressed<uint8_t>(stream_, map_size_x*map_size_y, true, false, version);
            }
            if (version >= 22) { //CompressedBytes 1
                compressed<uint8_t> test_demcompress2 = compressed<uint8_t>(stream_, map_size_x*map_size_y, true, false, version);
            }

            elevations = compressed<float32_t>(stream_, map_size_x * map_size_y, true, false, version);
        }
    } catch (std::exception& e) {
        LOG(ERROR) << "WRP Parsing exception: " << e.what();
        _use_flat_terrain();
    }
    return true;
}


acre::Result acre::wrp::landscape::generateAcreWrp(std::ofstream &out) {

    /*
     * Following the file format https://community.bistudio.com/wiki/Wrp_File_Format_-_OPRWv17_to_24
     * in order to be compatible with our parser.
     */

    // ===================== Header =====================
    out.write("ACRE", 4);                                // Filetype
    out.write((char *)&version, sizeof(uint32_t));       // Version

    // Some dummy bits
    uint32_t fill_bits = 0u;
    out.write((char *)&fill_bits, sizeof(uint32_t));     // As of version 25

    out.write((char *)&layer_size_x, sizeof(uint32_t));  // Layer  Size
    out.write((char *)&layer_size_y, sizeof(uint32_t));

    out.write((char *)&map_size_x, sizeof(uint32_t));    // Map Size
    out.write((char *)&map_size_y, sizeof(uint32_t));

    out.write((char *)&cell_size, sizeof(uint32_t));     // Layer Cell Size

    // ===================== Grid Block Cell Environment =====================
    uint8_t not_present = 0;
    out.write((char *)&not_present, sizeof(uint8_t));    // In order to spare size, we do not fill anything
    out.write((char *)&fill_bits, sizeof(uint32_t));

    // ===================== Grid Block CfgEnvSounds =====================
    out.write((char *)&not_present, sizeof(uint8_t));    // In order to spare size, we do not fill anything
    out.write((char *)&fill_bits, sizeof(uint32_t));

    // ===================== Peaks =====================
    fill_bits = static_cast<uint32_t>(peaks.size());
    out.write((char *)&fill_bits, sizeof(uint32_t));

    for (auto peak : peaks) {
        float32_t value = peak.x();
        out.write((char *)&value, sizeof(float32_t));
        value = peak.y();
        out.write((char *)&value, sizeof(float32_t));
        value = peak.z();
        out.write((char *)&value, sizeof(float32_t));
    }

    // ===================== Grid Block Rvmat Layer Index =====================
    out.write((char *)&not_present, sizeof(uint8_t));    // In order to spare size, we do not fill anything
    out.write((char *)&fill_bits, sizeof(uint32_t));

    // ===================== And now the ACRE hack: elevations =====================
    for (uint32_t elevIdx = 0u; elevIdx < (map_size_x * map_size_y); elevIdx++) {
        out.write((char *) &elevations[elevIdx], sizeof(float32_t));
    }

    return acre::Result::ok;
}
