import { unifiedDataChannel, uniformTypeDescriptor } from '@kit.ArkData';
import { BusinessError } from '@kit.BasicServicesKit';
import { Logger } from '../common/Logger';
import { DroppedItem, ItemKind } from '../model/DroppedItem';
import { DropReader } from '../services/DropReader';

const ACCEPTED_TYPES: uniformTypeDescriptor.UniformDataType[] = [
  uniformTypeDescriptor.UniformDataType.FILE,
  uniformTypeDescriptor.UniformDataType.IMAGE,
  uniformTypeDescriptor.UniformDataType.PLAIN_TEXT
];

@Entry
@Component
struct Index {
  @State items: DroppedItem[] = [];
  @State dragOver: boolean = false;
  @State status: string = 'Drop files from the file manager or text from another app, or choose files.';
  private reader: DropReader = new DropReader();

  addItems(items: DroppedItem[], source: string): void {
    this.items = this.items.concat(items);
    this.status = `${source}: ${items.length} item(s) added`;
    Logger.info('Index', this.status);
  }

  handleDrop(event: DragEvent): void {
    this.dragOver = false;
    try {
      const records: unifiedDataChannel.UnifiedRecord[] = event.getData().getRecords();
      const items: DroppedItem[] = this.reader.fromRecords(records);
      if (items.length === 0) {
        event.setResult(DragResult.DRAG_FAILED);
        this.status = 'Nothing usable in the dropped data';
        return;
      }
      this.addItems(items, 'Dropped');
      event.setResult(DragResult.DRAG_SUCCESSFUL);
    } catch (error) {
      const err: BusinessError = error as BusinessError;
      Logger.error('Index', `getData failed: ${err.code} ${err.message}`);
      event.setResult(DragResult.DRAG_FAILED);
      this.status = `Could not read the dropped data (${err.code})`;
    }
  }

  chooseFiles(): void {
    this.reader.pickFiles(this.getUIContext().getHostContext()!).then((items: DroppedItem[]) => {
      if (items.length > 0) {
        this.addItems(items, 'Picker');
      }
    }).catch((error: BusinessError) => {
      Logger.error('Index', `picker failed: ${error.code} ${error.message}`);
      this.status = `Picker failed (${error.code})`;
    });
  }

  startRowDrag(event: DragEvent, item: DroppedItem): void {
    const record: unifiedDataChannel.PlainText = new unifiedDataChannel.PlainText();
    record.textContent = item.dragText();
    event.setData(new unifiedDataChannel.UnifiedData(record));
    Logger.info('Index', `drag out started: ${item.title}`);
  }

  finishRowDrag(event: DragEvent, item: DroppedItem): void {
    const result: DragResult = event.getResult();
    this.status = result === DragResult.DRAG_SUCCESSFUL ? `\u0022${item.title}\u0022 was dropped into another app` :
      `Drag of \u0022${item.title}\u0022 ended without a drop`;
    Logger.info('Index', `drag out result ${result}`);
  }

  @Builder
  dragChip(item: DroppedItem) {
    Row({ space: 8 }) {
      Text(item.kind === ItemKind.File ? 'FILE' : 'TEXT')
        .fontSize(11)
        .fontColor($r('app.color.badge_text'))
        .backgroundColor($r('app.color.accent'))
        .borderRadius(4)
        .padding({ left: 6, right: 6, top: 2, bottom: 2 })
      Text(item.title)
        .fontSize(14)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .constraintSize({ maxWidth: 260 })
        .fontColor($r('app.color.text_primary'))
    }
    .padding(10)
    .borderRadius(8)
    .backgroundColor($r('app.color.card_background'))
  }

  @Builder
  dropZone() {
    Column({ space: 16 }) {
      Text(this.dragOver ? 'Release to add' : 'Drop files or text here')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.dragOver ? $r('app.color.accent') : $r('app.color.text_primary'))
      Text('Accepted: files, images and plain text')
        .fontSize(13)
        .fontColor($r('app.color.text_secondary'))
      Button('Choose files…', { type: ButtonType.Normal })
        .borderRadius(8)
        .backgroundColor($r('app.color.accent'))
        .onClick(() => this.chooseFiles())
    }
    .width(340)
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .borderRadius(12)
    .border({ width: 2, style: BorderStyle.Dashed,
      color: this.dragOver ? $r('app.color.accent') : $r('app.color.divider') })
    .backgroundColor(this.dragOver ? $r('app.color.drop_active') : $r('app.color.card_background'))
    .allowDrop(ACCEPTED_TYPES)
    .onDragEnter(() => {
      this.dragOver = true;
    })
    .onDragLeave(() => {
      this.dragOver = false;
    })
    .onDrop((event: DragEvent) => this.handleDrop(event))
  }

  @Builder
  itemRow(item: DroppedItem) {
    Row({ space: 12 }) {
      Text(item.kind === ItemKind.File ? 'FILE' : 'TEXT')
        .fontSize(11)
        .fontColor($r('app.color.badge_text'))
        .backgroundColor(item.kind === ItemKind.File ? $r('app.color.accent') : $r('app.color.text_secondary'))
        .borderRadius(4)
        .padding({ left: 6, right: 6, top: 2, bottom: 2 })
      Column({ space: 2 }) {
        Text(item.title)
          .fontSize(15)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .fontColor($r('app.color.text_primary'))
        Text(item.detail)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding(12)
    .borderRadius(8)
    .backgroundColor($r('app.color.card_background'))
  }

  build() {
    Column() {
      Row({ space: 16 }) {
        this.dropZone()
        Column({ space: 8 }) {
          Text(`Collected items (${this.items.length}) · drag a row out to copy it as text`)
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .width('100%')
          List({ space: 8 }) {
            ForEach(this.items, (item: DroppedItem) => {
              ListItem() {
                this.itemRow(item)
              }
              .onDragStart((event: DragEvent) => {
                this.startRowDrag(event, item);
                const preview: DragItemInfo = { builder: () => { this.dragChip(item); } };
                return preview;
              })
              .onDragEnd((event: DragEvent) => this.finishRowDrag(event, item))
            }, (item: DroppedItem) => `${item.id}`)
          }
          .layoutWeight(1)
          .width('100%')
        }
        .layoutWeight(1)
        .height('100%')
      }
      .layoutWeight(1)
      .width('100%')
      .padding(20)

      Text(this.status)
        .width('100%')
        .height(36)
        .padding({ left: 20, right: 20 })
        .fontSize(13)
        .fontColor($r('app.color.text_secondary'))
        .backgroundColor($r('app.color.status_background'))
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.page_background'))
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}
