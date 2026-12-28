#pragma once

#include <cstddef>
#include <cstdint>
#include <istream>
#include <stdexcept>

namespace acre {
    // Upper bound for a single buffer sized by file contents. Fits a 16384x16384 float32 elevation grid.
    constexpr size_t max_file_buffer_size = static_cast<size_t>(1024u) * 1024u * 1024u;

    // Reads exactly size_ bytes or throws, so values from truncated files are never used uninitialized.
    inline void read_exact(std::istream &stream_, void *const output_, const size_t size_) {
        if (size_ == 0) {
            return;
        }
        if (!stream_.read(static_cast<char *>(output_), static_cast<std::streamsize>(size_))) {
            throw std::runtime_error("Unexpected end of file");
        }
    }

    template<typename T>
    void read_value(std::istream &stream_, T &value_) {
        read_exact(stream_, &value_, sizeof(T));
    }

    // Number of bytes left in a seekable stream, 0 if it cannot be determined.
    inline uint64_t remaining_bytes(std::istream &stream_) {
        const std::streamoff current = stream_.tellg();
        if (current < 0) {
            return 0;
        }
        stream_.seekg(0, std::ios_base::end);
        const std::streamoff end = stream_.tellg();
        stream_.seekg(current, std::ios_base::beg);
        return (end > current) ? static_cast<uint64_t>(end - current) : 0;
    }
}
