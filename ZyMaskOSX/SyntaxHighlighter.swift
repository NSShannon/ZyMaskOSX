//
//
// SyntaxHighlighter.swift
// ZyMaskOSX
//
// Created by Shannon
        

import Foundation
import AppKit
import Highlighter

@objc class SyntaxHighlighter: NSObject
{
    
    private let highlighter: Highlighter?
    
    @objc override init()
    {
        self.highlighter = Highlighter()
        super.init()
    }
    
    @objc func highlight(_ input: String, language: String) -> NSAttributedString
    {
        guard let highlighter = highlighter,
              let result = highlighter.highlight(input, as: language)
        else
        {
            return NSAttributedString(string: input)
        }
        return result
    }
    
    @objc func setTheme(_ name: String)
    {
         highlighter?.setTheme(name)
    }
    
    @objc var themeBackgroundColor : NSColor?
    {
        return highlighter?.theme.themeBackgroundColour;
    }
}
