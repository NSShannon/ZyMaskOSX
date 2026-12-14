//
//
// PatternScan.hpp
// ZyMaskOSX
//
// Created by Shannon


#ifndef PatternScan_hpp
#define PatternScan_hpp

#include <cstdint>
#include <expected>
#include <optional>
#include <span>
#include <string>
#include <vector>

namespace zymask
{
    using PatternByte = std::optional<uint8_t>;

    struct ScanResult
    {
        std::vector<uint64_t> addresses;
        bool truncated;
    };

    std::vector<size_t> FindPattern( std::span<const uint8_t> data, std::span<const PatternByte> pattern, size_t max_matches );

    std::expected<ScanResult, std::string> ScanSlice( std::span<const uint8_t> slice, std::span<const PatternByte> pattern,
                                                      bool code_only, size_t max_matches );
}

#endif /* PatternScan_hpp */
