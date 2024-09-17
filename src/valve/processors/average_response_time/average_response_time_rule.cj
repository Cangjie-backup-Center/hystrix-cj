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

package valve.processors.average_response_time

import valve.standard.AbstractRule

public class AverageResponseTimeRule <: AbstractRule {
    private var _statisticalSecond: Option<Int64>   //统计时长 秒
    private var _avgTimeMillisecond: Option<Int64>  //平均响应时间，如果统计
    private var _minRequest:Int64                   //在统计的时间窗内如果请求次数少于此值不进行熔断判定
    private var _durationSecond:Option<Int64>       //熔断或者降级持续时间 秒 为None时一直熔断不恢复服务
    public init() {
        _statisticalSecond = 1  //默认1秒
        _avgTimeMillisecond = None   //默认不限制
        _minRequest = 10          
        _durationSecond = None //默认一直持续
        _ruleKey = AverageResponseTimeProcessor.RULE_KEY_AVERAGE_RESPONSE_TIME
    }
    public mut prop statisticalSecond: Option<Int64> {
        get() {
            return _statisticalSecond
        }
        set(value) {
            this._statisticalSecond = value
        }
    }
    public mut prop avgTimeMillisecond: Option<Int64> {
        get() {
            return this._avgTimeMillisecond
        }
        set(value) {
            this._avgTimeMillisecond = value
        }
    }
    public mut prop minRequest: Int64 {
        get() {
            return _minRequest
        }
        set(value) {
            this._minRequest = value
        }
    }
    public mut prop durationSecond: Option<Int64> {
        get() {
            return this._durationSecond
        }
        set(value) {
            this._durationSecond = value
        }
    }
    public func toString():String{
        return "{resource:\"${_resource}\", mainSwitch:${_mainSwitch}, statisticalSecond:${_statisticalSecond}, avgTimeMillisecond:${_avgTimeMillisecond}, durationSecond:${_durationSecond}, minRequest:${_minRequest}}"
    }
}
