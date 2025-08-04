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

package hystrix_cj.valve.statistics

import std.collection.*
import std.time.*

/***
滑动窗口
用来给一些限流规则做统计用
*/
public class SlidingWindow {
    private var _windowSize: Int64 = 1000 //默认窗口大小，单位毫秒，默认1秒
    private var _gridSize: Int64 = 100 //默认子窗格大小 100毫秒
    private var _window = LinkedList<StatisticalIntGrid>()  //小窗格
    public init() {
        
    }
    public init(windowSize: Int64) {
        this._windowSize = windowSize
        if(windowSize > 30000){
            _gridSize = 1000
        }
    }

    public mut prop windowSize:Int64{
        get() {
            return this._windowSize
        }
        set(value) {
            this._windowSize = value
        }
    }

    public mut prop gridSize:Int64{
        get() {
            return this._gridSize
        }
        set(value) {
            this._gridSize = value
        }
    }

    /**
    向滑动窗口内添加数据
    */
    public func putValue(value: Int64): Unit {
        var timestamp: Int64 = DateTime.now().toUnixTimeStamp().toMilliseconds() //时间戳
        var timeId = timestamp / this._gridSize   // 当前时间戳除以小窗口时长作为小窗口的ID

        var isGridExists: Bool = false
        for (grid in _window) {
            if (grid.timeId == timeId) {
                isGridExists = true
                grid.valueAdd(value)
                return
            }
        }

        if (!isGridExists) {
            var newGrid: StatisticalIntGrid = StatisticalIntGrid(timeId, value)
            _window.addLast(newGrid)
        }
        maintenance()  ///维护过期数据
    }

    /**
    统计有效范围内的值的总和
    */
    public func getTotal(): Int64 {
        let timestampEnd: Int64 = DateTime.now().toUnixTimeStamp().toMilliseconds()
        let timestampStart: Int64 = timestampEnd - _windowSize
        let timestampStartId: Int64 = timestampStart / this._gridSize

        var total: Int64 = 0
        for (grid in _window) {
            if (grid.timeId >= timestampStartId) {
                total += grid.value
            }
        }
        maintenance()
        return total
    }

    /**
    统计有效范围内一共存了多少条数据
    */
    public func getCount(): Int64 {
        let timestampEnd: Int64 = DateTime.now().toUnixTimeStamp().toMilliseconds()
        let timestampStart: Int64 = timestampEnd - _windowSize
        let timestampStartId: Int64 = timestampStart / this._gridSize

        var total: Int64 = 0
        for (grid in _window) {
            if (grid.timeId >= timestampStartId) {
                total += grid.count
            }
        }
        return total
    }

    /**
    统计有效范围内值的平均数
    */
    public func getAverage(): Int64 {
        let timestampEnd: Int64 = DateTime.now().toUnixTimeStamp().toMilliseconds()
        let timestampStart: Int64 = timestampEnd - _windowSize
        let timestampStartId: Int64 = timestampStart / this._gridSize

        var total: Int64 = 0
        var count:Int64 = 0
        for (grid in _window) {
            if (grid.timeId >= timestampStartId) {
                total += grid.value
                count += grid.count
            }
        }
        if(0 == count){
            return 0
        }
        let avg = total / count
        maintenance()
        return avg
    }
    private func maintenance(): Unit {
        let timestampEnd: Int64 = DateTime.now().toUnixTimeStamp().toMilliseconds()
        let timestampStart: Int64 = timestampEnd - _windowSize
        //var timestampEndId:Int64 = timestampEnd/this._gridSize
        let timestampStartId: Int64 = timestampStart / this._gridSize

        _window.removeIf({g: StatisticalIntGrid => (g.timeId < timestampStartId)})
    }

    /**
    打印窗口数据，用于调试
    */
    public func dump(): Unit {
        for (grid in _window) {
            println("id:${grid.timeId}, value:${grid.value}, count:${grid.count}")
        }
    } 

    public func toString():String {
        var buf:StringBuilder = StringBuilder("[")
        var index = 0
        for (grid in _window) {
            buf.append(grid.toString())
            
            index ++
            if(index != _window.size){
                buf.append(",")
            }
        }

        buf.append("]")
        return buf.toString()
    }
}
