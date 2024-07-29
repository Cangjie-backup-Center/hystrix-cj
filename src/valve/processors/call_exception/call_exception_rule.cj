package valve.processors.call_exception

import valve.standard.AbstractRule

public class CallExceptionRule <: AbstractRule {
    private var _statisticalSecond: Option<Int64>   //统计时长 秒
    private var _count: Option<Int64>
    private var _durationSecond:Option<Int64>       //熔断或者降级持续时间 秒 为-1时一直熔断不恢复服务
    public init() {
        _statisticalSecond = 1  //默认1秒
        _count = None   //默认不限制
        _durationSecond = None //默认一直持续
        _ruleKey = CallExceptionProcessor.RULE_KEY_CALL_EXCEPTION
    }
    public mut prop statisticalSecond: Option<Int64> {
        get() {
            return this._statisticalSecond
        }
        set(value) {
            this._statisticalSecond = value
        }
    }
    public mut prop count: Option<Int64> {
        get() {
            return this._count
        }
        set(value) {
            this._count = value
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
        return "{resource:\"${_resource}\", mainSwitch:${_mainSwitch}, statisticalSecond:${_statisticalSecond}, count:${_count}, durationSecond:${_durationSecond}}"
    }
}
