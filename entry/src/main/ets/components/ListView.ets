import Empty from "./Empty";

export class ListViewController {
  reset = () => { }
}

@Component
export default struct ListView {
  @State refreshing: boolean = false;
  onRefreshing?: () => Promise<void>;
  onLoadMore?: (pageNum: number) => Promise<void>;
  scroller: Scroller = new Scroller();
  @Prop count: number = 0;
  @Prop total: number = 0;
  @State canLoad: boolean = false;
  @State isLoading: boolean = false;
  @State pageNum: number = 1;
  @State show2Top: boolean = false;
  @Builder customBuilder() {};
  @BuilderParam children: () => void = this.customBuilder;

  public controller: ListViewController = new ListViewController()

  aboutToAppear(): void {
    if (this.controller) {
      this.controller.reset = this.reset
    }
  }

  private reset = () => {
    this.scroller.scrollEdge(Edge.Top)
    this.pageNum = 1
    this.onRefreshing?.()
  }

  @Builder LoadMore() {
    Row() {
     if (this.isLoading) {
       LoadingProgress().height(28).width(42)
       Text('加载中')
         .fontSize(14)
         .fontColor('#80333333')
     } else if (this.count < this.total) {
       Text('—— 上拉加载更多 ——')
         .fontSize(14)
         .fontColor('#80333333')
     } else {
       Text('—— 没有更多了哦~ ——')
         .fontSize(14)
         .fontColor('#80333333')
     }
    }.width("100%")
    .height(60)
    .justifyContent(FlexAlign.Center)
  }

  build() {
    Column() {
      Refresh({ refreshing: $$this.refreshing }) {
        if (this.count > 0) {
          List({ scroller: this.scroller }) {
            this.children()
            if (this.onLoadMore) {
              ListItem() {
                this.LoadMore()
              }
            }
          }
          .listDirection(Axis.Vertical)
          .scrollBar(BarState.Auto)
          .edgeEffect(this.total > this.count ? EdgeEffect.Spring : EdgeEffect.Fade)
          .width('100%')
          .height('100%')
          .onScrollIndex(async (_start: number, end: number) => {
            // 当达到列表末尾时，触发新数据加载
            if (this.canLoad && end >= this.count - 1 && this.total > this.count) {
              this.canLoad = false;
              this.isLoading = true;
              await this.onLoadMore?.(++this.pageNum);
              this.isLoading = false;
            }
          })
          .onScrollFrameBegin((offset: number, _state: ScrollState) => {
            if (offset > 5 && !this.isLoading) {
              this.canLoad = true;
            }
            return { offsetRemain: offset };
          })
          .onDidScroll(() => {
            this.show2Top = this.scroller.currentOffset().yOffset > 1000
          })
        } else {
          Empty().height('100%')
        }
      }
      .onRefreshing(async () => {
        this.pageNum = 1;
        await this.onRefreshing?.()
        this.refreshing = false
      })
      if (this.show2Top) {
        Row() {
          Text('\ue88d')
            .fontSize(24)
            .fontColor(Color.White)
            .fontFamily('iconfont')
            .fontWeight(600)
        }
        .width(40)
        .height(40)
        .borderRadius('50%')
        .position({ right: 12, bottom: 40 })
        .backgroundColor($r('sys.color.mask_fourth'))
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.scroller.scrollEdge(Edge.Top)
        })
      }
    }
    .width('100%')
    .height('100%')
    .justifyContent(this.count > 0 ? FlexAlign.Start : FlexAlign.Center)
  }
}