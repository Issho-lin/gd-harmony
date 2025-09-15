import { LengthMetrics } from '@kit.ArkUI'

export class TabsController {
  setActive = (_index: number) => {}
  onAnimationStart = (_targetIndex: number) => { }
  onAnimationEnd = (_index: number, _event: TabsAnimationEvent) => { }
  onGestureSwipe = (_index: number, _event: TabsAnimationEvent) => { }
}

@Component
export default struct MyTabs {
  @Prop tabs: string[][] = []
  @Prop active?: number = 0
  @State currentIndex: number = this.active ?? 0
  @State animationDuration: number = 300
  @State indicatorLeftMargin: number = 0
  @State indicatorWidth: number = 0
  private tabsWidth: number = 0
  private textInfos: [number, number][] = []
  private isStartAnimateTo: boolean = false

  onChange?: (index: number) => void

  @Builder customBuilder(_index: number) {};
  @BuilderParam children: (_index: number) => void = this.customBuilder;

  public controller: TabsController = new TabsController()

  aboutToAppear():void {
    for (let i = 0; i < this.tabs.length; i++) {
      this.textInfos.push([0, 0]);
    }
    if (this.controller) {
      this.controller.setActive = this.setActive
      this.controller.onAnimationStart = this.onAnimationStart
      this.controller.onAnimationEnd = this.onAnimationEnd
      this.controller.onGestureSwipe = this.onGestureSwipe
    }
  }

  @Builder
  tabBuilder(index: number, item: string[]) {
    Column() {
      Text(item[0] + (Number(item[1]) > 0 ? `（${item[1]}）` : ''))
        .fontSize(15)
        .fontColor(this.currentIndex === index ? '#ef6b4d' : '#182431')
        .fontWeight(this.currentIndex === index ? 600 : 400)
        .id(index.toString())
        .onAreaChange((_oldValue: Area, newValue: Area) => {
          this.textInfos[index] = [newValue.globalPosition.x as number, newValue.width as number]
          if (!this.isStartAnimateTo && this.currentIndex === index && this.tabsWidth > 0) {
            this.setIndicatorAttr(this.textInfos[this.currentIndex][0], this.textInfos[this.currentIndex][1])
          }
        })
    }.width('100%')
    .onClick(() => {
      this.currentIndex = index
      this.onChange?.(index)
    })
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Tabs({ barPosition: BarPosition.Start }) {
        ForEach(this.tabs, (item: [string, string], index:number) => {
          TabContent() {
            this.children(index)
          }.tabBar(this.tabBuilder(index, item))
        })
      }
      .onAreaChange((_oldValue: Area, newValue: Area)=> {
        this.tabsWidth = newValue.width as number
        if (!this.isStartAnimateTo) {
          this.setIndicatorAttr(this.textInfos[this.currentIndex][0], this.textInfos[this.currentIndex][1])
        }
      })
      .barWidth('100%')
      .barHeight(56)
      .width('100%')
      .height(48)
      .barBackgroundColor(Color.White)
      .animationDuration(this.animationDuration)
      .onAnimationStart((_index: number, targetIndex: number, _event: TabsAnimationEvent) => {
        this.onAnimationStart(targetIndex)
      })
      .onAnimationEnd((index: number, event: TabsAnimationEvent) => {
        this.onAnimationEnd(index, event)
      })
      .onGestureSwipe((index: number, event: TabsAnimationEvent) => {
        this.onGestureSwipe(index, event)
      })
      Column()
        .height(3)
        .width(this.indicatorWidth)
        .margin({ start: LengthMetrics.vp(this.indicatorLeftMargin), top: LengthMetrics.vp(45) })
        .backgroundColor('#ef6b4d')
    }.width('100%')
  }

  private setActive = (index: number) => {
    this.currentIndex = index
  }

  private onAnimationStart = (targetIndex: number) => {
    // 切换动画开始时触发该回调。下划线跟着页面一起滑动，同时宽度渐变。
    this.currentIndex = targetIndex
    this.onChange?.(this.currentIndex)
    this.startAnimateTo(this.animationDuration, this.textInfos[targetIndex][0], this.textInfos[targetIndex][1])
  }

  private onAnimationEnd = (index: number, event: TabsAnimationEvent) => {
    // 切换动画结束时触发该回调。下划线动画停止。
    let currentIndicatorInfo = this.getCurrentIndicatorInfo(index, event)
    this.startAnimateTo(0, currentIndicatorInfo.left, currentIndicatorInfo.width)
  }

  private onGestureSwipe = (index: number, event: TabsAnimationEvent) => {
    // 在页面跟手滑动过程中，逐帧触发该回调。
    let currentIndicatorInfo = this.getCurrentIndicatorInfo(index, event)
    this.currentIndex = currentIndicatorInfo.index
    this.onChange?.(this.currentIndex)
    this.setIndicatorAttr(currentIndicatorInfo.left, currentIndicatorInfo.width)
  }

  private getCurrentIndicatorInfo(index: number, event: TabsAnimationEvent): Record<string, number> {
    let nextIndex = index
    if (index > 0 && event.currentOffset > 0) {
      nextIndex--
    } else if (index < this.textInfos.length - 1 && event.currentOffset < 0) {
      nextIndex++
    }
    let indexInfo = this.textInfos[index]
    let nextIndexInfo = this.textInfos[nextIndex]
    let swipeRatio = Math.abs(event.currentOffset / this.tabsWidth)
    let currentIndex = swipeRatio > 0.5 ? nextIndex : index // 页面滑动超过一半，tabBar切换到下一页。
    let currentLeft = indexInfo[0] + (nextIndexInfo[0] - indexInfo[0]) * swipeRatio
    let currentWidth = indexInfo[1] + (nextIndexInfo[1] - indexInfo[1]) * swipeRatio
    this.onChange?.(this.currentIndex)
    return { 'index': currentIndex, 'left': currentLeft, 'width': currentWidth }
  }

  private startAnimateTo(duration: number, leftMargin: number, width: number) {
    this.isStartAnimateTo = true
    animateTo({
      duration: duration, // 动画时长
      curve: Curve.Linear, // 动画曲线
      iterations: 1, // 播放次数
      playMode: PlayMode.Normal, // 动画模式
      onFinish: () => {
        this.isStartAnimateTo = false
        console.info('play end')
      }
    }, () => {
      this.setIndicatorAttr(leftMargin, width)
    })
  }

  private setIndicatorAttr(leftMargin: number, width: number) {
    this.indicatorWidth = width
    this.indicatorLeftMargin = leftMargin
  }
}