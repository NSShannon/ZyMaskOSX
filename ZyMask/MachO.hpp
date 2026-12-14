//
//
// MachO.hpp
// ZyMaskOSX
//
// Created by Shannon


#ifndef MachO_hpp
#define MachO_hpp

#include <cstdint>
#include <expected>
#include <span>
#include <string>
#include <vector>

namespace zymask::macho
{
    struct Slice
    {
        std::string arch;
        uint64_t offset;
        uint64_t size;
    };

    struct Section
    {
        std::string segment;
        std::string name;
        uint64_t address;
        uint64_t file_offset;
        uint64_t size;
        bool executable;
    };

    std::expected<std::vector<Slice>, std::string> GetSlices( std::span<const uint8_t> file );

    std::expected<std::vector<Section>, std::string> GetSections( std::span<const uint8_t> slice );
}

#endif /* MachO_hpp */
