/**
 * Copyright 2024 Beijing Baolande Software Corporation
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *    http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 *
 * Runtime Library Exception to the Apache 2.0 License:
 *
 * As an exception, if you use this Software to compile your source code and
 * portions of this Software are embedded into the binary product as a result,
 * you may redistribute such product without providing attribution as would
 * otherwise be required by Sections 4(a), 4(b) and 4(d) of the License.
 */
 
package hystrix_cj_unit_test.valve.statistics

import std.time.*
import std.sync.*
import hystrix_cj.valve.statistics.*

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