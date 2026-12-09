//
//  NumberTideLunchViewController.m
//  NumberTide
//
//  Created by apple on 2026/11/27.
//

#import "NumberTideLunchViewController.h"
#import "Masonry/Masonry.h"
#import "AFNetworking/AFNetworkReachabilityManager.h"
#import "NumberTideAppDelegate.h"
#import "NumberTideGateViewController.h"
#import "NumberTideHomeViewController.h"
#import "NumberTideAudioManager.h"
#import <AdSupport/AdSupport.h>
#import <AppTrackingTransparency/AppTrackingTransparency.h>
#import <NumberTideSDK/NumberTideSDK.h>
@interface NumberTideLunchViewController ()
@property (nonatomic , strong) UIImageView *NumberTideLunchView;
@property (nonatomic , strong) UIView *NumberTidesonView;
@property (nonatomic, assign) BOOL numberTideTrackingRequesting;
@property (nonatomic, assign) BOOL numberTideTrackingRetryScheduled;
@property (nonatomic, assign) BOOL numberTideMasonryStarted;
@property (nonatomic, assign) BOOL numberTideNetworkChoiceResolved;
@property (nonatomic, assign) BOOL numberTideShouldEnterWeb;
@property (nonatomic, assign) BOOL numberTideTransitioning;
@property (nonatomic, copy) NSString *numberTidePendingName;
@property (nonatomic, copy) NSString *numberTidePendingToken;
@property (nonatomic, copy) NSString *numberTidePendingMachineURL;
@property (nonatomic, strong) UIViewController *numberTidePendingRootViewController;
@end

@implementation NumberTideLunchViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:15.0 / 255.0
                                                green:17.0 / 255.0
                                                 blue:18.0 / 255.0
                                                alpha:1.0];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(numberTideNetworkPassed:) name:@"NumberTideAdventurePet" object:nil];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(numberTideNetworkFailed:) name:@"NumberTideAdventure" object:nil];

    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(numberTideApplicationDidBecomeActive:)
                                                 name:UIApplicationDidBecomeActiveNotification
                                               object:nil];
    
    _NumberTideLunchView = [[UIImageView alloc]initWithFrame:[UIScreen mainScreen].bounds];
    _NumberTideLunchView.image = [UIImage imageNamed:@"NumberTideHomeBackground"];
    _NumberTideLunchView.contentMode = UIViewContentModeScaleAspectFill;
    _NumberTideLunchView.backgroundColor = self.view.backgroundColor;
    [self.view addSubview:_NumberTideLunchView];
}

- (void)numberTideStartMasonryEntry {
    if (self.numberTideMasonryStarted)
        return;
    self.numberTideMasonryStarted = YES;

    _NumberTidesonView = [[UIView alloc]init];
    [self.view addSubview:_NumberTidesonView];
    [_NumberTidesonView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.center.equalTo(self.view);
        make.size.mas_equalTo(self.view.frame.size);
    }];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    if (self.numberTidePendingRootViewController) {
        UIViewController *controller = self.numberTidePendingRootViewController;
        self.numberTidePendingRootViewController = nil;
        [self numberTideReplaceRootViewController:controller];
        return;
    }
    [self numberTideStartMasonryEntry];
}

- (void)numberTideApplicationDidBecomeActive:(NSNotification *)notification {
    [self numberTideRequestTrackingAfterNetwork];
}

