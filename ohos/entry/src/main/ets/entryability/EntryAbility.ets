
import { FlutterAbility, FlutterEngine } from '@ohos/flutter_ohos';
import { GeneratedPluginRegistrant } from '../plugins/GeneratedPluginRegistrant';
import BettboxVpnPlugin from '../plugins/BettboxVpnPlugin';
import BettboxFilePlugin from '../plugins/BettboxFilePlugin';
import BettboxAppPlugin from '../plugins/BettboxAppPlugin';
import BettboxTabsPlugin from '../plugins/BettboxTabsPlugin';
import { AbilityConstant, Want } from '@kit.AbilityKit';

export default class EntryAbility extends FlutterAbility {
  private appPlugin: BettboxAppPlugin | null = null;

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    super.onCreate(want, launchParam);
    this.appPlugin?.receiveLink(want.uri);
  }

  onNewWant(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    super.onNewWant(want, launchParam);
    this.appPlugin?.receiveLink(want.uri);
  }

  configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    GeneratedPluginRegistrant.registerWith(flutterEngine)
    flutterEngine.getPlugins()?.add(new BettboxVpnPlugin(this.context))
    flutterEngine.getPlugins()?.add(new BettboxFilePlugin(this.context))
    flutterEngine.getPlugins()?.add(new BettboxTabsPlugin());
    this.appPlugin = new BettboxAppPlugin(this.context);
    flutterEngine.getPlugins()?.add(this.appPlugin);
  }
}
