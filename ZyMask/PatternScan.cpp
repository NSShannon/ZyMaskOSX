//
//
// PatternScan.cpp
// ZyMaskOSX
//
// Created by Shannon


#include "PatternScan.hpp"
#include "MachO.hpp"

#include <algorithm>
#include <cstring>

namespace
{
    bool MatchesAt( const uint8_t* data, std::span<const zymask::PatternByte> pattern )
    {
        for ( size_t i = 0; i < pattern.size(); ++i )
        {
            if ( pattern[i] && data[i] != *pattern[i] )
                return false;
        }

        return true;
    }
}


std::vector<size_t> zymask::FindPattern( std::span<const uint8_t> data, std::span<const PatternByte> pattern, size_t max_matches )
{
    std::vector<size_t> matches;

    const auto anchor = std::ranges::find_if( pattern, []( const PatternByte& byte ) { return byte.has_value(); } );
    if ( anchor == pattern.end() || pattern.size() > data.size() )
        return matches;

    const size_t anchor_index = static_cast<size_t>( anchor - pattern.begin() );
    const uint8_t anchor_value = **anchor;
    const size_t last_start = data.size() - pattern.size();

    size_t start = 0;
    while ( start <= last_start && matches.size() < max_matches )
    {
        const auto* hit = static_cast<const uint8_t*>( std::memchr( data.data() + start + anchor_index, anchor_value, last_start - start + 1 ) );
        if ( !hit )
            break;

        const size_t candidate = static_cast<size_t>( hit - data.data() ) - anchor_index;
        if ( MatchesAt( data.data() + candidate, pattern ) )
            matches.push_back( candidate );

        start = candidate + 1;
    }

    return matches;
}

std::expected<zymask::ScanResult, std::string> zymask::ScanSlice( std::span<const uint8_t> slice, std::span<const PatternByte> pattern,
                                                                  bool code_only, size_t max_matches )
{
    if ( std::ranges::none_of( pattern, []( const PatternByte& byte ) { return byte.has_value(); } ) )
        return std::unexpected( "Pattern must contain at least one non-wildcard byte" );

    auto sections = macho::GetSections( slice );
    if ( !sections )
        return std::unexpected( sections.error() );

    ScanResult result{ .addresses = {}, .truncated = false };

    for ( const auto& section : *sections )
    {
        if ( code_only && !section.executable )
            continue;

        const size_t remaining = max_matches - result.addresses.size();
        const auto bytes = slice.subspan( section.file_offset, section.size );

        for ( const size_t match : FindPattern( bytes, pattern, remaining + 1 ) )
        {
            if ( result.addresses.size() == max_matches )
            {
                result.truncated = true;
                return result;
            }

            result.addresses.push_back( section.address + match );
        }
    }

    return result;
}