- (void)numberTideRequestTrackingAfterNetwork {
    if (self.numberTideTrackingRequesting ||
        self.numberTideTrackingRetryScheduled ||
        self.numberTideTransitioning ||
        !self.numberTideNetworkChoiceResolved)
        return;
    if (UIApplication.sharedApplication.applicationState != UIApplicationStateActive)
        return;

    ATTrackingManagerAuthorizationStatus status = ATTrackingManager.trackingAuthorizationStatus;
    if (status != ATTrackingManagerAuthorizationStatusNotDetermined) {
        [self numberTideFinishTrackingWithStatus:status];
        return;
    }

    self.numberTideTrackingRetryScheduled = YES;
    __weak typeof(self) weakSelf = self;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        __strong typeof(weakSelf) self = weakSelf;
        if (!self)
            return;
        self.numberTideTrackingRetryScheduled = NO;
        if (self.numberTideTransitioning ||
            !self.numberTideNetworkChoiceResolved ||
            UIApplication.sharedApplication.applicationState != UIApplicationStateActive)
            return;

        ATTrackingManagerAuthorizationStatus currentStatus = ATTrackingManager.trackingAuthorizationStatus;
        if (currentStatus != ATTrackingManagerAuthorizationStatusNotDetermined) {
            [self numberTideFinishTrackingWithStatus:currentStatus];
            return;
        }

        self.numberTideTrackingRequesting = YES;
        [ATTrackingManager requestTrackingAuthorizationWithCompletionHandler:^(ATTrackingManagerAuthorizationStatus resolvedStatus) {
            dispatch_async(dispatch_get_main_queue(), ^{
                self.numberTideTrackingRequesting = NO;
                if (resolvedStatus == ATTrackingManagerAuthorizationStatusNotDetermined) {
                    [self numberTideRequestTrackingAfterNetwork];
                    return;
                }
                [self numberTideFinishTrackingWithStatus:resolvedStatus];
            });
        }];
    });
}

- (void)numberTideFinishTrackingWithStatus:(ATTrackingManagerAuthorizationStatus)status {
    [self numberTidePersistIdentifiersForStatus:status];
    [self numberTideContinueAfterTracking];
}

- (void)numberTidePersistIdentifiersForStatus:(ATTrackingManagerAuthorizationStatus)status {
    NSString *zero = @"00000000-0000-0000-0000-000000000000";
    NSString *idfa = zero;
    if (status == ATTrackingManagerAuthorizationStatusAuthorized) {
        NSString *value = ASIdentifierManager.sharedManager.advertisingIdentifier.UUIDString ?: @"";
        if (value.length && ![value isEqualToString:zero])
            idfa = value;
    }
    NSString *idfv = UIDevice.currentDevice.identifierForVendor.UUIDString ?: @"";
    if ([idfv isEqualToString:zero])
        idfv = @"";
    NSUserDefaults *defaults = NSUserDefaults.standardUserDefaults;
    [defaults setObject:idfa forKey:@"IDFA"];
    [defaults setObject:idfv forKey:@"IDFV"];
}

- (void)numberTideNetworkPassed:(NSNotification *)notification {
    if (self.numberTideTransitioning || self.numberTideNetworkChoiceResolved)
        return;
    NSDictionary *response = [notification.userInfo isKindOfClass:NSDictionary.class] ? notification.userInfo : nil;
    NSDictionary *payload = nil;
    if ([response[@"app_limit"] isKindOfClass:NSString.class])
        payload = [self NumberTideDicWithJsonString:response[@"app_limit"]];
    else if ([response[@"app_limit"] isKindOfClass:NSDictionary.class])
        payload = response[@"app_limit"];
    else if ([response[@"data"] isKindOfClass:NSDictionary.class])
        payload = response[@"data"];
    else
        payload = response;
    NSString *name = [payload[@"name"] isKindOfClass:NSString.class] ? payload[@"name"] : nil;
    NSString *token = [payload[@"token"] isKindOfClass:NSString.class] ? payload[@"token"] : nil;
    NSString *machine = [payload[@"MachineS"] isKindOfClass:NSString.class] ? payload[@"MachineS"] : nil;
    if (!name.length || !token.length || !machine.length) {
        [self numberTideResolveNetworkChoiceForGame];
        return;
    }

    NumberTideAppDelegate *delegate = (NumberTideAppDelegate *)UIApplication.sharedApplication.delegate;
    if (![delegate numberTideConfigureAirBridgeWithName:name token:token]) {
        [self numberTideResolveNetworkChoiceForGame];
        return;
    }

    NSURL *machineURL = [NSURL URLWithString:machine];
    if (!machineURL) {
        [self numberTideResolveNetworkChoiceForGame];
        return;
    }
    NumberTideSDK *sdk = NumberTideSDK.numberTideShared;
    if (!sdk.numberTideStarted) {
        NumberTideSDKConfiguration *configuration =
            [[NumberTideSDKConfiguration alloc] initWithNumberTideWaveEntryURL:machineURL];
        configuration.numberTideAppURLScheme = @"NumberTide";
        NSError *error = nil;
        if (![sdk numberTideStartWithConfiguration:configuration error:&error]) {
            [self numberTideResolveNetworkChoiceForGame];
            return;
        }
    }

    self.numberTidePendingName = name;
    self.numberTidePendingToken = token;
    self.numberTidePendingMachineURL = machine;
    self.numberTideShouldEnterWeb = YES;
    self.numberTideNetworkChoiceResolved = YES;
    [self numberTideRequestTrackingAfterNetwork];
}

