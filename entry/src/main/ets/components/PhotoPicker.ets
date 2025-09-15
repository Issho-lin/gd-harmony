import { photoAccessHelper } from "@kit.MediaLibraryKit";
import ActionSheet, { Action } from './ActionSheet'
import PhotoViewer from './PhotoViewer'

@ComponentV2
export default struct PhotoPicker {
  @Param maxCount: number = 1
  @Param value: string[] = []
  @Provider() showActionSheet: boolean = false
  @Local actions: Action[] = [{ key: 'preview', label: '预览' }, { key: 'delete', label: '删除' }]
  @Local actionIdx: number = 0
  @Local showPreview: boolean = false;
  @Event onChange?: (value: string[]) => void

  private onPreview() {
    this.showPreview = true
    this.showActionSheet = false
  }

  private onDelete() {
    const photoUris = this.value.filter((_, i) => i !== this.actionIdx)
    this.showActionSheet = false
    this.onChange?.(photoUris)
  }

  private onAction(key: string) {
    console.log('actionKey', key)
    if (key === 'delete') {
      this.onDelete()
    } else if (key === 'preview') {
      this.onPreview()
    }
  }
  build() {
    Row() {
      if (this.value.length) {
        ForEach(this.value, (item: string, index: number) => {
          Image(item)
            .width(82)
            .height(82)
            .borderRadius(8)
            .objectFit(ImageFit.Cover)
            .margin({ right: 15 })
            .onClick(() => {
              this.actionIdx = index
              this.showActionSheet = true
            })
        }, (item: string) => item)
      }
      Button('上传图片')
        .fontColor('#C5C6C7')
        .width(82)
        .height(82)
        .type(ButtonType.Normal)
        .backgroundColor('#F7F8F9')
        .borderRadius(8)
        .onClick(() => {
          const opt = new photoAccessHelper.PhotoSelectOptions();
          // 过滤选择媒体文件类型为IMAGE
          opt.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE;
          // 选择媒体文件的最大数目
          opt.maxSelectNumber = this.maxCount - this.value.length;
          const photoPicker = new photoAccessHelper.PhotoViewPicker()
          photoPicker.select(opt).then(res => {
            const photoUris = Array.from(new Set([...this.value, ...res.photoUris]))
            this.onChange?.(photoUris)
          })
        })
      Row() {
        ActionSheet({ actions: this.actions, onAction: (key: string) => { this.onAction(key) } })
      }
      PhotoViewer({
        visible: this.showPreview,
        photoUris: this.value,
        current: this.actionIdx,
        onClose: () => { this.showPreview = false }
      })
    }
  }
}