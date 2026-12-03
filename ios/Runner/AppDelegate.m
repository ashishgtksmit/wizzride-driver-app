
@import UIKit;
@import Firebase;
@import FirebaseCore;

#import "AppDelegate.h"
#import <Flutter/Flutter.h>
#import "GeneratedPluginRegistrant.h"

//#import "GoogleMaps/GoogleMaps.h"


@implementation AppDelegate

- (BOOL)application:(UIApplication *)application
didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    //[FIRApp configure];
    if (@available(iOS 10.0, *)) {
        [UNUserNotificationCenter currentNotificationCenter].delegate = (id<UNUserNotificationCenterDelegate>) self;
    }

    //application.registerForRemoteNotifications();


    [FIRApp configure];
    //[FirebaseApp configure];
//  [GMSServices provideAPIKey:@"AIzaSyCp79bfG5KLcrHrbsXDWHnSNbDI9uo52fs"];
    [GeneratedPluginRegistrant registerWithRegistry:self];
    return [super application:application didFinishLaunchingWithOptions:launchOptions];
}
@end

