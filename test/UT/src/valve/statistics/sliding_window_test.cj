package valve.statistics

from std import time.*
from std import sync.*
from hystrix_cj import valve.statistics.*
@Test
class SlidingWindowTest{

    @TestCase
    func getTotalTest():Unit{
        println("SlidingWindowTest total test")
        var slidingWindow:SlidingWindow = SlidingWindow()
        slidingWindow.windowSize=3000
        slidingWindow.putValue(1)
        sleep(500 * Duration.millisecond) 
        slidingWindow.putValue(2)
        sleep(500 * Duration.millisecond) 
        slidingWindow.putValue(3)
        sleep(500 * Duration.millisecond) 
        slidingWindow.putValue(4)
        slidingWindow.dump()
        println(slidingWindow.getTotal())
        sleep(3000 * Duration.millisecond) 
        println(slidingWindow.getTotal())
        slidingWindow.dump()
    }


    @TestCase
    func getAverageTest():Unit{
        println("SlidingWindowTest average test")
        var slidingWindow:SlidingWindow = SlidingWindow()
        slidingWindow.windowSize=3000
        slidingWindow.putValue(10)
        sleep(500 * Duration.millisecond) 
        slidingWindow.putValue(20)
        sleep(500 * Duration.millisecond) 
        slidingWindow.putValue(30)
        sleep(500 * Duration.millisecond) 
        slidingWindow.putValue(40)
        slidingWindow.dump()
        println(slidingWindow.getAverage())
        sleep(3000 * Duration.millisecond) 
        println(slidingWindow.getAverage())
        slidingWindow.dump()
    }
}