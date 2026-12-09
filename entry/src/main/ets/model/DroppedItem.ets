export enum ItemKind {
  File = 'File',
  Text = 'Text'
}

export class DroppedItem {
  id: number;
  kind: ItemKind;
  title: string;
  detail: string;

  constructor(id: number, kind: ItemKind, title: string, detail: string) {
    this.id = id;
    this.kind = kind;
    this.title = title;
    this.detail = detail;
  }

  dragText(): string {
    return this.kind === ItemKind.Text ? this.title : `${this.title} (${this.detail})`;
  }
}

export function formatSize(bytes: number): string {
  if (bytes < 1024) {
    return `${bytes} B`;
  }
  if (bytes < 1024 * 1024) {
    return `${(bytes / 1024).toFixed(1)} KB`;
  }
  return `${(bytes / (1024 * 1024)).toFixed(1)} MB`;
}
