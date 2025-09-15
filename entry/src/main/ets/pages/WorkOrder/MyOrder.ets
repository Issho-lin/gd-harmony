import { NavBar, Selector, MyTabs } from '../../components'
import { TabsController } from '../../components/MyTabs';
import { EmitterEventId } from '../../constants/events';
import Store from '../../store';
import MyOrderList from './components/MyOrderList'
interface Option { label: string, value: string }

@Entry
@ComponentV2
struct MyWorkOrder {
  @Local OrderStatusOptions: Option[] = [{ label: '已处理', value: '1' }, { label: '处理中', value: '0' }];
  @Local TimeOrderOptions: Option[] = [{ label: '按时间正序', value: '1' }, { label: '按时间倒序', value: '2' }];
  @Local handleFlag: string = '';
  @Local timeType: string = '';
  @Local tabs: string[][] = [['我受理的', '0'], ['我协助的', '0'], ['我提交的', '0']];
  @Local index: number = 0;
  private swiperController: SwiperController = new SwiperController();
  private tabsController: TabsController = new TabsController();

  onPageShow(): void {
    Store.set('pageEventId', EmitterEventId.WORK_ORDER_MY_LIST)
  }

  build() {
    Column() {
      NavBar({ title: '我的工单' })
      Column() {
        MyTabs({
          controller: this.tabsController,
          tabs: [...this.tabs],
          onChange: (index: number) => { this.swiperController.changeIndex(index, true) }
        })
        Row() {
          Selector({
            options: this.OrderStatusOptions,
            showSearch: true,
            clearable: true,
            value: this.handleFlag,
            placeholder: '工单状态',
            onChange: (v): void => {
              this.handleFlag = v as string
            }
          })
            .width('50%')
            .align(Alignment.Center)
          Selector({
            options: this.TimeOrderOptions,
            showSearch: true,
            clearable: true,
            value: this.timeType,
            placeholder: '时间排序',
            onChange: (v): void => {
              this.timeType = v as string
            }
          })
            .width('50%')
            .align(Alignment.Center)
        }
        .width('100%')
        .height(40)
        .backgroundColor(Color.White)
        .shadow({ radius: vp2px(6), offsetX: vp2px(2), offsetY: vp2px(2), color: '#08000000' })
        .border({ width: { top: 1 }, color: '#0d000000' })
        Column() {
          Swiper(this.swiperController) {
            MyOrderList({ orderType: 1, handleFlag: this.handleFlag, timeType: this.timeType })
            MyOrderList({ orderType: 3, handleFlag: this.handleFlag, timeType: this.timeType })
            MyOrderList({ orderType: 2, handleFlag: this.handleFlag, timeType: this.timeType })
          }
          .cachedCount(1)
          .indicator(false)
          .loop(false)
          .duration(1000)
          .height('100%')
          .index(this.index)
          .onChange((i: number) => { this.index = i })
          .onAnimationStart((_index: number, targetIndex: number, _event: SwiperAnimationEvent) => {
            this.tabsController.onAnimationStart(targetIndex)
          })
          .onAnimationEnd((index: number, event: TabsAnimationEvent) => {
            this.tabsController.onAnimationEnd(index, event)
          })
          .onGestureSwipe((index: number, event: SwiperAnimationEvent) => {
            this.tabsController.onGestureSwipe(index, event)
          })
        }
        .width('100%')
        .height('calc(100% - 116vp)')
        .justifyContent(FlexAlign.Start)
        .padding({ top: 16 })
      }
      .backgroundColor('#F3F5FA')
    }
    .width('100%')
    .height('100%')
    .expandSafeArea()
  }
}