import { unifiedDataChannel } from '@kit.ArkData';
import { BusinessError } from '@kit.BasicServicesKit';
import { fileIo, fileUri, picker } from '@kit.CoreFileKit';
import { common } from '@kit.AbilityKit';
import { Logger } from '../common/Logger';
import { DroppedItem, ItemKind, formatSize } from '../model/DroppedItem';

export class DropReader {
  private nextId: number = 1;

  fromRecords(records: unifiedDataChannel.UnifiedRecord[]): DroppedItem[] {
    const items: DroppedItem[] = [];
    records.forEach((record: unifiedDataChannel.UnifiedRecord) => {
      Logger.info('DropReader', `record type ${record.getType()}`);
      if (record instanceof unifiedDataChannel.PlainText) {
        const text: string = (record as unifiedDataChannel.PlainText).textContent;
        items.push(new DroppedItem(this.nextId++, ItemKind.Text, text.trim(), `${text.length} characters`));
      } else if (record instanceof unifiedDataChannel.File) {
        items.push(this.fromUri((record as unifiedDataChannel.File).uri));
      }
    });
    return items;
  }

  fromUri(uri: string): DroppedItem {
    const name: string = new fileUri.FileUri(uri).name;
    let detail: string = 'size unknown';
    try {
      const file: fileIo.File = fileIo.openSync(uri, fileIo.OpenMode.READ_ONLY);
      try {
        detail = formatSize(fileIo.statSync(file.fd).size);
      } finally {
        fileIo.closeSync(file);
      }
    } catch (error) {
      const err: BusinessError = error as BusinessError;
      Logger.warn('DropReader', `cannot open ${uri}: ${err.code} ${err.message}`);
      detail = `no read access (${err.code})`;
    }
    Logger.info('DropReader', `file ${name}: ${detail}`);
    return new DroppedItem(this.nextId++, ItemKind.File, name, detail);
  }

  async pickFiles(context: common.Context): Promise<DroppedItem[]> {
    const options: picker.DocumentSelectOptions = new picker.DocumentSelectOptions();
    options.maxSelectNumber = 5;
    const uris: string[] = await new picker.DocumentViewPicker(context).select(options);
    return uris.map((uri: string) => this.fromUri(uri));
  }
}
