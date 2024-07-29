package valve.processors.tps

import valve.standard.AbstractRule

public class TpsRule <: AbstractRule {

    private var _statisticalSecond: Option<Int64>   //统计时长 秒
    private var _count: Option<Int64>         //tps值

    public init() {
        _statisticalSecond = None  //默认1秒
        _count = None   //默认不限制
        _ruleKey = TPSProcessor.RULE_KEY_TPS
    }
    public mut prop statisticalSecond: Option<Int64> {
        get() {
            return _statisticalSecond
        }
        set(value) {
            this._statisticalSecond = value
        }
    }
    public mut prop count: Option<Int64> {
        get() {
            return _count
        }
        set(value) {
            this._count = value
        }
    }
    public func toString():String{
        return "{resource:\"${_resource}\", mainSwitch:${_mainSwitch}, statisticalSecond:${_statisticalSecond}, count:${_count}}"
    }
}
