import { common } from '@kit.AbilityKit';
import { SymbolGlyphModifier, uiMaterial } from '@kit.ArkUI';
import {
  Any, BinaryMessenger, FlutterPlugin, FlutterPluginBinding,
  MethodCall, MethodCallHandler, MethodChannel, MethodResult,
  PlatformView, PlatformViewFactory, StandardMessageCodec
} from '@ohos/flutter_ohos';
import { Params } from '@ohos/flutter_ohos/src/main/ets/plugin/platform/PlatformView';

interface BettboxTabItem {
  id: string;
  title: string;
}

interface BettboxTabsConfiguration {
  items: BettboxTabItem[];
  selectedIndex: number;
  darkMode: boolean;
  selectedColor: number;
  unselectedColor: number;
}

@Observed
class BettboxTabsState {
  configuration: BettboxTabsConfiguration;

  constructor(configuration: BettboxTabsConfiguration) {
    this.configuration = configuration;
  }
}

@Component
struct BettboxImmersiveTabs {
  @ObjectLink tabState: BettboxTabsState;
  onTabClick: (index: number) => void = (_index: number): void => {};

  private symbolResource(id: string): Resource {
    switch (id) {
      case 'dashboard':
        return $r('sys.symbol.house');
      case 'proxies':
        return $r('sys.symbol.compass');
      case 'profiles':
        return $r('sys.symbol.folder');
      default:
        return $r('sys.symbol.wrench_and_screwdriver');
    }
  }

  private tabSymbol(id: string): TabBarSymbol {
    return {
      normal: new SymbolGlyphModifier(this.symbolResource(id))
        .fontColor([this.tabState.configuration.unselectedColor]),
      selected: new SymbolGlyphModifier(this.symbolResource(id))
        .fontColor([this.tabState.configuration.selectedColor])
    };
  }

  build() {
    Stack() {
      WithTheme({
        colorMode: this.tabState.configuration.darkMode ? ThemeColorMode.DARK : ThemeColorMode.LIGHT
      }) {
        Tabs({
          barPosition: BarPosition.End,
          index: this.tabState.configuration.selectedIndex
        }) {
          ForEach(this.tabState.configuration.items, (item: BettboxTabItem) => {
            TabContent() {
              Stack().width('100%').height('100%')
            }
            .tabBar(BottomTabBarStyle.of(this.tabSymbol(item.id), item.title)
              .labelStyle({
                selectedColor: this.tabState.configuration.selectedColor,
                unselectedColor: this.tabState.configuration.unselectedColor
              }))
          }, (item: BettboxTabItem): string => item.id + ':' + item.title)
        }
        .width('100%')
        .height('100%')
        .barHeight(64)
        .barMode(BarMode.Fixed)
        .barOverlap(true)
        .barBackgroundBlurStyle(BlurStyle.NONE)
        .barBackgroundColor(Color.Transparent)
        .barFloatingStyle({
          barSideMargin: 16,
          barBottomMargin: 4,
          maskColor: Color.Transparent,
          maskHeight: 0,
          systemMaterial: new uiMaterial.ImmersiveMaterial({
            style: uiMaterial.ImmersiveStyle.ULTRA_THIN,
            applyShadow: true,
            interactive: true,
            lightEffect: { color: Color.White }
          })
        })
        .divider(null)
        .scrollable(false)
        .onTabBarClick((index: number): void => this.onTabClick(index))
      }
    }
    .width('100%')
    .height('100%')
  }
}

@Builder
function buildBettboxImmersiveTabs(params: Params) {
  BettboxImmersiveTabs({
    tabState: (params.platformView as BettboxTabsView).state,
    onTabClick: (index: number): void => {
      (params.platformView as BettboxTabsView).selectTab(index);
    }
  })
}

class BettboxTabsView extends PlatformView implements MethodCallHandler {
  readonly state: BettboxTabsState;
  private readonly channel: MethodChannel;

  constructor(messenger: BinaryMessenger, viewId: number, configuration: string) {
    super();
    this.state = new BettboxTabsState(JSON.parse(configuration) as BettboxTabsConfiguration);
    this.channel = new MethodChannel(messenger, `bettbox/immersive-tabs/${viewId}`);
    this.channel.setMethodCallHandler(this);
  }

  getView(): WrappedBuilder<[Params]> {
    return wrapBuilder(buildBettboxImmersiveTabs);
  }

  onMethodCall(call: MethodCall, result: MethodResult): void {
    switch (call.method) {
      case 'configure':
        this.state.configuration = JSON.parse(call.args as string) as BettboxTabsConfiguration;
        result.success(null);
        break;
      default:
        result.notImplemented();
    }
  }

  selectTab(index: number): void {
    this.channel.invokeMethod('select', index);
  }

  dispose(): void {
    this.channel.setMethodCallHandler(null);
  }
}

class BettboxTabsFactory extends PlatformViewFactory {
  private readonly messenger: BinaryMessenger;

  constructor(messenger: BinaryMessenger) {
    super(StandardMessageCodec.INSTANCE);
    this.messenger = messenger;
  }

  create(_context: common.Context, viewId: number, args: Any): PlatformView {
    return new BettboxTabsView(this.messenger, viewId, args as string);
  }
}

export default class BettboxTabsPlugin implements FlutterPlugin {
  getUniqueClassName(): string {
    return 'BettboxTabsPlugin';
  }

  onAttachedToEngine(binding: FlutterPluginBinding): void {
    binding.getPlatformViewRegistry().registerViewFactory(
      'bettbox/immersive-tabs', new BettboxTabsFactory(binding.getBinaryMessenger())
    );
  }

  onDetachedFromEngine(_binding: FlutterPluginBinding): void {}
}
