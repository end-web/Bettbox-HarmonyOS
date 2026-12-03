import { common } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { scanBarcode, scanCore } from '@kit.ScanKit';
import {
  Any, EventChannel, EventSink, FlutterPlugin, FlutterPluginBinding,
  MethodCall, MethodCallHandler, MethodChannel, MethodResult, StreamHandler
} from '@ohos/flutter_ohos';

export default class BettboxAppPlugin implements FlutterPlugin, MethodCallHandler, StreamHandler {
  private readonly context: common.UIAbilityContext;
  private appChannel: MethodChannel | null = null;
  private linksChannel: MethodChannel | null = null;
  private eventChannel: EventChannel | null = null;
  private linkSink: EventSink | null = null;
  private initialLink: string | null = null;
  private latestLink: string | null = null;

  constructor(context: common.UIAbilityContext) {
    this.context = context;
  }

  getUniqueClassName(): string {
    return 'BettboxAppPlugin';
  }

  onAttachedToEngine(binding: FlutterPluginBinding): void {
    const messenger = binding.getBinaryMessenger();
    this.appChannel = new MethodChannel(messenger, 'bettbox/app');
    this.appChannel.setMethodCallHandler(this);
    this.linksChannel = new MethodChannel(messenger, 'com.llfbandit.app_links/messages');
    this.linksChannel.setMethodCallHandler(this);
    this.eventChannel = new EventChannel(messenger, 'com.llfbandit.app_links/events');
    this.eventChannel.setStreamHandler(this);
  }

  onDetachedFromEngine(_binding: FlutterPluginBinding): void {
    this.appChannel?.setMethodCallHandler(null);
    this.linksChannel?.setMethodCallHandler(null);
    this.linkSink = null;
  }

  receiveLink(uri: string | undefined): void {
    if (uri && uri.length > 0) {
      this.initialLink = this.initialLink ?? uri;
      this.latestLink = uri;
      this.linkSink?.success(uri);
    }
  }

  onListen(_args: Any, events: EventSink): void {
    this.linkSink = events;
    if (this.latestLink) events.success(this.latestLink);
  }

  onCancel(_args: Any): void {
    this.linkSink = null;
  }

  onMethodCall(call: MethodCall, result: MethodResult): void {
    switch (call.method) {
      case 'moveTaskToBack':
        this.context.moveAbilityToBackground().then(() => result.success(null))
          .catch((error: Error) => result.error('BACKGROUND_ERROR', error.message, null));
        break;
      case 'exit':
        this.context.terminateSelf().then(() => result.success(null))
          .catch((error: Error) => result.error('EXIT_ERROR', error.message, null));
        break;
      case 'getInitialLink':
        result.success(this.initialLink);
        break;
      case 'getLatestLink':
        result.success(this.latestLink);
        break;
      case 'isKeepScreenOn':
        window.getLastWindow(this.context).then((appWindow: window.Window) => {
          result.success(appWindow.getWindowProperties().isKeepScreenOn);
        }).catch((error: Error) => result.error('WINDOW_ERROR', error.message, null));
        break;
      case 'setKeepScreenOn':
        window.getLastWindow(this.context).then((appWindow: window.Window) => {
          return appWindow.setWindowKeepScreenOn(call.args as boolean);
        }).then(() => result.success(null))
          .catch((error: Error) => result.error('WINDOW_ERROR', error.message, null));
        break;
      case 'scanQrCode':
        scanBarcode.startScanForResult(this.context, {
          scanTypes: [scanCore.ScanType.QR_CODE], enableMultiMode: false
        }).then((scanResult: scanBarcode.ScanResult) => result.success(scanResult.originalValue))
          .catch((error: Error) => result.error('SCAN_ERROR', error.message, null));
        break;
      default:
        result.notImplemented();
    }
  }
}