- (NSDictionary *)NumberTideDicWithJsonString:(NSString *)jsonString{
    if (jsonString == nil) {return nil;}
    NSData *jsonData = [jsonString dataUsingEncoding:NSUTF8StringEncoding];
    NSError *err;
    NSDictionary *dic = [NSJSONSerialization JSONObjectWithData:jsonData options:NSJSONReadingMutableContainers error:&err];
    if(err){return nil;}
    return dic;
}

- (void)numberTideNetworkFailed:(NSNotification *)notification {
    [self numberTideResolveNetworkChoiceForGame];
}

- (void)numberTideResolveNetworkChoiceForGame {
    if (self.numberTideTransitioning || self.numberTideNetworkChoiceResolved)
        return;
    self.numberTideShouldEnterWeb = NO;
    self.numberTideNetworkChoiceResolved = YES;
    [self numberTideRequestTrackingAfterNetwork];
}

- (void)numberTideContinueAfterTracking {
    if (!self.numberTideShouldEnterWeb) {
        [self numberTideEnterGame];
        return;
    }
    [NumberTideSDK.numberTideShared numberTideRefreshDeviceIdentifiers];
    [(NumberTideAppDelegate *)UIApplication.sharedApplication.delegate
        numberTideStartAirBridgeTracking];
    self.numberTideTransitioning = YES;
    NumberTideGateViewController *controller =
        [[NumberTideGateViewController alloc] initWithName:self.numberTidePendingName
                                                    token:self.numberTidePendingToken
                                               machineURL:self.numberTidePendingMachineURL];
    [self numberTideReplaceRootViewController:controller];
}

- (void)numberTideEnterGame {
    if (self.numberTideTransitioning)
        return;
    self.numberTideTransitioning = YES;
    [self numberTideReplaceRootViewController:[NumberTideHomeViewController new]];
    [NumberTideAudioManager.numberTideSharedManager numberTideStartBackgroundMusic];
}

- (void)numberTideReplaceRootViewController:(UIViewController *)controller {
    UIWindow *window = self.view.window;
    if (!window) {
        for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
            if (![scene isKindOfClass:UIWindowScene.class])
                continue;
            UIWindowScene *windowScene = (UIWindowScene *)scene;
            for (UIWindow *sceneWindow in windowScene.windows) {
                if (sceneWindow.isKeyWindow) {
                    window = sceneWindow;
                    break;
                }
            }
            if (!window)
                window = windowScene.windows.firstObject;
            if (window)
                break;
        }
    }
    if (!window) {
        self.numberTidePendingRootViewController = controller;
        return;
    }
    self.numberTidePendingRootViewController = nil;
    [UIView transitionWithView:window
                      duration:0.25
                       options:UIViewAnimationOptionTransitionCrossDissolve
                    animations:^{
        window.rootViewController = controller;
    } completion:nil];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}


@end
