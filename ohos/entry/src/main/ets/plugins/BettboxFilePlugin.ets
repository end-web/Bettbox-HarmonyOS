import { common } from '@kit.AbilityKit';
import { fileIo, fileUri, picker } from '@kit.CoreFileKit';
import {
  FlutterPlugin, FlutterPluginBinding, MethodCall, MethodCallHandler,
  MethodChannel, MethodResult
} from '@ohos/flutter_ohos';

export default class BettboxFilePlugin implements FlutterPlugin, MethodCallHandler {
  private channel: MethodChannel | null = null;
  private readonly context: common.UIAbilityContext;

  constructor(context: common.UIAbilityContext) {
    this.context = context;
  }

  getUniqueClassName(): string {
    return 'BettboxFilePlugin';
  }

  onAttachedToEngine(binding: FlutterPluginBinding): void {
    this.channel = new MethodChannel(binding.getBinaryMessenger(), 'bettbox/files');
    this.channel.setMethodCallHandler(this);
  }

  onDetachedFromEngine(_binding: FlutterPluginBinding): void {
    this.channel?.setMethodCallHandler(null);
    this.channel = null;
  }

  onMethodCall(call: MethodCall, result: MethodResult): void {
    if (call.method === 'pickFiles') {
      this.pickFiles(call).then((paths: string[]) => result.success(paths))
        .catch((error: Error) => result.error('PICK_FILE_FAILED', error.message, null));
    } else if (call.method === 'saveFile') {
      this.saveFile(call).then((uri: string | null) => result.success(uri))
        .catch((error: Error) => result.error('SAVE_FILE_FAILED', error.message, null));
    } else {
      result.notImplemented();
    }
  }

  private async pickFiles(call: MethodCall): Promise<string[]> {
    const options = new picker.DocumentSelectOptions();
    options.maxSelectNumber = call.argument('allowMultiple') as boolean ? 100 : 1;
    const extensions = call.argument('extensions') as string[] | null;
    if (extensions && extensions.length > 0) {
      options.fileSuffixFilters = [extensions.map((extension: string): string => `.${extension}`).join(',')];
    }
    const uris = await new picker.DocumentViewPicker(this.context).select(options);
    const paths: string[] = [];
    for (const uri of uris) {
      const localPath = `${this.context.cacheDir}/${new fileUri.FileUri(uri).name}`;
      const source = await fileIo.open(uri, fileIo.OpenMode.READ_ONLY);
      await fileIo.copyFile(source.fd, localPath);
      await fileIo.close(source);
      paths.push(localPath);
    }
    return paths;
  }

  private async saveFile(call: MethodCall): Promise<string | null> {
    const options = new picker.DocumentSaveOptions();
    options.newFileNames = [call.argument('name') as string];
    const uris = await new picker.DocumentViewPicker(this.context).save(options);
    if (uris.length === 0) return null;
    const bytes = call.argument('bytes') as Uint8Array;
    const destination = await fileIo.open(uris[0], fileIo.OpenMode.READ_WRITE | fileIo.OpenMode.TRUNC);
    await fileIo.write(destination.fd, bytes.buffer);
    await fileIo.close(destination);
    return uris[0];
  }
}
