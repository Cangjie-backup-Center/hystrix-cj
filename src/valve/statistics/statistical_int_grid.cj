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

/**
int类型的小窗口数据
*/
public class StatisticalIntGrid {
    private var _timeId: Int64  //通过时间戳计算的ID
    private var _value: Int64   //相同时间戳内累加的值
    private var _count:Int64    //计数，统计value加了多少次，用于做平均数统计

    public init() {
        this._timeId = 0
        this._value = 0
        this._count = 0
    }

    public init(timeId: Int64, value: Int64) {
        this._timeId = timeId
        this._value = value
        this._count = 1
    }

    public mut prop timeId: Int64 {
        get() {
            return this._timeId
        }
        set(value) {
            this._timeId = value
        }
    }

    public mut prop value: Int64 {
        get() {
            return this._value
        }
        set(value) {
            this._value = value
        }
    }

    public mut prop count: Int64 {
        get() {
            return this._count
        }
        set(value) {
            this._count = value
        }
    }

    public func valueAdd(value: Int64): Unit {
        this._value += value
        this._count ++
    }

    public func toString():String{
        var buf:StringBuilder = StringBuilder()
        buf.append("{")
        buf.append("\"timeId\":")
        buf.append(this._timeId)
        buf.append(",\"value\":")
        buf.append(this._value)
        buf.append(",\"count\":")
        buf.append(this._count)
        buf.append("}")
        return buf.toString()
    }
}
