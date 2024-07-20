package valve.statistics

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
