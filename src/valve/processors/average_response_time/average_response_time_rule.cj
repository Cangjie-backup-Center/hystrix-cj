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
