import { List } from './List';
import { Detail } from './Detail';
import { Add } from './Add';
import { RemoveStickerPack } from './RemoveStickerPack';
import { Sort } from './Sort';
import { CreatePack } from './CreatePack';
import { RenamePack } from './RenamePack';
import { AddSticker } from './AddSticker';
import { DeletePack } from './DeletePack';
import { ImportPack } from './ImportPack';
import { RenameSticker } from './RenameSticker';
import { RemoveSticker } from './RemoveSticker';
import { ApiClient } from '../../../network/ApiClient';

export class StickerApi {
  readonly list: List;
  readonly detail: Detail;
  readonly add: Add;
  readonly removeStickerPack: RemoveStickerPack;
  readonly sort: Sort;
  readonly createPack: CreatePack;
  readonly renamePack: RenamePack;
  readonly addSticker: AddSticker;
  readonly deletePack: DeletePack;
  readonly importPack: ImportPack;
  readonly renameSticker: RenameSticker;
  readonly removeSticker: RemoveSticker;

  constructor(client: ApiClient) {
    this.list = new List(client);
    this.detail = new Detail(client);
    this.add = new Add(client);
    this.removeStickerPack = new RemoveStickerPack(client);
    this.sort = new Sort(client);
    this.createPack = new CreatePack(client);
    this.renamePack = new RenamePack(client);
    this.addSticker = new AddSticker(client);
    this.deletePack = new DeletePack(client);
    this.importPack = new ImportPack(client);
    this.renameSticker = new RenameSticker(client);
    this.removeSticker = new RemoveSticker(client);
  }
}
