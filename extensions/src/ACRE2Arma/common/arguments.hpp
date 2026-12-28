#pragma once

#include "shared.hpp"
#include "vector.hpp"

#include <vector>
#include <string>

namespace acre {
    // Arguments come from scripts, missing ones read as an empty string (0 for numbers).
    inline const std::string & get_argument(const std::vector<std::string> & args_, const size_t index_) {
        static const std::string empty;
        return (index_ < args_.size()) ? args_[index_] : empty;
    }

    class argument_accessor {
    public:
        argument_accessor(const uint32_t index, const std::vector<std::string> & ar) : _index(index), _args(ar) { }

        const std::string & as_string() const { return get_argument(_args, _index); }
        operator const std::string &() const { return as_string(); }

        float to_float(const std::string & val) const { float res = 0.0f; std::istringstream iss(val); iss >> res; return res; }
        float as_float() const { return to_float(as_string()); }
        operator float() const { return as_float(); }

        int as_int() const { return atoi(as_string().c_str()); }
        operator int() const { return as_int(); }

        int as_uint32() const { return (uint32_t)atoi(as_string().c_str()); }
        operator uint32_t() const { return as_uint32(); }

        acre::vector3<float> as_vector() const {
            const std::vector<std::string> t = acre::split(as_string(), ';');
            return acre::vector3<float>(to_float(get_argument(t, 0)),
                to_float(get_argument(t, 1)),
                to_float(get_argument(t, 2)));
        }
        operator acre::vector3<float>() const { return as_vector(); }

    protected:
        const uint32_t                      _index;
        const std::vector<std::string> &    _args;
    };

    class arguments {
    public:
        arguments(const std::string & str) : _internal_index(0) {
            _args = acre::split(str, ',');
            for (size_t i = 0; i < _args.size(); i++) {
                _args[i] = trim(_args[i]);
            }
        }
        arguments(const char** argv, std::int32_t argc) : _internal_index(0) {
            for (std::int32_t i = 0; i < argc; i++) {
                std::string arg_string(argv[i]);
                if (arg_string.size() > 2) {
                    if (arg_string.at(0) == '\"' && arg_string.at(arg_string.size() - 1) == '\"') {
                        // String: stip quotes - callExtensionArgs will add quotes to strings
                        _args.push_back(arg_string.substr(1, arg_string.size() - 2));
                        continue;
                    } else if (arg_string.at(0) == '[' && arg_string.at(arg_string.size() - 1) == ']') {
                        // Array: strip [] and split on commas - for now this only handles 1-deep arrays
                        std::vector<std::string> arg_split = acre::split(arg_string.substr(1, arg_string.size() - 2), ',');
                        _args.insert(_args.end(), arg_split.begin(), arg_split.end());
                        continue;
                    }
                }
                _args.push_back(arg_string);
            }
        }

        size_t size() const { return _args.size(); }

        const argument_accessor operator[] (int index) const { return argument_accessor(index, _args); }
        //argument_accessor operator[] (int index) const { return argument_accessor(index, _args); }


        float to_float(const std::string & val) const { float res = 0.0f; std::istringstream iss(val); iss >> res; return res; }

        const std::string & as_string() { return get_argument(_args, _internal_index++); }
        float as_float() { return to_float(as_string()); }
        int as_int() { return atoi(as_string().c_str()); }
        int as_uint32() { return (uint32_t)atoi(as_string().c_str()); }

        const std::string & as_string(uint32_t _index) const { return get_argument(_args, _index); }
        float as_float(uint32_t _index) const { return to_float(as_string(_index)); }
        int as_int(uint32_t _index) const { return atoi(as_string(_index).c_str()); }
        int as_uint32(uint32_t _index) const { return (uint32_t)atoi(as_string(_index).c_str()); }

        


        acre::vector3<float> as_vector(uint32_t _index) const {
            const std::vector<std::string> t = acre::split(as_string(_index), ';');
            return acre::vector3<float>(to_float(get_argument(t, 0)), to_float(get_argument(t, 1)), to_float(get_argument(t, 2)));
        }

        const std::string to_string() const { // For Debugging
            std::stringstream ss;
            for (std::uint32_t i = 0U; i < _args.size(); i++) {
                ss << _args[i] << ",";
            }
            return ss.str();
        }

        std::string create(const std::string & command) const {
            std::stringstream ss;
            ss << command << ":";

            for (auto & v : _args) {
                ss << v << ",";
            }

            // Remove the trailing ,
            std::string result = ss.str();
            result.erase(result.length());

            return result;
        }
        static std::string create(const std::string & command, const arguments & args) {
            return args.create(command);
        }
        

    protected:
        std::vector<std::string> _args;
        uint32_t                 _internal_index;
    };
}
