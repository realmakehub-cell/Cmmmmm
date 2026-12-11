#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>
#import <Foundation/Foundation.h>

// Hàm lấy pin bằng Private API (chỉ đọc, không gây crash)
@interface UIDevice (BatteryPrivate)
- (float)_batteryLevel;
@end

@interface VexHUD : NSObject
@property (nonatomic, strong) UILabel *hudLabel;
@property (nonatomic, strong) CADisplayLink *displayLink;
@property (nonatomic, assign) CFTimeInterval lastTimestamp;
@property (nonatomic, assign) int frameCount;
@property (nonatomic, assign) float currentFPS;
@property (nonatomic, assign) float hue;
@property (nonatomic, strong) NSString *userName;
@end

@implementation VexHUD

+ (instancetype)shared {
    static VexHUD *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[VexHUD alloc] init];
    });
    return instance;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _userName = @"Huy Pham";
        _hue = 0.0f;
        _lastTimestamp = CACurrentMediaTime();
        _frameCount = 0;
        _currentFPS = 60.0f;
        
        _hudLabel = [[UILabel alloc] initWithFrame:CGRectMake(20, 50, 350, 30)];
        _hudLabel.font = [UIFont fontWithName:@"Menlo-Bold" size:14];
        _hudLabel.textColor = [UIColor whiteColor];
        _hudLabel.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.4];
        _hudLabel.layer.cornerRadius = 6;
        _hudLabel.layer.masksToBounds = YES;
        _hudLabel.textAlignment = NSTextAlignmentCenter;
        _hudLabel.userInteractionEnabled = NO;
        
        // Chờ app load xong mới gắn lên UI
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            UIWindow *window = [UIApplication sharedApplication].keyWindow;
            if (window) {
                [window addSubview:_hudLabel];
                [window bringSubviewToFront:_hudLabel];
            }
        });

        _displayLink = [CADisplayLink displayLinkWithTarget:self selector:@selector(updateHUD:)];
        [_displayLink addToRunLoop:[NSRunLoop mainRunLoop] forMode:NSRunLoopCommonModes];
    }
    return self;
}

- (void)updateHUD:(CADisplayLink *)link {
    _frameCount++;
    CFTimeInterval now = CACurrentMediaTime();
    CFTimeInterval delta = now - _lastTimestamp;
    if (delta >= 0.5) {
        _currentFPS = _frameCount / delta;
        _frameCount = 0;
        _lastTimestamp = now;
    }

    [[UIDevice currentDevice] setBatteryMonitoringEnabled:YES];
    float batteryLevel = [[UIDevice currentDevice] batteryLevel] * 100.0f;
    if (batteryLevel < 0) batteryLevel = 100.0f; 

    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    [formatter setDateFormat:@"HH:mm:ss"];
    NSString *timeString = [formatter stringFromDate:[NSDate date]];

    _hue += 0.005f; 
    if (_hue > 1.0f) _hue -= 1.0f;
    UIColor *rainbowColor = [UIColor colorWithHue:_hue saturation:1.0 brightness:1.0 alpha:1.0];

    NSString *text = [NSString stringWithFormat:@"%.0f FPS | %@ | Pin: %.0f%% | %@", _currentFPS, timeString, batteryLevel, _userName];
    
    dispatch_async(dispatch_get_main_queue(), ^{
        self.hudLabel.text = [NSString stringWithFormat:@"  %@  ", text];
        self.hudLabel.textColor = rainbowColor;
        self.hudLabel.layer.shadowColor = rainbowColor.CGColor;
        self.hudLabel.layer.shadowRadius = 5.0;
        self.hudLabel.layer.shadowOpacity = 0.9;
        self.hudLabel.layer.shadowOffset = CGSizeZero;
    });
}
@end

%ctor {
    // Delay 3s để Roblox load xong window
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [VexHUD shared];
    });
}
