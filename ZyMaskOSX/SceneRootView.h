//
//
// SceneRootView.h
// ZyMaskOSX
//
// Created by Shannon
        

#import <Cocoa/Cocoa.h>

NS_ASSUME_NONNULL_BEGIN


@protocol SceneRootViewDelegate <NSObject>

- (void)sceneRootViewDidChangeTheme:(BOOL)isDark;

@end

@interface SceneRootView : NSView

@property (nonatomic, weak) id<SceneRootViewDelegate> delegate;

@end

NS_ASSUME_NONNULL_END
